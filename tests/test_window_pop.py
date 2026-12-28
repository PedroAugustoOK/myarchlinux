"""Exercise window-pop dispatch against a disposable hyprctl stub."""
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "experiments/visual/hyprland/window-pop.sh"


class WindowPopTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="myarch-pop-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        stub = self.root / "hyprctl"
        stub.write_text('''#!/usr/bin/python3
import json, os, sys
from pathlib import Path
args = sys.argv[1:]
with Path(os.environ["POP_LOG"]).open("a") as f:
    f.write(json.dumps(args) + "\\n")
if args == ["activewindow", "-j"]:
    print(os.environ["POP_ACTIVE"])
elif args == ["-j", "monitors"]:
    print(os.environ["POP_MONITORS"])
elif args[:1] == ["--batch"]:
    count = len(args[1].split(" ; "))
    mode = os.environ.get("POP_MODE", "ok")
    if mode == "failed":
        print("error\\n" * count, end="")
    elif mode == "partial":
        print("ok\\n" + "error\\n" * (count - 1), end="")
    else:
        print("ok\\n" * count, end="")
elif args[:1] == ["dispatch"]:
    print("ok")
''')
        stub.chmod(0o755)
        self.log = self.root / "log"
        self.env = {"PATH": f"{self.root}:/usr/bin:/bin", "POP_LOG": str(self.log), "LANG": "C.UTF-8"}

    def run_pop(self, active, *args, mode="ok", monitors=None):
        if monitors is None:
            monitors = [{"id": 0, "name": "TEST", "focused": True, "width": 1920, "height": 1200,
                         "scale": 1.25, "transform": 0, "reserved": [0, 44, 0, 0]}]
        env = {**self.env, "POP_ACTIVE": json.dumps(active), "POP_MODE": mode,
               "POP_MONITORS": json.dumps(monitors)}
        result = subprocess.run([str(SCRIPT), *args], check=False, env=env, capture_output=True, text=True, timeout=5)
        calls = [json.loads(line) for line in self.log.read_text().splitlines()]
        return result, calls

    def test_no_active_window_is_noop(self):
        result, calls = self.run_pop({})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(calls, [["activewindow", "-j"]])

    def test_unpinned_default_geometry_and_order(self):
        result, calls = self.run_pop({"address": "0x1234", "pinned": False})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(calls), 3)
        self.assertEqual(calls[1], ["-j", "monitors"])
        operations = calls[2][1].split(" ; ")
        self.assertEqual(len(operations), 6)
        for actual, expected in zip(operations, ("window.float", "window.resize", "window.center", "window.pin", "window.alter_zorder", "window.tag")):
            self.assertIn(expected, actual)
        self.assertIn("x = 1216, y = 720", operations[1])
        self.assertIn('tag = "+pop"', operations[5])

    def test_custom_geometry_and_already_floating_preserve_toggle(self):
        result, calls = self.run_pop({"address": "0x42", "pinned": False, "floating": True}, "800", "600", "40", "50")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('action = "toggle"', calls[2][1])
        self.assertIn("x = 800, y = 600", calls[2][1])
        self.assertIn("window.move", calls[2][1])
        self.assertIn("x = 40, y = 50", calls[2][1])

    def test_pop_clamps_requested_size_to_rotated_output(self):
        monitor = {"id": 3, "name": "PORTRAIT", "focused": True, "width": 1920, "height": 1080,
                   "scale": 2, "transform": 1, "reserved": [50, 44, 38, 40]}
        result, calls = self.run_pop({"address": "0x42", "monitor": 3}, "800", "1000", monitors=[monitor])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("x = 436, y = 860", calls[2][1])

    def test_pinned_uses_unpin_toggle_remove_tag(self):
        result, calls = self.run_pop({"address": "0x12", "pinned": True})
        self.assertEqual(result.returncode, 0, result.stderr)
        operations = calls[1][1].split(" ; ")
        self.assertEqual(len(operations), 3)
        self.assertIn("window.pin", operations[0])
        self.assertIn('action = "toggle"', operations[1])
        self.assertIn('tag = "-pop"', operations[2])

    @unittest.skipUnless(shutil.which("lua"), "Lua interpreter unavailable")
    def test_fit_tagged_windows_and_recenter_on_cross_monitor_moves(self):
        module = SCRIPT.parent / "window-pop.lua"
        code = r'''
local handlers, calls = {}, {}
MyArch = {
  manages_window_geometry = function() return false end,
  fit_floating_window = function(window, center) calls[#calls+1] = {window, center} end,
}
hl = {
  on = function(event, fn) handlers[event] = fn; return event end,
  timer = function(fn, options) assert(options.timeout == 1 and options.type == "oneshot"); calls[#calls+1] = fn end,
  get_window = function(target) return target end,
}
dofile(arg[1])
local handler = handlers["window.move_to_workspace"]
assert(MyArch.pop_recentering == "window.move_to_workspace" and handler)
handler(nil, nil)
handler({ monitor = {id = 1}, tags = {"other"}, address = "0x12" }, { monitor = {id = 2} })
assert(#calls == 0)
handler({ monitor = {id = 1}, tags = {"pop"}, address = "0x12" }, { monitor = {id = 1} })
handler({ monitor = {id = 1}, tags = {"pop"}, address = "0x12" }, { monitor = {id = 2} })
assert(#calls == 2 and type(calls[1]) == "function" and type(calls[2]) == "function")
calls[1]()
calls[2]()
assert(calls[3][1] == "address:0x12" and not calls[3][2])
assert(calls[4][1] == "address:0x12" and calls[4][2])
'''
        result = subprocess.run(["lua", "-", str(module)], check=False, input=code, capture_output=True, text=True, timeout=5)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_failed_batch_falls_back_but_partial_is_not_replayed(self):
        result, calls = self.run_pop({"address": "0x12", "pinned": True}, mode="failed")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(calls), 5)
        self.log.unlink()
        result, calls = self.run_pop({"address": "0x12", "pinned": True}, mode="partial")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(len(calls), 2)


if __name__ == "__main__":
    unittest.main()
