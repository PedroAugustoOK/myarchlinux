"""Exercise window-pop dispatch against a disposable hyprctl stub."""
import json
import os
import shutil
from pathlib import Path
import subprocess
import tempfile
import unittest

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

    def run_pop(self, active, *args, mode="ok"):
        env = {**self.env, "POP_ACTIVE": json.dumps(active), "POP_MODE": mode}
        result = subprocess.run([str(SCRIPT), *args], env=env, capture_output=True, text=True, timeout=5)
        calls = [json.loads(line) for line in self.log.read_text().splitlines()]
        return result, calls

    def test_no_active_window_is_noop(self):
        result, calls = self.run_pop({})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(calls, [["activewindow", "-j"]])

    def test_unpinned_default_geometry_and_order(self):
        result, calls = self.run_pop({"address": "0x1234", "pinned": False})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(calls), 2)
        operations = calls[1][1].split(" ; ")
        self.assertEqual(len(operations), 6)
        for actual, expected in zip(operations, ("window.float", "window.resize", "window.center", "window.pin", "window.alter_zorder", "window.tag")):
            self.assertIn(expected, actual)
        self.assertIn("x = 1300, y = 900", operations[1])
        self.assertIn('tag = "+pop"', operations[5])

    def test_custom_geometry_and_already_floating_preserve_toggle(self):
        result, calls = self.run_pop({"address": "0x42", "pinned": False, "floating": True}, "800", "600", "40", "50")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('action = "toggle"', calls[1][1])
        self.assertIn("x = 800, y = 600", calls[1][1])
        self.assertIn("window.move", calls[1][1])
        self.assertIn("x = 40, y = 50", calls[1][1])

    def test_pinned_uses_unpin_toggle_remove_tag(self):
        result, calls = self.run_pop({"address": "0x12", "pinned": True})
        self.assertEqual(result.returncode, 0, result.stderr)
        operations = calls[1][1].split(" ; ")
        self.assertEqual(len(operations), 3)
        self.assertIn("window.pin", operations[0])
        self.assertIn('action = "toggle"', operations[1])
        self.assertIn('tag = "-pop"', operations[2])

    @unittest.skipUnless(shutil.which("lua"), "Lua interpreter unavailable")
    def test_recenter_only_tagged_cross_monitor_moves(self):
        module = SCRIPT.parent / "window-pop.lua"
        code = r'''
MyArch = {}
local handler, calls = nil, {}
hl = {
  on = function(event, fn) assert(event == "window.move_to_workspace"); handler = fn; return "handle" end,
  timer = function(fn, options) assert(options.timeout == 1 and options.type == "oneshot"); calls[#calls+1] = fn end,
  dispatch = function(value) calls[#calls+1] = value end,
  dsp = { window = { center = function(value) return value.window end } }
}
dofile(arg[1])
assert(MyArch.pop_recentering == "handle" and handler)
handler(nil, nil)
handler({ monitor = {id = 1}, tags = {"other"}, address = "0x12" }, { monitor = {id = 2} })
handler({ monitor = {id = 1}, tags = {"pop"}, address = "0x12" }, { monitor = {id = 1} })
assert(#calls == 0)
handler({ monitor = {id = 1}, tags = {"pop"}, address = "0x12" }, { monitor = {id = 2} })
assert(#calls == 1 and type(calls[1]) == "function")
calls[1]()
assert(#calls == 2 and calls[2] == "address:0x12")
'''
        result = subprocess.run(["lua", "-", str(module)], input=code, capture_output=True, text=True, timeout=5)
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
