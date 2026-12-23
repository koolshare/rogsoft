#!/usr/bin/env python3
"""Offline CLI tests. Everything, including the example payload, stays in a temp directory."""

import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BUILDER = ROOT / "build.py"
PLATFORMS = ("hnd", "mtk", "qca", "ipq32", "ipq64")


class DeveloperBuildTest(unittest.TestCase):
    def cli(self, *args, code=0, stdin=""):
        result = subprocess.run([sys.executable, "-IS", BUILDER, *args], cwd=self.root,
                                input=stdin, text=True, capture_output=True)
        self.assertEqual(result.returncode, code, result.stdout + result.stderr)
        self.assertNotIn("Traceback", result.stderr)
        self.assertFalse(list(self.root.glob(".plugin-build-*")))
        return result

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.payload = self.root / "demo"
        self.config = self.root / "config.json.js"
        self.cli("--init", stdin="demo\n测试\n插件测试\n作者\n工具\n\n" + " ".join(PLATFORMS) + "\nn\n")
        self.original = self.config.read_bytes()
        self.rule = json.loads((ROOT / "doc/examples/rules/demo.json").read_bytes())
        self.rulefile = self.root / "rule.json"
        self.icon = self.payload / "res/icon-demo.png"

    def file(self, name, data):
        path = self.payload / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        return path

    def save_rule(self):
        self.rulefile.write_text(json.dumps(self.rule))

    def test_init_icon_theme_and_offline_check(self):
        self.assertEqual(self.cli("--version").stdout.strip(), "build.py 2.0.0")
        self.assertEqual(self.icon.read_bytes(), (ROOT / "doc/examples/icon-demo.png").read_bytes())
        page = (self.payload / "webs/Module_demo.asp").read_text()
        for skin in ("ASUSWRT", "ROG", "TUF", "TS"):
            self.assertIn(skin, page)
        result = self.cli("--all", "--check")
        self.assertEqual(result.stdout.count("subject 82x82, margins L/T/R/B 7/7/7/7"), 5)
        self.assertEqual(result.stderr, "")
        self.assertEqual(self.config.read_bytes(), self.original)
        self.assertEqual(sorted(p.name for p in self.root.iterdir()), ["config.json.js", "demo"])
        self.cli("--init", code=1)

    def test_single_metadata_and_reproducibility(self):
        self.cli()
        data = (self.root / "demo.tar.gz").read_bytes()
        md5 = hashlib.md5(data).hexdigest()
        self.assertEqual(json.loads(self.config.read_bytes())["md5"], md5)
        self.assertEqual((self.root / "version").read_text().splitlines(), ["0.1.0", md5])
        (self.payload / "install.sh").touch()
        self.cli("--platform", "hnd", "--output-dir", "out")
        self.assertEqual((self.root / "out/hnd/demo.tar.gz").read_bytes(), data)
        (self.payload / ".valid").write_text("hnd qca\n")
        self.cli(code=1)
        self.cli("--platform", "qca")
        self.assertEqual((self.payload / ".valid").read_text(), "hnd qca\n")

    def test_simple_variants_all_targets(self):
        self.file("bin/helper", b"shared")
        self.file("data/nested.tar.gz", b"keep me")
        for p in PLATFORMS:
            for d, filename in (("bin", "demo"), ("scripts", "status.sh"),
                                ("webs", "Module_demo.asp"), ("res", "theme.css")):
                self.file(f"{d}-{p}/{filename}", p.encode())
            for action in ("install", "uninstall"):
                self.file(f"{action}-{p}.sh", p.encode())
        self.cli("--all")
        self.assertEqual(self.config.read_bytes(), self.original)
        for p in PLATFORMS:
            with tarfile.open(self.root / "dist" / p / "demo.tar.gz") as tf:
                self.assertEqual(tf.getnames()[-2:], ["demo/.valid", "demo/version"])
                self.assertEqual(tf.extractfile("demo/.valid").read(), (p + "\n").encode())
                for name in ("bin/demo", "scripts/status.sh", "webs/Module_demo.asp", "res/theme.css",
                             "install.sh", "uninstall.sh"):
                    self.assertEqual(tf.extractfile("demo/" + name).read(), p.encode())
                original = (self.payload / f"scripts-{p}/status.sh").stat().st_mode & 0o777
                self.assertEqual(tf.getmember("demo/scripts/status.sh").mode, original | 0o111)
                self.assertEqual(tf.extractfile("demo/data/nested.tar.gz").read(), b"keep me")
                self.assertEqual(tf.extractfile("demo/bin/helper").read(), b"shared")
                self.assertFalse(any("-" + other in name for other in PLATFORMS for name in tf.getnames()))

    def test_failed_batch_preserves_previous_outputs(self):
        self.file("bin-hnd/program", b"arm")
        previous = self.root / "dist/hnd/demo.tar.gz"
        previous.parent.mkdir(parents=True)
        previous.write_bytes(b"old")
        result = self.cli("--all", code=1)
        self.assertIn("bin-mtk", result.stderr)
        self.assertEqual(previous.read_bytes(), b"old")
        self.assertEqual(self.config.read_bytes(), self.original)
        self.assertFalse((self.root / "dist/mtk").exists())
        self.assertFalse((self.root / ".plugin-build.lock").exists())

    def test_rule_order_icon_and_relative_links(self):
        alternate = (ROOT / "cdn/cdn/res/icon-cdn.png").read_bytes()
        self.file("variants/mtk/icon.png", alternate)
        self.file("scripts/debug-1", b"remove")
        self.file("variants/mtk/override.sh", b"override")
        self.rule["platforms"]["mtk"].update(
            copy=[{"from": "variants/mtk/override.sh", "to": "scripts/demo_status.sh", "executable": True}],
            exclude=["scripts/debug-*"],
            links=[{"path": "bin/status", "target": "scripts/demo_status.sh"}])
        self.save_rule()
        self.cli("--rule", self.rulefile, "--all")
        for p in PLATFORMS:
            with tarfile.open(self.root / "dist" / p / "demo.tar.gz") as tf:
                self.assertEqual(tf.extractfile("demo/res/icon-demo.png").read(),
                                 alternate if p == "mtk" else self.icon.read_bytes())
                self.assertEqual("demo/scripts/debug-1" in tf.getnames(), p != "mtk")
                self.assertFalse(any(name.startswith("demo/variants") for name in tf.getnames()))
                if p == "mtk":
                    self.assertEqual(tf.getmember("demo/bin/status").linkname, "../scripts/demo_status.sh")
                    self.assertEqual(tf.getmember("demo/bin/status").mode, 0o755)
                    self.assertEqual(tf.getmember("demo/scripts/demo_status.sh").mode, 0o755)
                    self.assertEqual(tf.extractfile("demo/scripts/demo_status.sh").read(), b"override")

    def test_invalid_rule_paths_and_keys(self):
        for section in [
            {"include": ["../config.json.js"]}, {"include": ["/etc"]},
            {"include": [".valid"]}, {"include": ["scripts", "scripts"]},
            {"exclude": ["scripts/*"]}, {"unknown": []},
            {"copy": [{"from": "install.sh", "to": "version"}]},
            {"links": [{"path": "bin/status", "target": "missing"}]},
        ]:
            with self.subTest(section=section):
                self.rule["platforms"]["hnd"] = section
                self.save_rule()
                self.cli("--rule", self.rulefile, "--check", code=1)
        self.rulefile.write_text('{"schema":2,"schema":2,"platforms":{"hnd":{}},"module":"demo"}')
        self.cli("--rule", self.rulefile, "--check", code=1)
        del self.rule["platforms"]["hnd"]
        self.save_rule()
        self.cli("--rule", self.rulefile, "--all", "--check", code=3)
        self.rule["module"] = "wrong"
        self.save_rule()
        self.cli("--rule", self.rulefile, "--check", code=1)

    def test_elf_checks_machine_and_class(self):
        header = b"\x7fELF\x01\x01" + bytes(12) + b"\x28\x00"
        self.file("bin/core", header)
        mapping = {"from": "bin/core", "to": "bin/demo", "elf": {"bits": 32, "machine": 40}}
        self.rule["platforms"]["hnd"] = {"copy": [mapping]}
        self.save_rule()
        self.cli("--rule", self.rulefile, "--check")
        for bits, machine in ((64, 40), (32, 183), (16, 40)):
            mapping["elf"] = {"bits": bits, "machine": machine}
            self.save_rule()
            self.cli("--rule", self.rulefile, "--check", code=1)

    def test_source_and_destination_links(self):
        (self.payload / "scripts/outside").symlink_to(self.config)
        self.cli("--check", code=1)
        self.save_rule()
        self.cli("--rule", self.rulefile, "--check", code=1)
        (self.payload / "scripts/outside").unlink()
        (self.root / "demo.tar.gz").symlink_to(self.config)
        self.cli(code=1)
        self.cli("--output-dir", "demo", code=1)
        self.assertEqual(self.config.read_bytes(), self.original)

    def test_check_audits_scripts_without_running_them(self):
        self.file("install.sh", b"""#!/bin/sh
touch UNEXPECTED
ks=/koolshare
cp -a . "$ks/"
cp .valid "$ks/.valid"
nvram set sc_skin=TUF
dbus set softcenter_home_url=wrong
""")
        self.file("uninstall.sh", b"rm -f /koolshare/bin/sc-platform\n")
        result = self.cli("--check")
        for marker in ("install.sh:4:", "install.sh:5:", "install.sh:6:", "install.sh:7:", "uninstall.sh:1:"):
            self.assertIn(marker, result.stderr)
        self.assertFalse((self.root / "UNEXPECTED").exists())
        self.assertFalse((self.root / "demo.tar.gz").exists())

    def test_no_download_in_check_mode(self):
        cfg = json.loads(self.original)
        cfg.update(binary_url="https://example.invalid/program", binary_sha256="f" * 64)
        self.config.write_text(json.dumps(cfg))
        self.assertIn("download not tested", self.cli("--check").stderr)
        self.save_rule()
        self.cli("--rule", self.rulefile, "--check", code=1)
        cfg.update(binary_sha256="not-a-checksum")
        self.config.write_text(json.dumps(cfg))
        self.cli("--check", code=1)

    def test_missing_and_broken_icons(self):
        data = bytearray(self.icon.read_bytes())
        self.icon.unlink()
        self.assertIn("missing icon", self.cli("--check").stderr)
        data[-1] ^= 1
        self.icon.write_bytes(data)
        self.assertIn("damaged PNG", self.cli("--check", code=1).stderr)

    def test_legacy_ambiguity_and_platform_restrictions(self):
        cfg = json.loads(self.original)
        cfg["platforms"] = ["hnd"]
        self.config.write_text(json.dumps(cfg))
        self.cli("--platform", "qca", code=1)
        self.cli("--platform", "hnd", "--all", code=2)
        self.assertEqual(self.cli("--all", "--check").stdout.count("check OK"), 1)
        self.file("bin_64/demo", b"legacy")
        self.assertIn("--rule", self.cli("--check", code=1).stderr)

    def test_template_installs_only_declared_binary(self):
        for name in ("install.sh", "uninstall.sh"):
            self.assertNotIn("$ks/bin/demo", (self.payload / name).read_text())
        self.root = self.root / "binary-project"
        self.root.mkdir()
        self.cli("--init", stdin="httpdb\ndemo\nDemo\nTest\nTester\nTools\n\nhnd mtk\np\n")
        self.assertFalse((self.root / "httpdb").exists())
        for name in ("install.sh", "uninstall.sh"):
            self.assertIn("$ks/bin/demo", (self.root / "demo" / name).read_text())
        self.cli("--all", "--check")

    def test_busy_lock_is_not_removed(self):
        lock = self.root / ".plugin-build.lock"
        lock.mkdir()
        self.cli("--all", code=1)
        self.assertTrue(lock.is_dir())


if __name__ == "__main__":
    unittest.main()
