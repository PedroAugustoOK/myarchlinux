"""The notification service must not take over another owner's bus name."""
import importlib.util
import json
import shutil
import subprocess
import sys
from pathlib import Path
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / 'experiments/visual/straight-bar/notification_gate.py'
spec = importlib.util.spec_from_file_location('notification_gate', SCRIPT)
gate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gate)


class NotificationGateTest(unittest.TestCase):
    def test_free_name_is_allowed(self):
        with patch.object(gate, 'call', return_value=['b', 'false']):
            self.assertTrue(gate.can_enable())

    def test_existing_owner_is_allowed_only_for_this_shell(self):
        responses = [['b', 'true'], ['s', ':1.42'], ['u', '123']]
        with patch.object(gate, 'call', side_effect=responses), patch.object(gate.os, 'getppid', return_value=123):
            self.assertTrue(gate.can_enable())
        with patch.object(gate, 'call', side_effect=responses), patch.object(gate.os, 'getppid', return_value=456):
            self.assertFalse(gate.can_enable())

    def test_unexpected_reply_is_rejected(self):
        with patch.object(gate, 'call', return_value=['unexpected']):
            self.assertFalse(gate.can_enable())

    def test_private_bus_foreign_owner_is_not_displaced(self):
        if not shutil.which('dbus-run-session'):
            self.skipTest('Private D-Bus unavailable')
        result = subprocess.run(['dbus-run-session', '--', sys.executable, str(__file__), '--probe'],
                                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == '__main__' and sys.argv[1:] == ['--owner']:
    from gi.repository import Gio, GLib
    connection = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    reply = connection.call_sync('org.freedesktop.DBus', '/org/freedesktop/DBus',
                                 'org.freedesktop.DBus', 'RequestName',
                                 GLib.Variant('(su)', ('org.freedesktop.Notifications', 0)),
                                 GLib.VariantType.new('(u)'), Gio.DBusCallFlags.NONE, -1, None)
    assert reply.unpack()[0] == 1
    print('ready', flush=True)
    sys.stdin.readline()
elif __name__ == '__main__' and sys.argv[1:] == ['--probe']:
    free = subprocess.check_output([sys.executable, str(SCRIPT)], text=True).strip()
    assert free == 'yes'
    owner = subprocess.Popen([sys.executable, __file__, '--owner'], stdin=subprocess.PIPE,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    try:
        assert owner.stdout.readline().strip() == 'ready'
        denied = subprocess.check_output([sys.executable, str(SCRIPT)], text=True).strip()
        assert denied == 'no'
    finally:
        owner.stdin.close()
        owner.wait(timeout=5)
else:
    if __name__ == '__main__': unittest.main()
