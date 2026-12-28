"""Check confirmed display and Bluetooth choices with disposable session state."""

from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock


ROOT = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar"
sys.path.insert(0, str(ROOT))
import desktop_preferences as preferences


class DesktopPreferencesTest(unittest.TestCase):
    def setUp(self):
        state = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.enterContext(mock.patch.dict(os.environ, {"XDG_STATE_HOME": str(state)}))

    def test_monitor_scales_merge_and_validate_per_connector(self):
        path = preferences.state_path("monitor-scales")
        with ThreadPoolExecutor() as writers:
            tuple(writers.map(preferences.save_monitor_scale, ("eDP-1", "DP-1"), ("1.25", "1.5")))
        self.assertEqual(path.read_text(), "DP-1\t1.5\neDP-1\t1.25\n")
        old = path.stat().st_ino
        preferences.save_monitor_scale("eDP-1", "1.25")
        self.assertEqual(path.stat().st_ino, old)
        for output, scale in (("eDP-1", "auto"), ("DP-2\nDP-1", "1")):
            with self.assertRaises(ValueError):
                preferences.save_monitor_scale(output, scale)
        preferences.save_monitor_scale("eDP-1", "2")
        self.assertEqual(path.read_text(), "DP-1\t1.5\neDP-1\t2\n")
        loader = ROOT.parent / "hyprland/defaults/monitors.lua"
        script = 'hl = {monitor = function(rule) print(rule.output, rule.scale) end}; dofile(arg[1])'
        command = ["lua", "-e", script, "-", str(loader)]
        output = subprocess.check_output(command, input="", text=True)
        self.assertEqual(output.splitlines(), ["\tauto", "DP-1\t1.5", "eDP-1\t2"])
        path.rename(path.with_suffix(".bak"))
        path.symlink_to(path.with_suffix(".bak"))
        with self.assertRaises(OSError):
            preferences.save_monitor_scale("eDP-1", "1")
        self.assertEqual(path.read_text(), "DP-1\t1.5\neDP-1\t2\n")

    def test_bluetooth_restores_confirmed_power_to_the_same_adapter(self):
        try:
            import wireless_request as wireless
        except ImportError:
            self.skipTest("PyGObject/Gio unavailable")

        address = "02:00:00:00:00:01"
        adapter = "/org/bluez/hci0"
        path = preferences.state_path("bluetooth-power.json")
        power = True
        respond = True

        def get(_bus, _service, _adapter, _interface, key):
            return address if key == "Address" else power

        def set_power(_bus, _service, _adapter, _interface, _key, variant):
            nonlocal power
            if respond:
                power = variant.unpack()

        def run(action, target=adapter, **args):
            wireless.bluez(None, {"adapter": target, "action": action, **args})

        with mock.patch.object(wireless, "property_value", side_effect=get), \
                mock.patch.object(wireless, "set_property", side_effect=set_power) as setter:
            run("restore-power")
            self.assertFalse(path.exists())
            setter.assert_not_called()
            run("power", enabled=False)
            self.assertFalse(power)
            self.assertEqual(json.loads(path.read_text()), {address: False})

            power = True  # BlueZ returned with the same adapter on another object path.
            run("restore-power", "/org/bluez/hci3")
            self.assertFalse(power)
            run("power", enabled=True)
            self.assertTrue(power)
            power = False
            run("restore-power")
            self.assertTrue(power)

            previous = path.read_bytes()
            respond = False
            with self.assertRaisesRegex(ValueError, "power-unconfirmed"):
                run("power", enabled=False)
            self.assertEqual(path.read_bytes(), previous)

            address = "02:00:00:00:00:02"
            power = False
            before = setter.call_count
            run("restore-power")
            self.assertEqual(setter.call_count, before)
            self.assertFalse(power)
