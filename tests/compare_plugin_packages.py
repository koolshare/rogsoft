#!/usr/bin/env python3
"""Compare offline rule builds with a local checkout of the production builder."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile

ROOT = Path(__file__).resolve().parents[1]
SITES = dict(hnd="rogsoft", mtk="mtksoft", qca="qcasoft", ipq32="ipq32soft", ipq64="ipq64soft")
RULES = ("fakehttp", "gostun", "fixit", "tailscale", "rog", "cdn")
MODULES = RULES + ("floatip",)


def inspect(archive, module, platform, version):
    files = {}
    with tarfile.open(archive) as tf:
        for item in tf:
            key = item.name
            if key in files or Path(key).parts[0] != module or ".." in Path(key).parts:
                raise ValueError(f"unexpected archive path: {key}")
            data = tf.extractfile(item).read() if item.isfile() else b""
            files[key] = (item.type, item.mode, item.linkname, hashlib.sha256(data).hexdigest())
        for name, expected in [(".valid", platform), ("version", version)]:
            if tf.extractfile(f"{module}/{name}").read().decode().strip() != expected:
                raise ValueError(f"invalid {name}: {archive}")
        icon = tf.extractfile(f"{module}/res/icon-{module}.png").read()
    return files, icon


def manifest(folder):
    return {p.relative_to(folder): hashlib.sha256(p.read_bytes()).digest()
            for p in folder.rglob("*") if p.is_file()}


def compare(args, module, temp):
    project = args.source_root / module
    rule = args.server / "build-rules" / (module + ".json")
    sample = ROOT / "doc/examples/rules" / rule.name
    if module in RULES and json.loads(rule.read_bytes()) != json.loads(sample.read_bytes()):
        raise ValueError(f"rule example differs from server: {module}")
    version = json.loads((project / "config.json.js").read_bytes())["version"]
    dest = temp / module
    run = [sys.executable, "-IS", ROOT / "build.py", "--all", "--output-dir", dest]
    if module in RULES:
        run.extend(["--rule", sample])
    subprocess.run(run, cwd=project, check=True)
    failures = 0
    for platform, site in SITES.items():
        source = project
        if module not in RULES and args.generic_inputs:
            # --prepared preserves source file modes, which vary by checkout.
            source = args.generic_inputs / site / module
            if json.loads((source / "config.json.js").read_bytes())["version"] != version:
                raise ValueError(f"input version mismatch: {site}/{module}")
            if manifest(project / module) != manifest(source / module):
                raise ValueError(f"input file mismatch: {site}/{module}")
            subprocess.run([sys.executable, "-IS", ROOT / "build.py", "--platform", platform,
                            "--output-dir", dest / "snapshot"], cwd=source, check=True)
            batch = dest / platform / (module + ".tar.gz")
            actual = dest / "snapshot" / platform / batch.name
            print(f"{module} {platform} same_as_batch={actual.read_bytes() == batch.read_bytes()}")
        base = dest / ("snapshot" if source != project else "") / platform
        name = module + ".tar.gz"
        ref = base / "reference.tar.gz"
        icon = base / ("icon-" + module + ".png")
        server = [args.server_python, "-IS", args.server / "build.py", "--source", source / module,
                  "--platform", platform, "--version", version, "--output", ref]
        if module in RULES:
            server.extend(["--rule", rule, "--icon-output", icon])
        else:
            server.append("--prepared")
            icon = source / module / "res" / icon.name
        subprocess.run(server, cwd=project, check=True)
        files, png = inspect(base / name, module, platform, version)
        raw = (base / name).read_bytes()
        md5 = hashlib.md5(raw).hexdigest()
        sha = hashlib.sha256(raw).hexdigest()
        if (json.loads((base / "config.json.js").read_bytes())["md5"] != md5 or
                (base / "version").read_text().splitlines() != [version, md5]):
            raise ValueError(f"stale developer metadata: {base}")
        refs = [("server", ref, icon)]
        if args.published_root:
            live = args.published_root / site
            refs.append(("published", live / module / name, live / "softcenter/softcenter/res" / icon.name))
            meta = json.loads((live / module / "config.json.js").read_bytes())
            if meta["version"] != version or meta["md5"] != hashlib.md5(refs[-1][1].read_bytes()).hexdigest():
                raise ValueError(f"published metadata mismatch: {site}/{module}")
        for kind, path, picture in refs:
            expected, other = inspect(path, module, platform, version)
            diff = sorted(k for k in set(files) | set(expected) if files.get(k) != expected.get(k))
            icons_ok = png == other == picture.read_bytes()
            equal = raw == path.read_bytes()
            print(f"{module} {platform} {version} {kind} md5={md5} sha256={sha} "
                  f"identical={equal} icons={icons_ok} diff={diff}", flush=True)
            if equal and icons_ok and not diff:
                continue
            # The distribution must match byte for byte. A local run of the
            # server code inherits symlink modes from the host filesystem.
            only_link_modes = diff == ["tailscale/bin/tailscale", "tailscale/bin/tailscaled"] and all(
                k in files and k in expected and files[k][0] == expected[k][0] == tarfile.SYMTYPE
                and files[k][1] == 0o755 and expected[k][1] == 0o777
                and files[k][2:] == expected[k][2:] for k in diff
            )
            if kind == "server" and module == "tailscale" and icons_ok and only_link_modes:
                print("  local filesystem symlink permissions differ (0755/0777)")
            else:
                failures += 1
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--server", required=True, type=Path)
    parser.add_argument("--server-python", default=sys.executable)
    parser.add_argument("--source-root", type=Path, default=ROOT)
    parser.add_argument("--published-root", type=Path)
    parser.add_argument("--generic-inputs", type=Path, help="optional platform source snapshots for --prepared")
    args = parser.parse_args()
    os.umask(0o022)
    args.server = args.server.resolve()
    if args.generic_inputs:
        args.generic_inputs = args.generic_inputs.resolve()
    args.source_root = args.source_root.resolve()
    with tempfile.TemporaryDirectory(prefix="kc-parity-") as temp:
        failures = sum(compare(args, module, Path(temp)) for module in MODULES)
    print(f"packages={len(MODULES) * len(SITES)} failed_comparisons={failures}")
    return int(bool(failures))


if __name__ == "__main__":
    sys.exit(main())
