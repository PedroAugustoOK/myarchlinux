"""Power policy checks with no live D-Bus connection or session changes."""
import importlib.util
import json
from pathlib import Path
import runpy
import tempfile
import unittest
from unittest.mock import Mock, patch

module = Path(__file__).resolve().parents[1] / "experiments/visual/straight-bar/power.py"
spec = importlib.util.spec_from_file_location("power", module)
power = importlib.util.module_from_spec(spec)
try:
    spec.loader.exec_module(power)
except ImportError as error:
    raise unittest.SkipTest(str(error))


class NotebookPower(unittest.TestCase):
    def test_alert_hysteresis_and_charge_restoration(self):
        state = {}
        data = dict(source="battery", state=2, percent=10)
        self.assertTrue(power.automatic(state, data)[0])
        for level in (9, 11, 10):
            data["percent"] = level
            self.assertFalse(power.automatic(state, data)[0])
        data["upowerSlot"] = "BAT1"
        state["once"] = "upower:BAT1"
        data.update(source="ac", state=1, percent=81)
        self.assertFalse(power.automatic(state, data)[1])
        data["state"] = 4
        self.assertTrue(power.automatic(state, data)[1])
        data.update(source="battery", state=2, percent=9)
        self.assertEqual(power.automatic(state, data), (True, True))

    def test_once_never_restores_on_a_different_controller(self):
        data = dict(source="battery", state=2, percent=65, upowerSlot="BAT0")
        for other in (True, "samsung:BAT0", "upower:BAT1"):
            self.assertFalse(power.automatic({"once": other}, data)[1])
        self.assertTrue(power.automatic({"once": "upower:BAT0"}, data)[1])
        self.assertFalse(power.charging_once({"once": "upower:BAT0"}, {}))

    def test_idle_preferences_keep_other_settings_and_enforce_order(self):
        self.assertEqual(power.idle_settings({}), dict(saver=150, lock=300, off=600, lockedHibernate=1800, motion=True, battery=True))
        self.assertEqual(power.idle_settings({"lock": 90})["saver"], 0)
        self.assertEqual(power.idle_settings({"lock": 900})["off"], 0)
        self.assertEqual(power.idle_settings({"lock": False, "motion": 1, "off": -1}), power.IDLE_DEFAULTS)
        with tempfile.TemporaryDirectory() as tmp, patch.object(power, "CONFIG", Path(tmp)/"idle.json"):
            power.CONFIG.write_text('{"hibernate": true, "custom": 7}')
            for action in ("idle:motion:0", "idle:battery:0", "idle:saver:180", "idle:off:900", "idle:lock:450",
                           "idle:lockedHibernate:300"):
                power.change_idle(action)
            snapshot = power.CONFIG.read_bytes()
            self.assertEqual(json.loads(snapshot), dict(hibernate=True, custom=7, motion=False, battery=False,
                                                       saver=180, lock=450, off=900, lockedHibernate=300))
            for action in ("idle:saver:450", "idle:lock:150", "idle:lock:900", "idle:off:99999",
                           "idle:motion:2", "idle:lockedHibernate:99999", "idle:hibernate:0", "idle:lock:-1"):
                with self.assertRaises(ValueError):
                    power.change_idle(action)
                self.assertEqual(power.CONFIG.read_bytes(), snapshot)
            for key in ("off", "lock", "saver", "lockedHibernate"):
                power.change_idle(f"idle:{key}:0")
                self.assertEqual(power.read(power.CONFIG)[key], 0)
            power.CONFIG.write_text("{")
            with self.assertRaises(ValueError):
                power.change_idle("idle:saver:60")
            self.assertEqual(power.CONFIG.read_text(), "{")

    def test_themed_lock_falls_back_on_invalid_colors(self):
        for mode in ("light", "dark"):
            theme = {"mode": mode, "colors": {"accent": "#123456", "frame": "#102030", "error": "bad"}}
            with patch.object(power, "read", return_value=theme):
                args = power.lock_command()
                self.assertIn("-f", args)
                self.assertEqual(args[args.index("--ring-wrong-color")+1], "ee8787")
                self.assertEqual(args[args.index("--ring-color")+1], "123456" if mode == "dark" else "71859a")

    def test_display_wake_and_lock_gate(self):
        with patch.object(power, "read", return_value={}) as config, \
                patch.object(power, "session_locked", return_value=False) as locked, \
                patch.object(power.subprocess, "check_output", return_value=b"ok\n") as dispatch:
            self.assertEqual(power.session_action("display-off"), 1)
            dispatch.assert_not_called()
            self.assertEqual(power.session_action("display-on"), 0)
            self.assertIn('"enable"', dispatch.call_args.args[0][-1])
            locked.return_value = True
            self.assertEqual(power.session_action("display-off"), 0)
            self.assertIn('"disable"', dispatch.call_args.args[0][-1])
            config.return_value = {"lock": 0}
            locked.return_value = False
            self.assertEqual(power.session_action("display-off"), 0)

    @patch.object(power, "session_locked", return_value=False)
    def test_failed_lock_prevents_sleep(self, locked):
        with patch.object(power, "notify"), patch.object(power.subprocess, "run") as lock, \
                patch.object(power.subprocess, "call") as sleep:
            lock.return_value.returncode = 1
            self.assertNotEqual(power.session_action("suspend"), 0)
            sleep.assert_not_called()
            lock.return_value.returncode = 0
            power.session_action("suspend")
            sleep.assert_called_once_with(["systemctl", "suspend"])

    def test_hibernate_requires_explicit_opt_in(self):
        with patch.object(power, "read", return_value={}), patch.object(power, "notify"), \
                patch.object(power.subprocess, "run") as lock, patch.object(power.subprocess, "call") as sleep:
            self.assertNotEqual(power.session_action("hibernate"), 0)
            lock.assert_not_called()
            sleep.assert_not_called()

    def test_resume_requires_boot_target_and_active_swap(self):
        files = {"/sys/power/state": "mem disk", "/sys/power/resume": "8:1",
                 "/sys/power/resume_offset": "42", "/proc/cmdline": "resume=/dev/sda1 resume_offset=42",
                 "/proc/swaps": "header\n/dev/zram0 partition 100 0 100\n/swap/file file 500 0 10"}
        with patch.object(Path, "read_text", lambda path: files[str(path)]):
            self.assertTrue(power.resume_ready())
            for key, bad in (("/sys/power/state", "mem"), ("/sys/power/resume", "0:0"),
                             ("/sys/power/resume_offset", "40"), ("/sys/power/resume_offset", "bad"),
                             ("/proc/cmdline", files["/proc/cmdline"] + " noresume"),
                             ("/proc/swaps", "header\n/dev/zram0 partition 100 0 100"),
                             ("/proc/swaps", "header\n/swap/file file 500 500 10")):
                with patch.dict(files, {key: bad}):
                    self.assertFalse(power.resume_ready(), key)
            files.update({"/sys/power/resume_offset": "0", "/proc/cmdline": "resume=/dev/sda1",
                          "/proc/swaps": "header\n/dev/sda1 partition 100 0 10"})
            with patch.object(power.os, "stat") as stat:
                stat.return_value.st_rdev = power.os.makedev(8, 1)
                self.assertTrue(power.resume_ready())
                stat.return_value.st_rdev = power.os.makedev(8, 2)
                self.assertFalse(power.resume_ready())

    def test_hibernate_capability_needs_noninteractive_permission(self):
        login = Mock()
        with patch.object(power, "read", return_value={"hibernate": True}), \
                patch.object(power, "resume_ready", return_value=True), \
                patch.object(power.shutil, "which", return_value="swaylock"), \
                patch.object(Path, "is_file", return_value=True) as kernel:
            for response in ("no", "na", "challenge"):
                login.CanHibernate.return_value = response
                self.assertTrue(power.hibernate_reason(login))
            login.CanHibernate.return_value = "yes"
            self.assertEqual(power.hibernate_reason(login), "")
            kernel.return_value = False
            self.assertTrue(power.hibernate_reason(login))

    def test_hibernate_requires_confirmed_lock_and_never_relocks_on_timeout(self):
        config, state = {}, {}
        with patch.object(power, "read", side_effect=lambda path: state if path == power.STATE else config), \
                patch.object(power, "hibernate_reason", return_value=""), patch.object(power, "notify"), \
                patch.object(power, "session_locked", return_value=False) as locked, \
                patch.object(power.subprocess, "run") as lock, patch.object(power.subprocess, "call", return_value=0) as sleep:
            self.assertEqual(power.session_action("hibernate-idle"), 1)
            lock.assert_not_called()
            locked.return_value = True
            config["lockedHibernate"] = 0
            self.assertEqual(power.session_action("hibernate-idle"), 1)
            config["lockedHibernate"] = 1800
            state["awake"] = True
            self.assertEqual(power.session_action("hibernate-idle"), 1)
            state.clear()
            sleep.assert_not_called()
            self.assertEqual(power.session_action("hibernate-idle"), 0)
            lock.assert_not_called()
            sleep.assert_called_once_with(["systemctl", "--no-ask-password", "--check-inhibitors=yes", "hibernate"])
            sleep.reset_mock()
            locked.return_value = False
            lock.return_value.returncode = 1
            self.assertEqual(power.session_action("hibernate"), 1)
            lock.return_value.returncode = 0
            self.assertEqual(power.session_action("hibernate"), 1)
            sleep.assert_not_called()
            locked.side_effect = [False, True]
            self.assertEqual(power.session_action("hibernate"), 0)
            sleep.assert_called_once()

    def test_limit_reading_distinguishes_zero_rate_from_charging(self):
        bus = Mock()
        bus.get_object.return_value.EnumerateDevices.return_value = ["battery"]
        item = dict(Type=2, PowerSupply=True, IsPresent=True, Percentage=80, State=1,
                    EnergyRate=0, Capacity=96, TimeToFull=0, ChargeThresholdSupported=True,
                    ChargeThresholdEnabled=True, ChargeEndThreshold=80)
        with patch.object(power, "properties", side_effect=lambda obj, iface:
                          item if iface.endswith(".Device") else {"OnBattery": False}):
            self.assertTrue(power.battery(bus)[0]["atLimit"])
            item["EnergyRate"] = 1
            self.assertFalse(power.battery(bus)[0]["atLimit"])
            item["ChargeEndThreshold"] = 255
            self.assertNotIn("end", power.battery(bus)[0])
            item["ChargeThresholdSupported"] = False
            self.assertNotIn("limit", power.battery(bus)[0])

    def test_profiles_follow_source_and_one_time_charge_restores(self):
        from types import SimpleNamespace

        status = dict(source="ac", lid=False, percent=85, state=1, limit=True, end=80, upowerSlot="BAT1")
        device = Mock()
        device.EnableChargeThreshold.side_effect = lambda flag, **kw: status.update(limit=flag)
        props = dict(Profiles=[dict(Profile=item) for item in power.KNOWN], ActiveProfile="balanced")
        service = power.Service.__new__(power.Service)
        service.bus = Mock()
        profiles = service.bus.get_object.return_value
        profiles.Set.side_effect = lambda iface, key, value, **kw: props.update({key: str(value)})
        service.login = SimpleNamespace(CanSuspend=lambda **kw: "no", CanHibernate=lambda **kw: "no")
        service.previous = service.inhibitors = None
        service.last_lid = False
        service.unplugged_at = None
        service.state = {"battery": "power-saver"}
        service.error = ""
        with tempfile.TemporaryDirectory() as folder, patch.object(power, "STATE", Path(folder)/"power.json"), \
                patch.object(power, "CONFIG", Path(folder)/"idle.json"), patch("builtins.print"), \
                patch.object(power, "battery", return_value=(status, device)), \
                patch.object(power, "properties", return_value=props):
            service.state["ac"] = "performance"
            props["Profiles"].pop()
            service.refresh()
            self.assertEqual(service.error, "")
            profiles.Set.assert_not_called()
            service.refresh("performance")
            self.assertTrue(service.error)
            profiles.Set.assert_not_called()
            props["Profiles"].append(dict(Profile="performance"))
            service.refresh("performance")
            self.assertEqual(service.state["ac"], "performance")
            service.refresh("once")
            self.assertFalse(status["limit"])
            self.assertTrue(service.state["once"])
            with patch.object(power.GLib, "timeout_add"), patch.object(power.time, "monotonic") as clock:
                clock.return_value = 0
                status.update(source="battery", state=2)
                service.refresh()
                self.assertFalse(status["limit"])
                status.update(source="ac", state=1)
                service.refresh()
                service.recheck_source()
                self.assertTrue(service.state["once"])
                status.update(source="battery", state=2)
                service.refresh()
                clock.return_value = 2.1
                self.assertFalse(service.recheck_source())
            self.assertTrue(status["limit"])
            self.assertFalse(service.state["once"])
            self.assertEqual(props["ActiveProfile"], "power-saver")
            status.update(source="ac", state=2)
            service.refresh()
            self.assertEqual(props["ActiveProfile"], "performance")
            self.assertEqual(service.error, "")
            service.refresh("limit")
            self.assertFalse(status["limit"])
            device.EnableChargeThreshold.side_effect = power.dbus.DBusException("denied")
            service.refresh("limit")
            self.assertTrue(service.error)
            self.assertFalse(status["limit"])
            service.refresh()
            self.assertEqual(service.error, "")

    def test_adjustable_requires_supported_extension_and_helper(self):
        apply = runpy.run_path(str(module.parents[3] / "tools/myarch-charge"))["apply"]
        with tempfile.TemporaryDirectory() as folder, patch.object(power, "SUPPLIES", Path(folder)), \
                patch.object(power, "CHARGE_HELPER", Path("/usr/bin/true")), \
                patch.object(power, "CHARGE_POLICY", Path(__file__)), patch.object(power.os, "access", return_value=True):
            apply.__globals__["SUPPLIES"] = Path(folder)
            supply = Path(folder) / "BAT0"
            (supply / "extensions").mkdir(parents=True)
            (supply / "type").write_text("Battery")
            (supply / "present").write_text("1")
            end = supply / "charge_control_end_threshold"
            end.write_text("100")
            self.assertIsNone(power.adjustable_threshold("BAT0"))
            with self.assertRaises(ValueError):
                apply(["BAT0", "75"])
            # Paired attributes alone do not prove a compatible write policy.
            (supply / "charge_control_start_threshold").write_text("75")
            self.assertIsNone(power.adjustable_threshold("BAT0"))
            with self.assertRaises(ValueError):
                apply(["BAT0", "70"])
            self.assertEqual(end.read_text(), "100")
            (supply / "extensions/samsung-galaxybook").symlink_to(supply)
            for args in (["BAT0", "29"], ["BAT0", "101"], ["../BAT0", "80"], ["BAT0", "-1"], ["BAT0"]):
                with self.assertRaises(ValueError):
                    apply(args)
            self.assertEqual(end.read_text(), "100")
            apply(["BAT0", "73"])
            self.assertEqual(power.adjustable_threshold("BAT0"), 73)
            with patch.object(power, "CHARGE_POLICY", Path(folder) / "missing"):
                self.assertIsNone(power.adjustable_threshold("BAT0"))

    def test_adjustable_restart_once_and_readback(self):
        service = power.Service.__new__(power.Service)
        service.state = {}
        service.bus = Mock()
        service.charge_device = None
        data = dict(chargeDevice="BAT0", source="ac", percent=64, end=100, limit=False)
        hardware = dict(data)

        def write(native, target):
            hardware.update(end=target, limit=target < 100)

        with patch.object(power, "battery", return_value=(hardware, None)), \
                patch.object(power, "set_threshold", side_effect=write) as setter:
            service.percentage(data, "", False)
            setter.assert_not_called()
            service.percentage(data, "charge:77", False)
            self.assertEqual(service.state["charge"]["BAT0"], 77)
            data.update(end=100, limit=False)
            service.charge_device = None
            service.percentage(data, "", False)
            self.assertEqual(data["end"], 77)
            service.percentage(data, "once", False)
            self.assertEqual(data["end"], 100)
            self.assertTrue(service.state["once"])
            service.charge_device = None
            service.percentage(data, "", False)
            self.assertEqual(data["end"], 100)
            service.percentage(data, "", True)
            self.assertEqual(data["end"], 77)
            self.assertFalse(service.state["once"])
            setter.side_effect = None
            with self.assertRaises(ValueError):
                service.percentage(data, "charge:91", False)
            self.assertEqual(service.state["charge"]["BAT0"], 77)
            self.assertEqual(data["end"], 77)

    def test_desktop_and_multiple_batteries_never_offer_slider(self):
        bus = Mock()
        root = bus.get_object.return_value
        item = dict(Type=2, PowerSupply=True, IsPresent=True, Percentage=72, State=2,
                    EnergyRate=5, Capacity=95, TimeToEmpty=100, NativePath="BAT0",
                    ChargeThresholdSupported=True, ChargeThresholdEnabled=True, ChargeEndThreshold=80)
        with patch.object(power, "properties", side_effect=lambda obj, iface:
                          item if iface.endswith(".Device") else {"OnBattery": False}), \
                patch.object(power, "adjustable_threshold", return_value=77) as detect:
            for paths in ([], ["one", "two"]):
                root.EnumerateDevices.return_value = paths
                data, device = power.battery(bus)
                self.assertIsNone(device)
                self.assertNotIn("limit", data)
                self.assertNotIn("chargeDevice", data)
            detect.assert_not_called()
            root.EnumerateDevices.return_value = ["one"]
            self.assertEqual(power.battery(bus)[0]["end"], 77)
            detect.return_value = None
            self.assertEqual(power.battery(bus)[0]["end"], 80)
