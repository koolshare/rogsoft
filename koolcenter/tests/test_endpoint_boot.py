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
    remove) rm -f "$2" ;;
    *) exit 2 ;;
esac
""")

    def tool(self, name, body):
        f = self.bin / name
        f.write_text(f"#!{BUSYBOX} ash\n{body}\n")
        f.chmod(0o755)

    def invoke(self, mode, path=None, ok=True, args=()):
        p = subprocess.run([str(path or self.endpoint), mode, *args], cwd=self.root,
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
        valid = self.home / ".valid"
        for tag in ["hnd_v7", "hnd_v8"]:
            valid.write_text(tag)
            self.assertEqual(self.invoke("platform"), "rogsoft")
            self.assertEqual(valid.read_text(), tag)
        self.mark("ipq32")
        self.assertEqual(self.invoke("platform"), "ipq32soft")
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

    def test_lost_url_after_plugin_overwrites_shared_marker(self):
        valid = self.home / ".valid"
        for tag, repo in REPOS.items():
            self.mark(tag)
            for wrong in ["qca hnd", "qca\nhnd", "hnd" if tag == "qca" else "qca", "", None]:
                with self.subTest(platform=tag, wrong=wrong):
                    if wrong is None:
                        valid.unlink()
                    else:
                        valid.write_text(wrong)
                    self.repo.write_text("wrong")
                    self.assertEqual(self.invoke("get"), "https://asusgo.koolcenter.com/" + repo)
                    self.assertEqual(self.repo.read_text(), repo)
                    self.assertEqual(valid.read_text() if valid.exists() else None, wrong)
                    self.url.unlink()

    def test_rom_wins_and_legacy_model_beats_shared_marker(self):
        rom = self.root / "rom/etc/koolshare/bin"
        rom.mkdir(parents=True)
        (rom / "sc-platform").write_text("hnd")
        self.mark("qca")
        (self.home / ".valid").write_text("mtk")
        self.assertEqual(self.invoke("platform"), "rogsoft")
        (rom / "sc-platform").write_text("hnd qca")
        self.assertEqual(self.invoke("platform"), "qcasoft")
        (self.bin / "sc-platform").unlink()
        (self.root / "nvram_productid").write_text("RT-BE88U")
        self.assertEqual(self.invoke("platform"), "rogsoft")

    def test_ambiguous_marker_is_not_a_platform(self):
        (self.home / ".valid").write_text("qca hnd")
        self.invoke("init", ok=False)
        self.assertFalse(self.url.exists())
        (self.home / "cdn").mkdir()
        (self.home / "cdn/platform").write_text("hnd")
        self.assertEqual(self.invoke("platform"), "rogsoft")

    def test_restart_preserves_source_but_reset_restores_platform_default(self):
        mode, original = self.root / "cdn_mode", self.root / "cdn_original"
        for tag, repo in REPOS.items():
            self.mark(tag)
            self.url.write_text("http://custom.example/repo")
            mode.write_text("direct")
            original.write_text("old")
            self.assertEqual(self.invoke("init"), "http://custom.example/repo")
            self.assertEqual(mode.read_text(), "direct")
            expected = "https://asusgo.koolcenter.com/" + repo
            self.assertEqual(self.invoke("reset", args=("wrong",)), expected)
            self.assertEqual(self.repo.read_text(), repo)
            self.assertFalse(mode.exists() or original.exists())
            self.url.unlink()
            self.assertEqual(self.invoke("init"), expected)

    def test_page_can_init_but_cannot_reset(self):
        self.mark("mtk")
        stub = (CORE / "scripts/ks_endpoint.sh").read_text().split("\n", 1)[1]
        stub = stub.replace(". /koolshare/scripts/base.sh", 'http_response() { echo "$1"; }')
        self.tool("rpc", stub.replace("/koolshare/bin/sc-endpoint", str(self.endpoint)))
        rpc = self.bin / "rpc"
        self.assertEqual(self.invoke("12", rpc, args=("init",)), "ok")
        self.assertEqual(self.url.read_text(), "https://asusgo.koolcenter.com/mtksoft")
        self.url.write_text("https://mirror.example/repo")
        self.assertEqual(self.invoke("13", rpc, ok=False, args=("reset",)), "failed")
        self.assertEqual(self.invoke("14", rpc, args=("init",)), "ok")
        self.assertEqual(self.url.read_text(), "https://mirror.example/repo")

    def test_reset_old_rom_fallback_and_readback(self):
        self.url.write_text("broken source")
        self.invoke("reset", ok=False, args=("https://unknown.invalid",))
        self.assertEqual(self.url.read_text(), "broken source")
        self.repo.write_text("rogsoft")
        drop = self.root / "drop-write"
        drop.touch()
        self.invoke("reset", ok=False, args=("rogsoft",))
        drop.unlink()
        self.assertEqual(self.invoke("reset", args=("rogsoft",)), "https://asusgo.koolcenter.com/rogsoft")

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

    def test_correct_only_cross_platform_official_roots(self):
        for tag, repo in REPOS.items():
            self.mark(tag)
            for source in REPOS.values():
                if repo == source:
                    continue
                for template in ("https://{}.ddnsto.com", "https://asusgo.koolcenter.com/{}"):
                    with self.subTest(tag=tag, url=template.format(source)):
                        self.url.write_text(template.format(source) + "/")
                        expected = template.format(repo)
                        self.assertEqual(self.invoke("init"), expected)
                        before = self.writes.read_bytes()
                        self.assertEqual(self.invoke("get"), expected)
                        self.assertEqual(self.writes.read_bytes(), before)

    def test_shared_marker_cannot_redirect_an_existing_source(self):
        (self.home / ".valid").write_text("hnd_v8")
        self.url.write_text("https://mtksoft.ddnsto.com")
        self.assertEqual(self.invoke("init"), self.url.read_text())
        self.assertEqual(self.url.read_text(), "https://mtksoft.ddnsto.com")
        self.mark("hnd")
        for url in ["https://rogsoft.ddnsto.com/", "https://mtksoft.ddnsto.com:8443",
                    "https://mtksoft.ddnsto.com/mirror", "https://mtksoft.ddnsto.com.example",
                    "https://asusgo.koolcenter.com/mtksoft/custom",
                    "https://other.example/mtksoft", "https://asusgo.koolcenter.com/other"]:
            self.url.write_text(url)
            self.assertEqual(self.invoke("init"), url)
            self.assertEqual(self.url.read_text(), url)

    def test_offline_package_exact_tags(self):
        src = (CORE / "scripts/ks_tar_install.sh").read_text()
        check = src[src.index("package_supports(){"):src.index("install_tar(){")]
        self.tool("package-check", check + 'package_supports "$@"')
        package = self.root / "package.valid"
        for tags, supported in [("hnd_v8", ["hnd"]), ("hnd_v7\r\n", ["hnd"]),
                                ("qca hnd_v8\nmtk", ["qca", "hnd", "mtk"]),
                                ("ipq32,ipq64", ["ipq32", "ipq64"]),
                                ("fakehnd hnd_v80 qca-bad", []), ("", [])]:
            package.write_text(tags)
            for tag in REPOS:
                with self.subTest(tags=tags, tag=tag):
                    self.invoke(str(package), self.bin / "package-check", tag in supported, (tag,))

    def cdn_fixture(self):
        # Run the plugin's actual status and switch paths, with no external requests.
        script = (CORE.parents[1] / "cdn/cdn/cdn/endpoint.sh").read_text()
        script = re.sub(r"/(?:koolshare|tmp)\b", lambda m: str(self.root) + m[0], script)
        self.tool("endpoint.sh", script.split("\n", 1)[1])
        self.tool("cru", 'echo "$@" >> cron-calls')
        (self.home / "cdn").mkdir()
        (self.home / "webs").mkdir()
        (self.home / "scripts").mkdir()
        (self.home / "webs/Module_Softcenter.asp").write_text("sc-endpoint-v1 koolcenter")
        for name in ["scripts/ks_app_install.sh", "bin/kscore.sh"]:
            (self.home / name).write_text(str(self.endpoint))
        return self.bin / "endpoint.sh", self.home / "cdn/platform", self.home / ".valid"

    def test_native_cdn_uses_manager_and_checks_package_separately(self):
        plugin, package, valid = self.cdn_fixture()
        for tag, repo in REPOS.items():
            self.mark(tag)
            package.write_text(tag)
            for shared in ["hnd_v8", "qca hnd", "mtk", "hnd_v7", ""]:
                with self.subTest(platform=tag, shared=shared):
                    valid.write_text(shared)
                    self.url.write_text("https://asusgo.koolcenter.com/" + repo)
                    self.assertEqual(self.invoke("status", plugin).splitlines()[0], "direct")
                    self.invoke("direct", plugin)
                    self.assertEqual(self.url.read_text(), "https://" + repo + ".ddnsto.com")
                    self.assertEqual(valid.read_text(), shared)
            for wrong in ["mtk" if tag == "hnd" else "hnd_v8", "qca hnd", ""]:
                package.write_text(wrong)
                self.assertEqual(self.invoke("status", plugin).splitlines()[0], "none")
                self.invoke("direct", plugin, ok=False)
        self.assertFalse((self.root / "tmp/.softcenter-cdn/watch.pid").exists())

    def test_native_hnd_aliases_do_not_mask_wrong_platform(self):
        plugin, package, valid = self.cdn_fixture()
        marker = self.bin / "sc-platform"
        self.url.write_text("https://rogsoft.ddnsto.com")
        for tag in ("hnd", "hnd_v7", "hnd_v8"):
            marker.write_text("  " + tag + "\r\n")
            package.write_text(tag)
            valid.write_text("mtk")
            self.assertEqual(self.invoke("platform"), "rogsoft")
            self.assertEqual(self.invoke("status", plugin).splitlines()[0], "cdn")
            self.mark("mtk")
            valid.write_text(tag)
            self.assertEqual(self.invoke("platform"), "mtksoft")
            self.assertEqual(self.invoke("status", plugin).splitlines()[0], "none")

    def test_legacy_cdn_hnd_aliases_and_mismatch(self):
        plugin, package, valid = self.cdn_fixture()
        self.endpoint.unlink()
        (self.home / "webs/Module_Softcenter.asp").write_text('nvram_get("sc_url")')
        (self.root / "nvram_sc_url").write_text("https://rogsoft.ddnsto.com")
        for tag in ["hnd", "hnd_v7", "hnd_v8"]:
            package.write_text(tag)
            for shared in ["", "hnd_v8", "hnd_v7", "hnd"]:
                valid.write_text(shared)
                self.assertEqual(self.invoke("status", plugin).splitlines()[0], "cdn")
            valid.write_text("qca")
            self.assertEqual(self.invoke("status", plugin).splitlines()[0], "none")
