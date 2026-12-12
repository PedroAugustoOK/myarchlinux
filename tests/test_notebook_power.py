"""Power policy checks with no live D-Bus connection or session changes."""
import importlib.util
from pathlib import Path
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
        state["once"] = True
        data.update(source="ac", state=1, percent=81)
        self.assertFalse(power.automatic(state, data)[1])
        data["state"] = 4
        self.assertTrue(power.automatic(state, data)[1])
        data.update(source="battery", state=2, percent=9)
        self.assertEqual(power.automatic(state, data), (True, True))

    def test_failed_lock_prevents_sleep(self):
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
        import tempfile
        from types import SimpleNamespace

        status = dict(source="ac", lid=False, percent=85, state=1, limit=True, end=80)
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
