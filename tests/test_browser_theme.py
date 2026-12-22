"""Check the browser policy boundary and the desktop theme opt-in."""

import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from unittest import mock

REPO = Path(__file__).resolve().parents[1]
WRITER = REPO / "tools/set-browser-theme-policy.py"
ADAPTER = REPO / "experiments/visual/straight-bar/apply_theme.py"


def load_module(source):
    spec = importlib.util.spec_from_file_location(source.stem, source)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class BrowserThemeTest(unittest.TestCase):
    def test_writer_confines_changes_to_owned_policy_file(self):
        bwrap = shutil.which("bwrap")
        if not bwrap:
            self.skipTest("bubblewrap unavailable")
        sandbox = [
            bwrap, "--unshare-user", "--uid", "0", "--gid", "0",
            "--ro-bind", "/usr", "/usr", "--symlink", "usr/lib", "/lib64",
            "--ro-bind", str(WRITER), "/writer.py",
            "--dir", "/etc/chromium/policies/managed",
        ]
        probe = subprocess.run([*sandbox, "/usr/bin/true"], capture_output=True, timeout=5)
        if probe.returncode:
            self.skipTest("private user namespace unavailable")
        script = r"""
import os
from pathlib import Path
import subprocess

policy = Path('/etc/chromium/policies/managed/myarch-theme.json')
assert os.geteuid() == 0 and not policy.exists()

def run(*args):
    result = subprocess.run(['/usr/bin/python3', '-I', '/writer.py', *args], capture_output=True)
    return result

assert run('bad').returncode != 0 and not policy.exists()
assert run('537b3f', '/arbitrary-path').returncode != 0 and not policy.exists()
first = run('537b3f')
assert first.returncode == 0, first.stderr
assert policy.read_bytes() == b'{"BrowserThemeColor":"#537b3f"}\n'
assert policy.stat().st_mode & 0o777 == 0o644
stamp = policy.stat().st_ino
assert run('537b3f').returncode == 0 and stamp == policy.stat().st_ino
assert run('b62a3e').returncode == 0
assert policy.read_bytes() == b'{"BrowserThemeColor":"#b62a3e"}\n'
assert run('off').returncode == 0 and not policy.exists()
other = policy.with_name('unrelated.json')
other.write_text('{}')
policy.symlink_to(other)
assert run('537b3f').returncode != 0 and policy.is_symlink()
assert other.read_text() == '{}'
policy.unlink()
policy.write_text('{"OtherPolicy":true}')
assert run('off').returncode != 0 and policy.read_text() == '{"OtherPolicy":true}'
for name, directory in [('chrome', '/etc/opt/chrome'), ('brave', '/etc/brave')]:
    target = Path(directory)
    other_policy = target / 'policies/managed/myarch-theme.json'
    assert run('off', name).returncode == 0 and not target.exists()
    assert run('537b3f', name).returncode == 0
    assert other_policy.read_bytes() == b'{"BrowserThemeColor":"#537b3f"}\n'
    assert run('off', name).returncode == 0 and not other_policy.exists()
    assert policy.read_text() == '{"OtherPolicy":true}'
Path('/etc/brave/policies/managed').chmod(0o777)
assert run('537b3f', 'brave').returncode != 0
"""
        run = subprocess.run([*sandbox, "/usr/bin/python3", "-I", "-c", script],
                             capture_output=True, text=True, timeout=10)
        self.assertEqual(run.returncode, 0, run.stderr)

    def test_closed_browser_saves_color_without_starting_it(self):
        adapter = load_module(ADAPTER.with_name("browser_theme.py"))
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            browser = root / "helium-browser"
            writer = root / "policy-writer"
            browser.touch()
            writer.touch()
            with mock.patch.object(adapter, "HELIUM", browser), \
                    mock.patch.object(adapter, "WRITER", writer), \
                    mock.patch.object(adapter, "running", return_value=False), \
                    mock.patch.object(adapter.subprocess, "run") as run:
                self.assertEqual(adapter.apply_helium("#537B3F"), "saved")
                self.assertEqual(run.call_count, 1)
                self.assertEqual(run.call_args.args[0], ["/usr/bin/sudo", "-n", str(writer), "537b3f"])

    def test_browsers_share_one_chromium_policy_and_fail_independently(self):
        adapter = load_module(ADAPTER.with_name("browser_theme.py"))
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            helium, chromium, chrome, writer, brave = (root / name for name in
                                                        ("helium", "chromium", "chrome", "writer", "brave"))
            for path in (helium, chromium, chrome, writer):
                path.touch()

            def invoke(command, timeout):
                if command[-1] == "chrome":
                    raise subprocess.CalledProcessError(1, command)

            with mock.patch.multiple(adapter, HELIUM=helium, CHROMIUM=chromium, CHROME=(chrome,),
                                     BRAVE=(brave,), WRITER=writer), \
                    mock.patch.object(adapter, "running", side_effect=(True, False)), \
                    mock.patch.object(adapter, "run", side_effect=invoke) as run:
                self.assertEqual(adapter.apply_chromium_browsers("#537B3F"),
                                 {"Helium": "applied", "Chromium": "saved", "Chrome": "failed"})
                self.assertEqual([call.args[0] for call in run.call_args_list], [
                    ["/usr/bin/sudo", "-n", str(writer), "537b3f"],
                    [str(helium), "--refresh-platform-policy", "--no-startup-window"],
                    ["/usr/bin/sudo", "-n", str(writer), "537b3f", "chrome"],
                ])

    def test_browser_update_runs_only_after_an_accepted_theme(self):
        module = load_module(ADAPTER)
        theme = {"frame": "#112233", "foreground": "#eeeeee",
                 "accent": "#537b3f", "border": "#123456"}
        with tempfile.TemporaryDirectory() as directory:
            home = Path(directory)
            opts = home / ".config/myarchlinux/theme-integrations.json"
            opts.parent.mkdir(parents=True)
            env = {"HOME": directory, "MYARCH_THEME_TEST_NO_RETINT": "1"}
            hypr = subprocess.CompletedProcess([], 0, "ok\n", "")
            with mock.patch.dict(os.environ, env, clear=True), \
                    mock.patch.object(module.subprocess, "run", return_value=hypr) as dispatch, \
                    mock.patch.object(module, "apply_helium", return_value="failed") as retint:
                self.assertTrue(module.apply(theme)["ok"])
                retint.assert_not_called()

                opts.write_text(json.dumps({"helium": True}))
                dispatch.return_value = subprocess.CompletedProcess([], 1, "", "rejected")
                self.assertFalse(module.apply(theme)["ok"])
                retint.assert_not_called()

                dispatch.return_value = hypr
                for mode, frame, foreground in (("light", "#f6f9f0", "#2f3a2b"),
                                                ("dark", "#171c18", "#dce6d8")):
                    with self.subTest(mode=mode):
                        retint.reset_mock()
                        result = module.apply({**theme, "mode": mode, "frame": frame, "foreground": foreground})
                        self.assertTrue(result["ok"])
                        self.assertEqual(result["adapters"]["Helium"], "failed")
                        retint.assert_called_once_with(frame)
                        palette = json.loads((opts.parent / "theme-colors.json").read_text())
                        self.assertEqual(palette["colors"]["frame"], frame)
                        self.assertEqual(palette["colors"]["accent"], "#537b3f")

    def test_broad_opt_in_publishes_gecko_styles_without_overwriting_custom_css(self):
        module = load_module(ADAPTER)
        theme = {"frame": "#e1e2e3", "foreground": "#21222b", "accent": "#537b3f", "border": "#123456",
                 "mode": "light"}
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / "myarchlinux"
            config.mkdir()
            opts = config / "theme-integrations.json"
            opts.write_text('{"browsers": true, "helium": true}')
            css = config / "firefox-chrome.css"
            env = {"HOME": directory, "XDG_CONFIG_HOME": directory, "MYARCH_THEME_TEST_NO_RETINT": "1"}
            hypr = subprocess.CompletedProcess([], 0, "ok\n", "")
            with mock.patch.dict(os.environ, env, clear=True), \
                    mock.patch.object(module.subprocess, "run", return_value=hypr), \
                    mock.patch.object(module, "apply_helium") as legacy, \
                    mock.patch.object(module, "apply_chromium_browsers", return_value={"Chromium": "failed"}) as retint:
                result = module.apply(theme)
                self.assertTrue(result["ok"])
                self.assertEqual(result["adapters"]["Chromium"], "failed")
                self.assertEqual(result["adapters"]["Firefox stylesheet"], "saved")
                retint.assert_called_with("#e1e2e3")
                legacy.assert_not_called()
                self.assertIn("--myarch-browser-frame: #e1e2e3", css.read_text())
                self.assertIn("color-scheme: light", css.read_text())

                result = module.apply({**theme, "frame": "#191919", "mode": "dark"})
                self.assertEqual(result["adapters"]["Firefox stylesheet"], "saved")
                self.assertIn("--myarch-browser-frame: #191919", css.read_text())
                css.write_text("/* user styles */\n")
                result = module.apply(theme)
                self.assertTrue(result["ok"])
                self.assertEqual(result["adapters"]["Firefox stylesheet"], "failed")
                self.assertEqual(css.read_text(), "/* user styles */\n")


if __name__ == "__main__":
    unittest.main()
