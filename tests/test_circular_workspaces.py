"""Test the real MyArch binding callbacks with isolated Lua stubs."""
from pathlib import Path
import shutil
import subprocess
import unittest

BINDINGS = Path(__file__).resolve().parents[1] / "experiments/visual/hyprland/defaults/bindings.lua"


class CircularWorkspaceTest(unittest.TestCase):
    @unittest.skipUnless(shutil.which("lua"), "Lua interpreter unavailable")
    def test_bindings_wrap_and_ignore_missing_monitor(self):
        code = r'''
MyArch = {}
local monitor, target, callbacks = nil, nil, {}
local dispatchers = setmetatable({}, { __index = function() return function() return {} end end })
hl = {
    dsp = { window = dispatchers, workspace = dispatchers,
            exec_cmd = function() return {} end, layout = function() return {} end,
            exit = function() return {} end, focus = function(value) return value end },
    bind = function(keys, action) callbacks[keys] = action end,
    get_active_monitor = function() return monitor end,
    dispatch = function(value) target = value.workspace end
}
dofile(arg[1])
local previous = callbacks["SUPER + Page_Up"]
local next = callbacks["SUPER + Page_Down"]
local keypad_previous = callbacks["SUPER + code:81"]
local keypad_next = callbacks["SUPER + code:89"]
assert(type(keypad_previous) == "function" and type(keypad_next) == "function")
assert(type(previous) == "function" and type(next) == "function")
previous(); assert(target == nil)
monitor = {}; next(); assert(target == nil)
monitor.active_workspace = { id = 1 }; previous(); assert(target == "10")
monitor.active_workspace.id = 10; next(); assert(target == "1")
monitor.active_workspace.id = 5; previous(); assert(target == "4")
monitor.active_workspace.id = 5; next(); assert(target == "6")
monitor.active_workspace.id = 11; next(); assert(target == "2")
monitor.active_workspace.id = 1; keypad_previous(); assert(target == "10")
monitor.active_workspace.id = 10; keypad_next(); assert(target == "1")
'''
        result = subprocess.run(["lua", "-", str(BINDINGS)], input=code,
                                capture_output=True, text=True, timeout=5)
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
