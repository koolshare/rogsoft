"""Run the packaged ash endpoint with isolated router paths and a fake dbus."""
import re
import shutil
import socket
import subprocess
import tempfile
import time
import unittest
from pathlib import Path

CORE = Path(__file__).resolve().parents[2] / "softcenter" / "softcenter"
BUSYBOX = shutil.which("busybox")
REPOS = {"hnd": "rogsoft", "mtk": "mtksoft", "qca": "qcasoft",
         "ipq32": "ipq32soft", "ipq64": "ipq64soft"}


@unittest.skipUnless(BUSYBOX and shutil.which("flock"), "requires BusyBox ash and flock")
class EndpointBootTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.home = self.root / "koolshare"
        self.bin = self.home / "bin"
        self.bin.mkdir(parents=True)
        self.endpoint = self.bin / "sc-endpoint"
        self.url = self.root / "softcenter_home_url"
        self.repo = self.root / "softcenter_repo"
        self.writes = self.root / "writes"
        text = (CORE / "bin/sc-endpoint").read_text()
        text = re.sub(r"/(?:rom/etc/koolshare|koolshare|cifs2|tmp)\b",
                      lambda m: str(self.root) + m[0], text)
        # BusyBox can prefer its own pidof/logger applets over PATH.
        text = text.replace("pidof skipd", "test-pidof skipd").replace("logger -t", "test-logger -t")
        text = text.replace("left=120", "left=6")  # Bound the worker on test failure.
        self.tool("sc-endpoint", text.split("\n", 1)[1])
        self.tool("test-logger", 'echo "$*" >> log')
        self.tool("test-pidof", 'test "$1" = skipd && test ! -e stopped')
        self.tool("nvram", 'test "$1" = get && cat "nvram_$2" 2>/dev/null')
        self.tool("dbus", """
case "$1" in
    get) [ ! -f fail-read ] || exit 1
         if [ -f "$2" ]; then cat "$2"; else echo; fi ;;
    set) echo "$2" >> writes
         [ ! -f drop-write ] || exit 0
         printf '%s' "${2#*=}" > "${2%%=*}" ;;
    *) exit 2 ;;
esac
""")

    def tool(self, name, body):
        f = self.bin / name
        f.write_text(f"#!{BUSYBOX} ash\n{body}\n")
        f.chmod(0o755)

    def invoke(self, mode, path=None, ok=True):
        p = subprocess.run([str(path or self.endpoint), mode], cwd=self.root,
                           capture_output=True, text=True, timeout=5)
        self.assertEqual(p.returncode == 0, ok, p.stderr)
        return p.stdout.strip()

    def mark(self, tag):
        shutil.copyfile(CORE / ("bin-" + tag) / "sc-platform", self.bin / "sc-platform")

    def test_fresh_without_valid_cdn_plugin_or_model(self):
        (self.root / "nvram_sc_url").write_text("https://obsolete.invalid")
        for tag, repo in REPOS.items():
            with self.subTest(platform=tag):
                self.mark(tag)
                self.assertEqual(self.invoke("init"), "https://asusgo.koolcenter.com/" + repo)
                self.assertEqual(self.repo.read_text(), repo)
                self.url.unlink()

    def test_existing_source_and_preference_survive(self):
        self.mark("hnd")
        (self.root / "cdn_mode").write_text("direct")
        self.assertEqual(self.invoke("init"), "https://rogsoft.ddnsto.com")
        for source in ["https://rogsoft.ddnsto.com", "https://asusgo.koolcenter.com/rogsoft",
                       "http://mirror.example:8000/custom/"]:
            self.url.write_text(source)
            before = self.writes.read_bytes()
            self.assertEqual(self.invoke("init"), source)
            self.assertEqual(self.invoke("get"), source)
            self.assertEqual(self.writes.read_bytes(), before)
        self.url.write_text("malformed value")
        self.invoke("init", ok=False)
        self.assertEqual(self.url.read_text(), "malformed value")

    def test_valid_rom_and_cifs2_priority(self):
        self.mark("ipq32")
        valid = self.home / ".valid"
        for tag in ["hnd_v7", "hnd_v8"]:
            valid.write_text(tag)
            self.assertEqual(self.invoke("platform"), "rogsoft")
            self.assertEqual(valid.read_text(), tag)
        valid.write_text("  \n")
        self.assertEqual(self.invoke("platform"), "ipq32soft")
        rom = self.root / "rom/etc/koolshare/bin"
        rom.mkdir(parents=True)
        (self.bin / "sc-platform").rename(rom / "sc-platform")
        self.assertEqual(self.invoke("platform"), "ipq32soft")
        other = self.root / "cifs2/.koolshare/bin"
        other.mkdir(parents=True)
        (other / "sc-platform").write_text("qca\n")
        shutil.copy2(self.endpoint, other)
        self.assertEqual(self.invoke("platform", other / "sc-endpoint"), "qcasoft")

    def test_legacy_models_and_no_blind_hnd_default(self):
        self.invoke("init", ok=False)
        self.assertFalse(self.url.exists())
        (self.home / "cdn").mkdir()
        (self.home / "cdn/platform").write_text("ipq64")
        self.assertEqual(self.invoke("platform"), "ipq64soft")
        (self.root / "nvram_odmpid").write_text("unknown")
        for model, repo in [("GS7", "mtksoft"), ("GS7_MAGIC", "mtksoft"),
                            ("GS7_PRO", "rogsoft"), ("GS7_PRO_MAX", "rogsoft"),
                            ("RT-AX86U", "rogsoft"), ("RT-AX89X", "qcasoft")]:
            (self.root / "nvram_productid").write_text(model)
            self.assertEqual(self.invoke("platform"), repo)

    def test_delayed_database_and_duplicate_boot(self):
        self.mark("mtk")
        (self.root / "stopped").touch()
        self.invoke("boot")
        (self.root / "stopped").unlink()
        sock = socket.socket(socket.AF_UNIX)
        self.addCleanup(sock.close)
        (self.root / "tmp").mkdir(exist_ok=True)
        sock.bind(str(self.root / "tmp/.skipd_server_sock"))
        error = self.root / "fail-read"
        error.touch()
        self.invoke("boot")
        time.sleep(1.2)
        self.assertFalse(self.writes.exists())
        error.unlink()
        for _ in range(40):
            if self.url.exists() and self.url.read_text():
                break
            time.sleep(0.1)
        self.assertEqual(self.url.read_text(), "https://asusgo.koolcenter.com/mtksoft")
        self.assertEqual(len(self.writes.read_text().splitlines()), 2)

    def test_write_failure_and_explicit_switch(self):
        self.mark("ipq64")
        drop = self.root / "drop-write"
        drop.touch()
        self.invoke("init", ok=False)
        self.assertFalse(self.url.exists())
        drop.unlink()
        self.assertEqual(self.invoke("direct"), "https://ipq64soft.ddnsto.com")
        self.assertEqual(self.invoke("cdn"), "https://asusgo.koolcenter.com/ipq64soft")
        (self.root / "softcenter_installing_name").write_text("busy")
        self.invoke("direct", ok=False)
        self.assertEqual(self.invoke("init"), "https://asusgo.koolcenter.com/ipq64soft")
