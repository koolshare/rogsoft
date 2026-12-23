#!/usr/bin/env python3
"""Initialize or package a KoolCenter plugin from its project directory."""

import argparse
from dataclasses import dataclass
from datetime import datetime
import gzip
import hashlib
from html import escape
import json
import os
from pathlib import Path, PurePosixPath
import re
from shlex import quote
import shutil
import stat
import struct
from string import Template
import sys
import tarfile
import tempfile
from typing import Optional
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, build_opener
import zlib


# Standalone developer tool. No server checkout or third-party packages required.
BUILDER_VERSION = "2.0.0"
PLATFORMS = ("hnd", "mtk", "qca", "ipq32", "ipq64", "arm384")
ACTIVE = PLATFORMS[:-1]
MODULE_NAME = re.compile(r"[a-z][a-z0-9_]*")
IGNORED = (".git", ".gitkeep", ".DS_Store", "__pycache__", "*.pyc", "*.swp")

INSTALL_SCRIPT = Template('''#!/bin/sh
set -eu

src=$$(CDPATH='' cd "$$(dirname "$$0")" && pwd)
ks=/koolshare
export PATH="$$ks/bin:$$PATH"
version=$$(cat "$$src/version")
command -v dbus >/dev/null

mkdir -p "$$ks/scripts" "$$ks/webs" "$$ks/res"
cp -f "$$src/scripts/${module}_status.sh" "$$ks/scripts/"
cp -f "$$src/uninstall.sh" "$$ks/scripts/uninstall_${module}.sh"
chmod 755 "$$ks/scripts/${module}_status.sh" "$$ks/scripts/uninstall_${module}.sh"
cp -f "$$src/webs/Module_${module}.asp" "$$ks/webs/"
cp -f "$$src/res/icon-${module}.png" "$$ks/res/"

${install_binary}dbus set softcenter_module_${module}_name=${module}
dbus set ${title}
dbus set ${description}
dbus set "softcenter_module_${module}_version=$$version"
dbus set softcenter_module_${module}_install=1
''')

INSTALL_BINARY = Template('''if [ -f "$$src/bin/${module}" ]; then
    mkdir -p "$$ks/bin"
    cp -fp "$$src/bin/${module}" "$$ks/bin/"
    chmod 755 "$$ks/bin/${module}"
fi

''')

UNINSTALL_SCRIPT = Template('''#!/bin/sh
set -eu

ks=/koolshare
export PATH="$$ks/bin:$$PATH"

rm -f "$$ks/scripts/${module}_status.sh" "$$ks/webs/Module_${module}.asp" \\
    "$$ks/res/icon-${module}.png"${remove_binary}
for field in name title description version install; do
    dbus remove "softcenter_module_${module}_$$field"
done
rm -f "$$ks/scripts/uninstall_${module}.sh"
''')

STATUS_SCRIPT = Template('''#!/bin/sh
case "$$1" in
    ''|*[!0-9]*) exit 1 ;;
esac
[ "$${#1}" -le 8 ] || exit 1
. /koolshare/scripts/base.sh

case "$$2" in
    1) http_response ready ;;
    *) http_response invalid_action ;;
esac
''')

DEMO_PAGE = Template('''<!doctype html>
<html lang="zh-CN">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${title}</title>
    <link rel="stylesheet" href="/index_style.css">
    <link rel="stylesheet" href="/form_style.css">
    <link rel="stylesheet" href="/res/softcenter.css">
    <style>
        #${module}-panel { max-width: 760px; margin: 2rem auto; padding: 1rem; }
        #app { --accent: #5cc8eb; }
        #app[skin="ROG"] { --accent: #f24a53; }
        #app[skin="TS"] { --accent: #72c9f2; }
        #app[skin="TUF"] { --accent: #e4a13c; }
        #app #${module}-panel { border-top: 3px solid var(--accent); }
        #app #${module}-panel .ks_btn { width: auto; }
        #status { display: block; padding: .75rem 0; color: inherit; }
        #check:focus { outline: 2px solid var(--accent); }
    </style>
</head>
<body id="app" skin="ASUSWRT" onload="init();">
    <main id="${module}-panel" class="FormTitle">
        <h1 class="formfonttitle">${title}</h1>
        <button id="check" class="ks_btn" type="button">读取状态</button>
        <output id="status" class="SimpleNote" aria-live="polite">点击按钮读取插件状态。</output>
    </main>
    <script>
    function init() {
        var skin = '<% nvram_get("sc_skin"); %>'.trim().toUpperCase();
        if (skin === "TX") {
            skin = "TS";
        }
        if (["ASUSWRT", "ROG", "TS", "TUF"].indexOf(skin) !== -1) {
            document.getElementById("app").setAttribute("skin", skin);
        }

        var button = document.getElementById("check");
        var status = document.getElementById("status");
        button.onclick = function () {
            var request = new XMLHttpRequest();
            request.open("POST", "/_api/", true);
            request.setRequestHeader("Content-Type", "application/json");
            request.timeout = 15000;
            button.disabled = true;
            status.textContent = "正在读取…";
            request.onloadend = function () {
                button.disabled = false;
                status.textContent = "读取失败";
                if (request.status === 200) {
                    try {
                        if (JSON.parse(request.responseText).result === "ready") {
                            status.textContent = "插件已就绪";
                        }
                    } catch (error) {
                        status.textContent = "无效的响应";
                    }
                }
            };
            request.send(JSON.stringify({
                id: Math.floor(Math.random() * 99999999) + 1,
                method: "${module}_status.sh",
                params: [1],
                fields: {}
            }));
        };
    }
    </script>
</body>
</html>
''')


def write_config(path, config):
    path.write_text(json.dumps(config, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")


def prompt(label, default=None):
    suffix = " [{}]".format(default) if default is not None else ""
    while True:
        value = input(label + suffix + ": ").strip()
        if value or default is not None:
            return value or default
        print("请输入内容。")


def demo_icon():
    """A 96 px rounded tile with 7 px transparent margins, drawn without Pillow."""
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    size = 96
    rows = bytearray()
    for y in range(size):
        rows.append(0)
        for x in range(size):
            # Antialias the four 17 px corners. Keep the outer 7 px fully clear.
            dx = max(0, abs(x - 47.5) - 24)
            dy = max(0, abs(y - 47.5) - 24)
            alpha = round(255 * max(0, min(1, 17.5 - (dx * dx + dy * dy) ** .5)))
            color = (22, 76 + x // 2, 150 + (95 - y) // 2)
            if 23 <= x < 73 and 45 <= y < 64:
                color = (242, 251, 255)
            if (27 <= x < 32 or 64 <= x < 69) and 30 <= y < 45:
                color = (242, 251, 255)
            if 52 <= y < 57 and (55 <= x < 60 or 63 <= x < 68):
                color = (22, 126, 112)
            rows.extend((*color, alpha))
    header = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    return PNG_SIGNATURE + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b"")


def init_project(root):
    metadata = root / "config.json.js"
    if metadata.exists() or metadata.is_symlink():
        raise ValueError("config.json.js already exists")
    reserved = {"version", "httpdb", "dbus", "softcenter", "koolcenter"}
    default_module = root.name if root.name not in reserved and MODULE_NAME.fullmatch(root.name) else None
    while True:
        module = prompt("插件英文名", default_module)
        if module in reserved:
            print("此名与公共文件或打包产物冲突，请选择其他英文名。")
        elif MODULE_NAME.fullmatch(module):
            break
        else:
            print("英文名须以小写字母开头，只能包含小写字母、数字和下划线。")
    payload = root / module
    if payload.exists() or payload.is_symlink():
        raise ValueError("payload path already exists: {}".format(payload))

    config = {
        "module": module,
        "version": "0.1.0",
        "title": prompt("插件标题", module),
        "description": prompt("插件简介"),
        "author": prompt("插件作者"),
        "tags": prompt("标签，空格分隔", "工具"),
        "home_url": "Module_{}.asp".format(module),
        "link": prompt("GitHub 项目地址，可留空", ""),
        "changelog": "",
    }
    targets = ACTIVE
    while True:
        values = prompt("目标平台，逗号或空格分隔 ({})".format(", ".join(targets)), "hnd")
        platforms = list(dict.fromkeys(re.findall(r"[^,，\s]+", values.lower())))
        if platforms and all(platform in targets for platform in platforms):
            break
        print("请从上列平台中选择至少一个。")
    config["platforms"] = platforms

    while True:
        binary_mode = prompt("二进制布局 (n 无 / c 共用 bin / p 按平台)", "n").lower()
        if binary_mode in ("n", "c", "p"):
            break
        print("请输入 n、c 或 p。")

    with tempfile.TemporaryDirectory(prefix=".plugin-build-", dir=str(root)) as temp:
        work = Path(temp)
        source = work / module
        for directory in ("scripts", "webs", "res"):
            (source / directory).mkdir(parents=True)
        binary_dirs = {"n": [], "c": ["bin"], "p": ["bin-" + platform for platform in platforms]}
        for name in binary_dirs[binary_mode]:
            directory = source / name
            directory.mkdir()
            (directory / ".gitkeep").touch()

        scripts = {
            "install.sh": INSTALL_SCRIPT.substitute(
                module=module,
                install_binary=INSTALL_BINARY.substitute(module=module) if binary_mode != "n" else "",
                title=quote("softcenter_module_{}_title={}".format(module, config["title"])),
                description=quote("softcenter_module_{}_description={}".format(module, config["description"])),
            ),
            "uninstall.sh": UNINSTALL_SCRIPT.substitute(
                module=module,
                remove_binary=f' "$ks/bin/{module}"' if binary_mode != "n" else "",
            ),
            "scripts/{}_status.sh".format(module): STATUS_SCRIPT.substitute(),
        }
        for name, script in scripts.items():
            path = source / name
            path.write_text(script, encoding="utf-8")
            path.chmod(0o755)

        page = source / "webs" / config["home_url"]
        page.write_text(DEMO_PAGE.substitute(module=module, title=escape(config["title"])), encoding="utf-8")
        (source / "res" / "icon-{}.png".format(module)).write_bytes(demo_icon())
        (source / ".valid").write_text(platforms[0] + "\n", encoding="utf-8")
        write_config(work / metadata.name, config)

        if metadata.exists() or metadata.is_symlink() or payload.exists() or payload.is_symlink():
            raise ValueError("project files already exist")
        source.rename(payload)
        (work / metadata.name).rename(metadata)

    print("已初始化 {}。运行 python3 build.py 打包 {} 离线包。".format(module, platforms[0]))


def read_config(root):
    config = json.loads((root / "config.json.js").read_text(encoding="utf-8"), object_pairs_hook=unique_keys)
    if not isinstance(config, dict):
        raise ValueError("config.json.js must contain a JSON object")
    module = config.get("module", root.name)
    if not isinstance(module, str) or not MODULE_NAME.fullmatch(module):
        raise ValueError("module must start with a lowercase letter and use only a-z, 0-9 or _")
    if module == "version":
        raise ValueError("module cannot use the package metadata filename version")
    version = config.get("version")
    if not isinstance(version, str) or not VERSION.fullmatch(version):
        raise ValueError("config.json.js needs a valid version (for example 1.2.0)")
    config["module"] = module
    config.setdefault("home_url", "Module_{}.asp".format(module))
    if "platforms" in config:
        platforms = config["platforms"]
        if not isinstance(platforms, list) or not platforms or any(platform not in PLATFORMS for platform in platforms):
            raise ValueError("platforms must list one or more supported platform names")
    return config


def select_platform(source, requested):
    if requested:
        return requested
    marker = source / ".valid"
    if not marker.is_symlink() and marker.is_file():
        platform = marker.read_text(encoding="utf-8").strip()
        if platform in PLATFORMS:
            return platform
    raise ValueError("use --platform or set a single platform in {}/.valid".format(source.name))


def merge_directory(source, target):
    if target.is_symlink() or (target.exists() and not target.is_dir()):
        raise ValueError("cannot overlay a directory at {}".format(target.name))
    target.mkdir(exist_ok=True)
    ignore = shutil.ignore_patterns(*IGNORED)
    for entry in sorted(source.iterdir()):
        if entry.name in ignore(str(source), [entry.name]):
            continue
        dest = target / entry.name
        if entry.is_dir() and not entry.is_symlink():
            merge_directory(entry, dest)
        else:
            if dest.is_symlink():
                dest.unlink()
            elif dest.is_dir():
                raise ValueError("cannot replace a directory with {}".format(entry.name))
            shutil.copy2(entry, dest, follow_symlinks=False)


class HTTPSRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if urlsplit(newurl).scheme != "https":
            raise ValueError("binary_url redirects must use HTTPS")
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def extract_binary(download, destination, module, name):
    try:
        archive = tarfile.open(download, "r:*")
    except tarfile.ReadError:
        download.replace(destination)
        return

    with archive:
        paths = (name, "bin/" + name, module + "/bin/" + name)
        members = [member for member in archive if (member.name[2:] if member.name.startswith("./") else member.name) in paths]
        if len(members) != 1 or not members[0].isfile() or not members[0].size:
            raise ValueError("binary_url archive must contain one regular file named " + name)
        with archive.extractfile(members[0]) as content, destination.open("wb") as output:
            shutil.copyfileobj(content, output)


def prepare_downloaded_binary(config, payload, check):
    url = config.get("binary_url")
    if not url:
        return
    if not isinstance(url, str) or urlsplit(url).scheme != "https" or not urlsplit(url).hostname:
        raise ValueError("binary_url must use HTTPS")
    expected = config.get("binary_sha256")
    if not isinstance(expected, str) or not re.fullmatch(r"[a-fA-F0-9]{64}", expected):
        raise ValueError("binary_sha256 must be a SHA-256 digest when binary_url is set")
    name = config.get("binary_name")
    if not name:
        filename = Path(urlsplit(url).path).name
        match = re.fullmatch(r"(.+)-binary(?:[.-].*|$)", filename)
        name = match.group(1) if match else config["module"]
    if not isinstance(name, str) or not re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9_.+-]*", name):
        raise ValueError("binary_name must be a plain filename")
    bin_dir = payload / "bin"
    if bin_dir.is_symlink():
        raise ValueError("cannot stage a download into a symbolic link")

    if check:
        warn("offline check: binary_url and SHA-256 format only; download not tested")
        return
    with tempfile.TemporaryDirectory(prefix=".binary-", dir=str(payload.parent)) as temp:
        download = Path(temp) / "download"
        with build_opener(HTTPSRedirect()).open(url, timeout=120) as response, download.open("wb") as output:
            shutil.copyfileobj(response, output)
        if file_digest(download, "sha256") != expected.lower():
            raise ValueError("binary_sha256 mismatch")
        binary = Path(temp) / "binary"
        extract_binary(download, binary, config["module"], name)
        binary.chmod(0o755)
        bin_dir.mkdir(exist_ok=True)
        binary.replace(bin_dir / name)


# Schema 2 selection semantics mirror asusgo-build 7198f5d. Keep this file standalone.
NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.+-]{0,99}")
COMPONENT = re.compile(r"[A-Za-z0-9_.+-]{1,100}")
VERSION = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.+!-]{0,99}")
RESERVED = {".valid", "version", "config.json.js"}
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


class UnsupportedPlatform(ValueError):
    pass


@dataclass(frozen=True)
class Copy:
    source: PurePosixPath
    target: PurePosixPath
    elf: Optional[tuple] = None
    executable: bool = False


@dataclass(frozen=True)
class Selection:
    copies: list
    exclude: list
    links: list
    icon: Optional[PurePosixPath] = None


def unique_keys(pairs):
    data = {}
    for key, value in pairs:
        if key in data:
            raise ValueError(f"duplicate JSON key: {key}")
        data[key] = value
    return data


def check_name(value):
    if not isinstance(value, str) or not NAME.fullmatch(value):
        raise ValueError(f"invalid plugin or file name: {value!r}")
    return value


def check_component(value):
    if not COMPONENT.fullmatch(value) or value in {".", "..", ".git"}:
        raise ValueError(f"invalid path component: {value!r}")


def relative_path(value, *, destination=False, pattern=False):
    if not isinstance(value, str):
        raise ValueError(f"expected a relative path: {value!r}")
    parts = value.split("/")
    for index, part in enumerate(parts):
        if pattern and index == len(parts) - 1 and part.endswith("*"):
            check_component(part[:-1])
        else:
            check_component(part)
    if destination and parts[0].rstrip("*") in RESERVED:
        raise ValueError(f"reserved package path: {value}")
    return PurePosixPath(value)


def checked_keys(value, required, allowed, label):
    if not isinstance(value, dict) or not required <= value.keys() <= allowed:
        raise ValueError(f"invalid {label}")


def list_option(section, key):
    value = section.get(key, [])
    if not isinstance(value, list):
        raise ValueError(f"{key} must be a list")
    return value


def check_elf_spec(bits, machine):
    if type(bits) is not int or bits not in {32, 64}:
        raise ValueError("invalid ELF class")
    if type(machine) is not int or not 1 <= machine <= 65535:
        raise ValueError("invalid ELF machine")
    return bits, machine


def parse_selection(section):
    checked_keys(section, set(), {"include", "copy", "exclude", "links", "icon"}, "selection")
    copies = []
    for value in list_option(section, "include"):
        path = relative_path(value, destination=True)
        copies.append(Copy(path, path))
    for value in list_option(section, "copy"):
        checked_keys(value, {"from", "to"}, {"from", "to", "elf", "executable"}, "copy mapping")
        elf = None
        if "elf" in value:
            keys = {"bits", "machine"}
            checked_keys(value["elf"], keys, keys, "ELF specification")
            elf = check_elf_spec(value["elf"]["bits"], value["elf"]["machine"])
        executable = value.get("executable", False)
        if type(executable) is not bool:
            raise ValueError("executable must be boolean")
        copies.append(Copy(relative_path(value["from"]), relative_path(value["to"], destination=True), elf, executable))
    exclude = [relative_path(value, destination=True, pattern=True) for value in list_option(section, "exclude")]
    links = []
    for value in list_option(section, "links"):
        keys = {"path", "target"}
        checked_keys(value, keys, keys, "link mapping")
        links.append((relative_path(value["path"], destination=True), relative_path(value["target"], destination=True)))
    targets = [copy.target for copy in copies] + [path for path, _ in links]
    if len(targets) != len(set(targets)) or len(exclude) != len(set(exclude)):
        raise ValueError("repeated path within one selection")
    icon = relative_path(section["icon"]) if "icon" in section else None
    return Selection(copies, exclude, links, icon)


def read_rule(path):
    rule = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique_keys)
    required = {"schema", "module", "platforms"}
    checked_keys(rule, required, required | {"common"}, "plugin rule")
    if type(rule["schema"]) is not int or rule["schema"] != 2:
        raise ValueError("use schema 2 for developer rules")
    module = check_name(rule["module"])
    platforms = rule["platforms"]
    if not isinstance(platforms, dict) or not platforms or set(platforms) - set(ACTIVE):
        raise ValueError("invalid platform map")
    common = parse_selection(rule.get("common", {}))
    return module, common, {name: parse_selection(spec) for name, spec in platforms.items()}


def path_kind(path):
    mode = path.lstat().st_mode
    if stat.S_ISDIR(mode):
        return "directory"
    if stat.S_ISREG(mode):
        return "file"
    raise ValueError(f"refusing symlink or special file: {path}")


def selected_path(root, relative):
    path = root
    for part in relative.parts[:-1]:
        path /= part
        if path_kind(path) != "directory":
            raise ValueError(f"parent must be a directory: {path}")
    return path / relative.name


def copy_payload(source, dest, *, executable=False):
    kind = path_kind(source)
    if dest.exists() and path_kind(dest) != kind:
        raise ValueError(f"conflicting package types at {dest}")
    if kind == "directory":
        if executable:
            raise ValueError("executable applies only to a file")
        dest.mkdir(exist_ok=True)
        for child in source.iterdir():
            check_component(child.name)
            copy_payload(child, dest / child.name)
    else:
        shutil.copyfile(source, dest)
        dest.chmod(0o755 if executable or source.stat().st_mode & 0o111 else 0o644)


def check_binary(path, elf):
    if path_kind(path) != "file":
        raise ValueError("ELF input is not a regular file")
    with path.open("rb") as handle:
        header = handle.read(20)
    bits, machine = elf
    if len(header) != 20 or header[:5] != b"\x7fELF" + bytes([{32: 1, 64: 2}[bits]]) or header[5] not in (1, 2):
        raise ValueError(f"ELF class mismatch: {path}")
    endian = "little" if header[5] == 1 else "big"
    if int.from_bytes(header[18:20], endian) != machine:
        raise ValueError(f"ELF machine mismatch: {path}")


def apply_selection(source, payload, selection):
    for copy in selection.copies:
        origin = selected_path(source, copy.source)
        if copy.elf is not None:
            check_binary(origin, copy.elf)
        dest = payload / copy.target
        dest.parent.mkdir(parents=True, exist_ok=True)
        copy_payload(origin, dest, executable=copy.executable)
    for pattern in selection.exclude:
        parent = payload / pattern.parent
        if not parent.exists():
            continue
        for path in parent.glob(pattern.name):
            if path_kind(path) == "directory":
                shutil.rmtree(path)
            else:
                path.unlink()


def add_links(payload, links):
    for path, target in links.items():
        source = selected_path(payload, target)
        if path_kind(source) != "file":
            raise ValueError(f"link target is not a packaged regular file: {target}")
        dest = payload / path
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.symlink_to(os.path.relpath(source, dest.parent))


def prepare_icon(source, payload, module, icon):
    target = payload / "res" / f"icon-{module}.png"
    if icon is not None:
        origin = selected_path(source, icon)
        if path_kind(origin) != "file":
            raise ValueError("icon must be a PNG file")
        with origin.open("rb") as png:
            if png.read(len(PNG_SIGNATURE)) != PNG_SIGNATURE:
                raise ValueError(f"invalid PNG icon: {origin}")
        target.parent.mkdir(exist_ok=True)
        copy_payload(origin, target)
        target.chmod(0o644)
    return target


def warn(message):
    print("warning: " + message, file=sys.stderr)


def unfilter_png(row, previous, stride, method):
    if method > 4:
        raise ValueError("invalid PNG row filter")
    if not method:
        return
    for i, value in enumerate(row):
        a = row[i - stride] if i >= stride else 0
        b = previous[i]
        if method == 1:
            add = a
        elif method == 2:
            add = b
        elif method == 3:
            add = (a + b) // 2
        else:
            c = previous[i - stride] if i >= stride else 0
            # Paeth predictor, PNG specification section 9.4.
            pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
            add = a if pa <= pb and pa <= pc else b if pb <= pc else c
        row[i] = (value + add) & 255


def png_subject(data, width, height, depth, mode, alpha):
    """Measure visible pixels at alpha >= 128. Decode common PNGs, including indexed tRNS."""
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[mode]
    bits = depth * channels
    stride, length = max(1, bits // 8), (width * bits + 7) // 8
    decoder = zlib.decompressobj()
    expected = height * (1 + length)
    raw = decoder.decompress(data, expected + 1)
    if not decoder.eof or decoder.unused_data or len(raw) != expected:
        raise ValueError("invalid PNG pixel data")
    if mode in (0, 2):
        if alpha:
            return None  # Color-key transparency needs a separate decoder.
        return 0, 0, width, height
    left, top, right, bottom = width, height, 0, 0
    previous = bytes(length)
    for y in range(height):
        start = y * (length + 1)
        row = bytearray(raw[start + 1:start + 1 + length])
        unfilter_png(row, previous, stride, raw[start])
        previous = row
        for x in range(width):
            if mode == 3:
                shift = 8 - depth - (x * depth % 8)
                index = (row[x * depth // 8] >> shift) & ((1 << depth) - 1)
                opacity = alpha[index] if index < len(alpha) else 255
            else:
                opacity = row[(x + 1) * stride - depth // 8]
            if opacity >= 128:
                left, right = min(left, x), max(right, x + 1)
                top, bottom = min(top, y), y + 1
    return left, top, right, bottom


def check_icon(path):
    if not path.exists():
        warn("missing icon: " + path.name)
        return
    if path.stat().st_size > 100 * 1024:
        warn(f"{path.name}: consider reducing icon size to 100 KiB or less")
    if path.stat().st_size > 4 * 1024 * 1024:
        warn(f"{path.name}: too large for local icon inspection")
        return
    png = path.read_bytes()
    if not png.startswith(PNG_SIGNATURE) or png[12:16] != b"IHDR":
        raise ValueError(f"{path.name}: expected PNG data")
    pos = 8
    compressed, alpha = bytearray(), b""
    while True:
        size, kind = struct.unpack_from(">I4s", png, pos)
        end = pos + 8 + size
        if end + 4 > len(png) or zlib.crc32(png[pos + 4:end]) != struct.unpack_from(">I", png, end)[0]:
            raise ValueError(f"{path.name}: damaged PNG chunk")
        chunk = png[pos + 8:end]
        pos = end + 4
        if kind == b"IHDR":
            width, height, depth, mode, comp, filt, interlace = struct.unpack(">IIBBBBB", chunk)
            if not width or not height or comp or filt or mode not in (0, 2, 3, 4, 6) or interlace > 1:
                raise ValueError("invalid PNG header")
        elif kind == b"tRNS":
            alpha = chunk
        elif kind == b"IDAT":
            compressed.extend(chunk)
        elif kind == b"IEND":
            break
    if not compressed:
        raise ValueError(f"{path.name}: PNG has no pixels")
    if width != height or width < 96:
        warn(f"{path.name}: expected a square canvas of at least 96 px")
    if interlace or max(width, height) > 1024 or depth not in ((1, 2, 4, 8) if mode == 3 else (8, 16)):
        warn(f"{path.name}: verify PNG margins manually (interlaced, large or uncommon format)")
        return
    box = png_subject(compressed, width, height, depth, mode, alpha)
    if box is None:
        warn(f"{path.name}: verify color-key transparency manually")
        return
    left, top, right, bottom = box
    if right <= left or bottom <= top:
        warn(f"{path.name}: no visible subject at alpha >= 128")
        return
    w, h = right - left, bottom - top
    print(f"  {path.name}: {width}x{height}, subject {w}x{h}, margins L/T/R/B "
          f"{left}/{top}/{width-right}/{height-bottom}")
    if min(left, top, width - right, height - bottom) == 0:
        warn(f"{path.name}: artwork touches an edge; leave a transparent margin")
    elif not 0.82 <= max(w / width, h / height) <= 0.90:
        warn(f"{path.name}: recommended subject size is about 86% of the canvas")


VARIANT_DIRS = ("bin", "scripts", "webs", "res")
INSTALLERS = ("install", "uninstall")


def stage_simple(source, payload, platform, config, check):
    names = {f"{d}-{p}" for d in VARIANT_DIRS for p in PLATFORMS}
    names.update(f"{action}-{p}.sh" for action in INSTALLERS for p in PLATFORMS)
    ignore = shutil.ignore_patterns(*IGNORED)

    def skip(directory, files):
        skipped = set(ignore(directory, files))
        if Path(directory) == source:
            skipped.update(names)
            skipped.update((".valid", "version"))
            skipped.update(s for s in files if s.startswith("bin-"))
        return skipped

    if any(f.is_dir() for f in source.glob("bin-*")) and not (source / ("bin-" + platform)).is_dir():
        raise ValueError("missing platform binary directory: bin-" + platform)
    # Don't accidentally pack all the ABI files in a legacy multi-binary layout.
    legacy = [source / d for d in ("bin_32", "bin_64", "variants")]
    legacy.extend(source / "bin" / f"{source.name}-{abi}" for abi in ("arm", "arm32", "arm64", "aarch64"))
    if any(path.exists() for path in legacy):
        raise ValueError("legacy or custom layout needs explicit file mappings; use --rule")
    if any((source / name).exists() for name in ("shell", "scripts-dev")):
        warn("review development files under the payload; use --rule to include only runtime files")
    shutil.copytree(source, payload, symlinks=True, ignore=skip)
    for directory in VARIANT_DIRS:
        variant = source / (directory + "-" + platform)
        if variant.is_symlink():
            raise ValueError(f"refusing symlink: {variant}")
        if variant.exists():
            merge_directory(variant, payload / directory)
    for action in INSTALLERS:
        variant = source / f"{action}-{platform}.sh"
        if variant.exists() or variant.is_symlink():
            dest = payload / (action + ".sh")
            if path_kind(variant) != "file" or dest.is_symlink():
                raise ValueError(f"invalid installer: {variant}")
            shutil.copy2(variant, dest)
    prepare_downloaded_binary(config, payload, check)
    for entry in payload.rglob("*"):
        if entry.is_symlink():
            if Path(os.readlink(entry)).is_absolute() or payload not in entry.resolve(strict=True).parents:
                raise ValueError(f"symbolic link must stay inside the payload: {entry.relative_to(payload)}")
        elif entry.is_file():
            # Like the server's --prepared mode, retain source permissions.
            # Drop special bits, which are never needed for a plugin.
            entry.chmod(entry.stat().st_mode & 0o777)
        elif not entry.is_dir():
            raise ValueError(f"unsupported payload entry: {entry.relative_to(payload)}")
    if not (payload / "scripts").is_dir():
        raise ValueError(f"missing {payload.name}/scripts/")
    page = payload / "webs" / f"Module_{payload.name}.asp"
    if not page.is_file():
        raise ValueError(f"missing {page.relative_to(payload.parent)}")
    # Keep the developer tool's automatic executable bits for simple projects.
    for script in [payload / "install.sh", payload / "uninstall.sh", *(payload / "scripts").rglob("*.sh")]:
        if script.is_file() and not script.is_symlink():
            script.chmod((script.stat().st_mode & 0o777) | 0o111)


def stage(source, payload, platform, config, rules, check):
    module = config["module"]
    if rules:
        _, common, settings = rules
        selected = settings[platform]
        payload.mkdir()
        apply_selection(source, payload, common)
        apply_selection(source, payload, selected)
        prepare_icon(source, payload, module, selected.icon or common.icon)
        add_links(payload, dict(common.links + selected.links))
    else:
        stage_simple(source, payload, platform, config, check)
    installer = payload / "install.sh"
    if not installer.is_file() or installer.is_symlink():
        raise ValueError(f"missing or invalid {module}/install.sh")
    for name, text in ((".valid", platform), ("version", config["version"])):
        dest = payload / name
        dest.write_bytes((text + "\n").encode("utf-8"))
        dest.chmod(0o644)
    icon = payload / "res" / f"icon-{module}.png"
    if icon.is_symlink():
        raise ValueError("the packaged icon must be a regular file")
    check_icon(icon)
    if check:
        inspect_scripts(payload)


def inspect_scripts(payload):
    # Advisory only. Do not execute plugin code or interpret shell expressions.
    patterns = [
        (r"\b(?:cp|mv|rsync)\b.*\s[\x22\x27]?/koolshare/?[\x22\x27]?\s*(?:$|[;&|])",
         "review bulk copy into the software-center root"),
        (r"\b(?:nvram\s+(?:set|unset)\s+['\"]?(?:sc_skin|sc_url)|"
         r"dbus\s+(?:set|remove)\s+['\"]?(?:softcenter_home_url|softcenter_version))\b",
         "review write to shared software-center settings"),
        (r"(?:\b(?:rm|cp|mv|install|ln|sed)\s+.*|>{1,2}\s*)/koolshare/"
         r"(?:\.valid|\.soft_ver\w*|bin/(?:httpdb|dbus|sc-endpoint|sc-platform|kscore\.sh)|scripts/(?:base|ks_app_install|ks_tar_install)\.sh"
         r"|webs/Module_Softcenter\.asp|res/softcenter\.css)\b",
         "review access to a shared software-center file"),
    ]
    for name in ("install.sh", "uninstall.sh"):
        path = payload / name
        if not path.is_file():
            continue
        if not path.stat().st_mode & 0o111:
            warn(f"{name}: no executable bit; check source permissions")
        roots = set()
        for number, line in enumerate(path.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            if not line.lstrip().startswith("#"):
                # Recognize common literal aliases without evaluating any shell.
                for variable in roots:
                    line = re.sub(r"\$(?:\{" + variable + r"\}|" + variable + r"\b)", "/koolshare", line)
                assigned = re.match(r"""^\s*(?:export\s+)?([A-Za-z_]\w*)=['"]?/koolshare/?['"]?\s*$""", line)
                if assigned:
                    roots.add(assigned.group(1))
                for pattern, message in patterns:
                    if re.search(pattern, line):
                        warn(f"{name}:{number}: {message}")


class PortableTarInfo(tarfile.TarInfo):
    """Use the modern tarfile representation for non-device entries on Python 3.8."""
    def tobuf(self, *args, **kwargs):
        data = super().tobuf(*args, **kwargs)
        if sys.version_info >= (3, 9):
            return data
        # The last 512 bytes contain the actual header, after any PAX headers.
        header = bytearray(data[-512:])
        if header[329:345] == b"0000000\0" * 2:
            header[329:345] = bytes(16)
            header[148:156] = b" " * 8
            header[148:156] = b"%06o\0 " % sum(header)
        return data[:-512] + header


def make_archive(payload, output, *, prepared):
    # Server --prepared appends metadata after the regular files. Rule
    # packages include it in the normal alphabetical traversal instead.
    metadata = [f"{payload.name}/{key}" for key in (".valid", "version")] if prepared else []

    def select(entry):
        return None if entry.name in metadata else normalize(entry)

    def normalize(entry):
        if not (entry.isdir() or entry.isfile() or entry.issym() or entry.islnk()):
            raise ValueError(f"unsupported package entry: {entry.name}")
        entry.uid = entry.gid = entry.mtime = 0
        entry.uname = entry.gname = "root"
        # Production stores links as 0755. Linux ext4 usually reports 0777.
        if entry.isdir() or entry.issym():
            entry.mode = 0o755
        return entry

    with output.open("wb") as raw:
        with gzip.GzipFile(filename="", fileobj=raw, mode="wb", mtime=0, compresslevel=9) as compressed:
            with tarfile.open(fileobj=compressed, mode="w|", format=tarfile.PAX_FORMAT,
                              tarinfo=PortableTarInfo) as archive:
                archive.add(payload, arcname=payload.name, filter=select)
                for name in metadata:
                    archive.add(payload.parent / name, arcname=name, filter=normalize)


def file_digest(path, algorithm):
    digest = hashlib.new(algorithm)
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def choose_platforms(source, config, rules, args):
    declared = config.get("platforms")
    if rules:
        if rules[0] != config["module"]:
            raise ValueError("rule module must match config.json.js")
        if config.get("binary_url"):
            raise ValueError("use locally prepared binaries with --rule, not binary_url")
    if args.all:
        targets = declared or (rules[2] if rules else ACTIVE)
    else:
        targets = [select_platform(source, args.platform)]
    for platform in targets:
        if declared and platform not in declared:
            raise ValueError(f"{platform} is missing from platforms in config.json.js")
        if rules and platform not in rules[2]:
            raise UnsupportedPlatform(f"{config['module']} has no rule for {platform}")
    return [p for p in PLATFORMS if p in targets]


def destinations(root, source, targets, args, filenames):
    if args.check:
        return {}
    base = args.output_dir or (root / "dist" if args.all else None)
    outputs = {}
    for platform in targets:
        directory = (base / platform) if base else root
        if directory.is_symlink() or (directory.exists() and not directory.is_dir()):
            raise ValueError(f"invalid output directory: {directory}")
        directory = directory.resolve()
        if directory == source or source in directory.parents or (base and directory == root):
            raise ValueError("output directory overlaps plugin source")
        for filename in filenames:
            path = directory / filename
            if path.is_symlink() or (path.exists() and not path.is_file()):
                raise ValueError(f"unsafe output path: {path}")
        outputs[platform] = directory
    return outputs


def build(root, args):
    config = read_config(root)
    module = config["module"]
    source = root / module
    if not source.is_dir() or source.is_symlink():
        raise ValueError(f"missing payload directory: {source}")
    rules = read_rule(args.rule) if args.rule else None
    targets = choose_platforms(source, config, rules, args)
    filename = module + ".tar.gz"
    filenames = (filename, "version", "config.json.js")
    outputs = destinations(root, source, targets, args, filenames)
    lock = root / ".plugin-build.lock"
    try:
        lock.mkdir()
    except FileExistsError:
        raise ValueError(f"build already running or stale lock: {lock}")
    try:
        with tempfile.TemporaryDirectory(prefix=".plugin-build-", dir=str(root)) as temp:
            work = Path(temp)
            for platform in targets:
                print(f"{module} {config['version']} [{platform}]")
                folder = work / platform
                folder.mkdir()
                payload = folder / module
                stage(source, payload, platform, config, rules, args.check)
                if args.check:
                    print("  check OK")
                    continue
                make_archive(payload, folder / filename, prepared=not rules)
                digest = file_digest(folder / filename, "md5")
                metadata = dict(config, md5=digest)
                if digest != config.get("md5") or not metadata.get("build_date"):
                    metadata["build_date"] = datetime.now().strftime("%Y-%m-%d_%H:%M:%S")
                write_config(folder / "config.json.js", metadata)
                (folder / "version").write_text(config["version"] + "\n" + digest + "\n", encoding="utf-8")
                print(f"  {outputs[platform] / filename} MD5 {digest}")
            # Validate the whole batch before replacing any earlier output.
            for platform, dest in outputs.items():
                dest.mkdir(parents=True, exist_ok=True)
                with tempfile.TemporaryDirectory(prefix=".publish-", dir=str(dest)) as tmp:
                    for name in filenames:
                        shutil.move(str(work / platform / name), str(Path(tmp) / name))
                    for name in filenames:
                        os.replace(Path(tmp) / name, dest / name)
    finally:
        lock.rmdir()


def main():
    parser = argparse.ArgumentParser(prog="build.py", description=__doc__)
    parser.add_argument("--version", action="version", version="%(prog)s " + BUILDER_VERSION)
    action = parser.add_mutually_exclusive_group()
    action.add_argument("--init", action="store_true", help="interactively initialize a demo plugin")
    action.add_argument("--platform", choices=PLATFORMS, help="defaults to <module>/.valid")
    action.add_argument("--all", action="store_true", help="build declared platforms into dist/<platform>/")
    parser.add_argument("--rule", type=Path, help="explicit schema 2 packaging rule")
    parser.add_argument("--check", action="store_true", help="check staged files offline; write no package or metadata")
    parser.add_argument("--output-dir", type=Path, help="save separate outputs in DIR/<platform>/")
    args = parser.parse_args()
    if args.init and (args.rule or args.check or args.output_dir):
        parser.error("--init must be used alone")
    try:
        if args.init:
            init_project(Path.cwd())
        else:
            build(Path.cwd(), args)
    except UnsupportedPlatform as exc:
        parser.exit(3, f"build.py: {exc}\n")
    except (EOFError, KeyboardInterrupt):
        parser.exit(1, "build.py: cancelled\n")
    except (OSError, ValueError, RuntimeError, tarfile.TarError, shutil.Error, struct.error, zlib.error) as exc:
        parser.exit(1, f"build.py: {exc}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
