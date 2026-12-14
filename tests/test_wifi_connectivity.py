"""Exercise the Wi-Fi observer over a private D-Bus with no real network calls."""

import json
import os
from pathlib import Path
import select
import shutil
import subprocess
import sys
import unittest


SHELL = Path(__file__).resolve().parents[1] / "experiments" / "visual" / "straight-bar"


class WifiConnectivityTest(unittest.TestCase):
    def test_private_networkmanager_events(self):
        if not shutil.which("dbus-run-session"):
            self.skipTest("Private D-Bus unavailable")
        try:
            from gi.repository import Gio  # noqa: F401
        except ImportError:
            self.skipTest("PyGObject/Gio unavailable")
        subprocess.run(["dbus-run-session", "--", sys.executable, __file__, "fixture"], check=True, timeout=24)


def private_fixture():
    from gi.repository import Gio, GLib

    sys.path.insert(0, str(SHELL))
    from wifi_connectivity import DEVICE, NM, NM_PATH, PROPERTIES, WIRELESS, portal_url

    bus = Gio.bus_get_sync(Gio.BusType.SESSION)
    variant = GLib.Variant
    device = NM_PATH + "/Devices/1"
    active = NM_PATH + "/ActiveConnection/1"
    ipv4 = NM_PATH + "/IP4Config/1"
    ipv6 = NM_PATH + "/IP6Config/1"
    bus.call_sync("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "RequestName",
                  variant("(su)", (NM, 0)), None, Gio.DBusCallFlags.NONE, 1000, None)
    pending = []

    def register(path, interface, fields, methods=""):
        properties = "".join(f'<property name="{name}" type="{value.get_type_string()}" access="read"/>'
                             for name, value in fields.items())
        xml = f'<node><interface name="{interface}">{properties}{methods}</interface></node>'
        node = Gio.DBusNodeInfo.new_for_xml(xml)

        def method(_bus, _sender, _path, _interface, name, _arg, reply):
            if name == "GetDevices":
                reply.return_value(variant("(ao)", ([device],)))
            else:
                pending.append(reply)

        bus.register_object(path, node.interfaces[0], method, lambda *_args: fields[_args[-1]], None)

        def change(**values):
            fields.update({name: variant(fields[name].get_type_string(), value) for name, value in values.items()})
            bus.emit_signal(None, path, PROPERTIES, "PropertiesChanged",
                            variant("(sa{sv}as)", (interface, {name: fields[name] for name in values}, [])))

        return change

    change_manager = register(NM_PATH, NM, {
        "ConnectivityCheckAvailable": variant("b", True), "ConnectivityCheckEnabled": variant("b", True),
        "ConnectivityCheckUri": variant("s", "http://login.invalid/check"), "Connectivity": variant("u", 4),
    }, '<method name="GetDevices"><arg type="ao" direction="out"/></method>'
       '<method name="CheckConnectivity"><arg type="u" direction="out"/></method>')
    change_device = register(device, DEVICE, {
        "DeviceType": variant("u", 2), "Managed": variant("b", True), "Interface": variant("s", "wifi-test"),
        "State": variant("u", 100), "ActiveConnection": variant("o", active),
        "Ip4Config": variant("o", ipv4), "Ip6Config": variant("o", ipv6),
        "Ip4Connectivity": variant("u", 2), "Ip6Connectivity": variant("u", 4),
    })
    change_ap = register(device, WIRELESS, {"ActiveAccessPoint": variant("o", NM_PATH + "/AccessPoint/1")})
    for family, path, address, gateway, prefix in (
        (4, ipv4, "192.0.2.2", "192.0.2.1", 24), (6, ipv6, "2001:db8::2", "2001:db8::1", 64),
    ):
        register(path, f"{NM}.IP{family}Config", {
            "AddressData": variant("aa{sv}", [{"address": variant("s", address), "prefix": variant("u", prefix)}]),
            "Gateway": variant("s", gateway),
        })

    assert not portal_url("file:///tmp/test") and not portal_url("https://user@host.invalid/")
    env = {**os.environ, "DBUS_SYSTEM_BUS_ADDRESS": os.environ["DBUS_SESSION_BUS_ADDRESS"]}
    with subprocess.Popen([sys.executable, SHELL / "wifi_connectivity.py"], env=env, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE) as observer:
        context = GLib.MainContext.default()

        def wait_until(predicate):
            remaining = 240
            while not predicate():
                if context.pending():
                    context.iteration(False)
                else:
                    select.select([], [], [], 0.025)
                remaining -= 1
                assert remaining > 0, "private Wi-Fi observer timed out"

        def reply():
            wait_until(lambda: select.select([observer.stdout], [], [], 0)[0] or observer.poll() is not None)
            return json.loads(observer.stdout.readline())

        def status(expected):
            value = reply()["connectivity"]["wifi-test"]
            assert value["state"] == expected, value
            return value

        def request(current, action):
            message = json.dumps({"action": action, "interface": "wifi-test", "id": current["id"]})
            observer.stdin.write((message + "\n").encode())
            observer.stdin.flush()

        try:
            first = status("partial-portal")
            assert first["families"] == {"4": "portal", "6": "full"}
            assert first["portalUrl"] == "http://login.invalid/check"
            assert first["details"]["gateway4"] == "192.0.2.1"
            request(first, "portal")
            assert reply() == {"portalRequest": first["id"], "portalUrl": "http://login.invalid/check"}
            assert not pending

            change_manager(ConnectivityCheckEnabled=False)
            disabled = status("disabled")
            assert not disabled["portalUrl"] and not disabled["canCheck"]
            request(first, "portal")
            assert reply() == {"portalRequest": first["id"], "portalUrl": ""}
            request(disabled, "check")
            assert reply() == {"probeFinished": disabled["id"], "success": False}
            assert not pending

            change_manager(ConnectivityCheckEnabled=True)
            current = status("unknown")
            request(current, "check")
            wait_until(lambda: pending)
            change_device(ActiveConnection=NM_PATH + "/ActiveConnection/2")
            # The state text is the same, but the generation must advance.
            assert status("unknown")["id"] != current["id"]
            pending.pop().return_value(variant("(u)", (4,)))
            assert reply() == {"probeFinished": current["id"], "success": True}

            change_device(Ip4Connectivity=3, Ip6Connectivity=1)
            status("checking")
            status("limited")
            change_device(Ip4Connectivity=4)
            partial = status("partial")
            change_ap(ActiveAccessPoint=NM_PATH + "/AccessPoint/2")
            assert status("unknown")["id"] != partial["id"]
        finally:
            observer.stdin.close()
            if observer.poll() is None:
                observer.terminate()


if __name__ == "__main__":
    private_fixture()
