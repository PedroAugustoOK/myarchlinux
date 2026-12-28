"""Run one wireless operation with private stdin for credentials and replies."""

import json
import os
import re
import sys
import time

from gi.repository import Gio, GLib

import desktop_preferences as preferences

NM = "org.freedesktop.NetworkManager"
NM_PATH = "/org/freedesktop/NetworkManager"
PROPERTIES = "org.freedesktop.DBus.Properties"
BLUEZ = "org.bluez"
AGENT = BLUEZ + ".Agent1"
AGENT_PATH = "/org/myarch/PairingAgent"


def emit(**message):
    print(json.dumps(message), flush=True)


def call(bus, service, path, interface, method, args=None, timeout=8000):
    flags = Gio.DBusCallFlags.NONE
    if service == NM and method in ("Set", "RequestScan", "AddAndActivateConnection2", "Update2"):
        flags = Gio.DBusCallFlags.ALLOW_INTERACTIVE_AUTHORIZATION
    return bus.call_sync(
        service, path, interface, method, args, None, flags, timeout, None,
    ).unpack()


def property_value(bus, service, path, interface, name):
    return call(bus, service, path, PROPERTIES, "Get", GLib.Variant("(ss)", (interface, name)))[0]


def set_property(bus, service, path, interface, name, value):
    call(bus, service, path, PROPERTIES, "Set", GLib.Variant("(ssv)", (interface, name, value)))


def wifi(bus, request):
    action = request["action"]
    if action == "power":
        set_property(bus, NM, NM_PATH, NM, "WirelessEnabled", GLib.Variant("b", request["enabled"]))
        return

    device = call(bus, NM, NM_PATH, NM, "GetDeviceByIpIface",
                  GLib.Variant("(s)", (request["interface"],)))[0]
    if action == "scan":
        call(bus, NM, device, NM + ".Device.Wireless", "RequestScan", GLib.Variant("(a{sv})", ({},)))
    elif action == "hidden":
        ssid = request["ssid"].encode()
        if not 1 <= len(ssid) <= 32 or b"\0" in ssid:
            raise ValueError("invalid-ssid")
        security = request["security"]
        if security not in ("open", "wpa-psk", "sae", "owe"):
            raise ValueError("unsupported-security")
        settings = {
            "connection": {"type": GLib.Variant("s", "802-11-wireless"),
                           "id": GLib.Variant("s", request["ssid"])},
            "802-11-wireless": {"mode": GLib.Variant("s", "infrastructure"),
                                "ssid": GLib.Variant("ay", ssid),
                                "hidden": GLib.Variant("b", True)},
        }
        if security != "open":
            settings["802-11-wireless-security"] = {"key-mgmt": GLib.Variant("s", security)}
        if security in ("wpa-psk", "sae"):
            password = request["password"]
            if not 8 <= len(password.encode()) <= 63 and not (
                security == "wpa-psk" and re.fullmatch(r"[0-9a-fA-F]{64}", password)
            ):
                raise ValueError("invalid-password")
            settings["802-11-wireless-security"]["psk"] = GLib.Variant("s", password)
        options = {"persist": GLib.Variant("s", "volatile")}
        profile, active, _ = call(bus, NM, NM_PATH, NM, "AddAndActivateConnection2",
                                  GLib.Variant("(a{sa{sv}}ooa{sv})", (settings, device, "/", options)))
        try:
            wait_for_activation(bus, active)
        except (GLib.Error, ValueError):
            try:
                call(bus, NM, NM_PATH, NM, "DeactivateConnection", GLib.Variant("(o)", (active,)))
            except GLib.Error:
                pass  # NetworkManager has already brought the activation down.
            raise
        # Reuse the activated settings, including credentials, when persisting.
        call(bus, NM, profile, NM + ".Settings.Connection", "Update2",
             GLib.Variant("(a{sa{sv}}ua{sv})", ({}, 1, {})))
    else:
        raise ValueError("unknown-action")


def wait_for_activation(bus, active):
    deadline = time.monotonic() + 45
    interface = NM + ".Connection.Active"
    while time.monotonic() < deadline:
        state = property_value(bus, NM, active, interface, "State")
        if state == 2:
            return
        if state > 2:
            raise ValueError("activation-failed")
        time.sleep(0.4)
    raise ValueError("activation-timeout")


def bluetooth_power(bus, adapter, request):
    if not re.fullmatch(r"/org/bluez/hci[0-9]+", adapter):
        raise ValueError("invalid-request")
    path = preferences.state_path("bluetooth-power.json")
    restore = request["action"] == "restore-power"
    if restore and not path.exists():
        return
    interface = BLUEZ + ".Adapter1"
    address = property_value(bus, BLUEZ, adapter, interface, "Address").upper()
    if not re.fullmatch(r"(?:[0-9A-F]{2}:){5}[0-9A-F]{2}", address):
        raise ValueError("invalid-request")
    try:
        with preferences.locked(path):
            saved = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
            if not isinstance(saved, dict):
                raise ValueError("invalid-power-preferences")
            if restore and address not in saved:
                return
            enabled = saved[address] if restore else request["enabled"]
            if not isinstance(enabled, bool):
                raise ValueError("invalid-power-preferences" if restore else "invalid-request")
            if property_value(bus, BLUEZ, adapter, interface, "Powered") != enabled:
                set_property(bus, BLUEZ, adapter, interface, "Powered", GLib.Variant("b", enabled))
                if property_value(bus, BLUEZ, adapter, interface, "Powered") != enabled:
                    raise ValueError("power-unconfirmed")
            if not restore and saved.get(address) is not enabled:
                saved[address] = enabled
                try:
                    preferences.write(path, json.dumps(saved, sort_keys=True) + "\n")
                except OSError as error:
                    raise ValueError("power-save-failed") from error
    except (json.JSONDecodeError, UnicodeError, OSError) as error:
        raise ValueError("invalid-power-preferences") from error


def bluez(bus, request):
    action = request["action"]
    adapter = request["adapter"]
    if action in ("power", "restore-power"):
        bluetooth_power(bus, adapter, request)
        return
    if action == "scan":
        discover(bus, adapter)
        return
    device = request["device"]
    interface = BLUEZ + ".Device1"
    if action == "pair":
        Pairing(bus, device).run()
    elif action == "trust":
        set_property(bus, BLUEZ, device, interface, "Trusted", GLib.Variant("b", request["enabled"]))
    elif action == "forget":
        call(bus, BLUEZ, adapter, BLUEZ + ".Adapter1", "RemoveDevice", GLib.Variant("(o)", (device,)))
    else:
        methods = {"connect": "Connect", "disconnect": "Disconnect"}
        call(bus, BLUEZ, device, interface, methods[action], timeout=35000)


def discover(bus, adapter):
    interface = BLUEZ + ".Adapter1"
    discovery_filter = {
        "Transport": GLib.Variant("s", "auto"),
        "DuplicateData": GLib.Variant("b", False),
    }
    call(bus, BLUEZ, adapter, interface, "SetDiscoveryFilter",
         GLib.Variant("(a{sv})", (discovery_filter,)))
    call(bus, BLUEZ, adapter, interface, "StartDiscovery")
    loop = GLib.MainLoop()
    stop = GLib.timeout_add_seconds(20, lambda: loop.quit() or False)
    stdin = GLib.io_add_watch(0, GLib.PRIORITY_DEFAULT, GLib.IO_IN | GLib.IO_HUP,
                              lambda *_: loop.quit() or True)
    try:
        loop.run()
    finally:
        if GLib.MainContext.default().find_source_by_id(stop):
            GLib.source_remove(stop)
        GLib.source_remove(stdin)
        call(bus, BLUEZ, adapter, interface, "StopDiscovery")


AGENT_XML = """<node><interface name="org.bluez.Agent1">
  <method name="Release"/>
  <method name="Cancel"/>
  <method name="RequestPinCode"><arg type="o"/><arg type="s" direction="out"/></method>
  <method name="RequestPasskey"><arg type="o"/><arg type="u" direction="out"/></method>
  <method name="DisplayPinCode"><arg type="o"/><arg type="s"/></method>
  <method name="DisplayPasskey"><arg type="o"/><arg type="u"/><arg type="q"/></method>
  <method name="RequestConfirmation"><arg type="o"/><arg type="u"/></method>
  <method name="RequestAuthorization"><arg type="o"/></method>
  <method name="AuthorizeService"><arg type="o"/><arg type="s"/></method>
</interface></node>"""


class Pairing:
    def __init__(self, bus, device):
        self.bus = bus
        self.device = device
        self.loop = GLib.MainLoop()
        self.pending = None
        self.error = None
        self.cancelled = False

    def run(self):
        owner = call(self.bus, "org.freedesktop.DBus", "/org/freedesktop/DBus",
                     "org.freedesktop.DBus", "GetNameOwner", GLib.Variant("(s)", (BLUEZ,)))[0]
        self.owner = owner
        agent = Gio.DBusNodeInfo.new_for_xml(AGENT_XML).interfaces[0]
        registration = self.bus.register_object(AGENT_PATH, agent, self.prompt, None, None)
        manager = BLUEZ + ".AgentManager1"
        call(self.bus, owner, "/org/bluez", manager, "RegisterAgent",
             GLib.Variant("(os)", (AGENT_PATH, "KeyboardDisplay")))
        watch = GLib.io_add_watch(0, GLib.PRIORITY_DEFAULT, GLib.IO_IN | GLib.IO_HUP, self.answer)
        try:
            self.bus.call(owner, self.device, BLUEZ + ".Device1", "Pair", None, None,
                          Gio.DBusCallFlags.NONE, 60000, None, self.finished)
            self.loop.run()
            if self.error:
                raise self.error
        finally:
            self.reject()
            GLib.source_remove(watch)
            try:
                call(self.bus, owner, "/org/bluez", manager, "UnregisterAgent",
                     GLib.Variant("(o)", (AGENT_PATH,)))
            except GLib.Error:
                pass
            self.bus.unregister_object(registration)

    def finished(self, connection, result):
        try:
            connection.call_finish(result)
        except GLib.Error as error:
            if not self.cancelled:
                self.error = error
        self.loop.quit()

    def prompt(self, _connection, sender, _path, _interface, method, arguments, invocation):
        args = arguments.unpack()
        if sender != self.owner or (args and args[0] != self.device):
            invocation.return_dbus_error(BLUEZ + ".Error.Rejected", "Unexpected pairing request")
            return
        if method in ("Release", "Cancel"):
            self.reject()
            emit(prompt="")
            invocation.return_value(None)
        elif method in ("DisplayPinCode", "DisplayPasskey"):
            code = f"{args[1]:06d}" if method == "DisplayPasskey" else args[1]
            emit(prompt="display", code=code)
            invocation.return_value(None)
        elif self.pending:
            invocation.return_dbus_error(BLUEZ + ".Error.Rejected", "Pairing request already pending")
        else:
            self.pending = (method, invocation)
            if method == "RequestConfirmation":
                emit(prompt="confirm", code=f"{args[1]:06d}")
            elif method in ("RequestPinCode", "RequestPasskey"):
                emit(prompt="pin" if method == "RequestPinCode" else "passkey")
            else:
                emit(prompt="authorize")

    def reject(self):
        if self.pending:
            self.pending[1].return_dbus_error(BLUEZ + ".Error.Rejected", "Pairing declined")
            self.pending = None

    def answer(self, _fd, condition):
        line = sys.stdin.readline() if condition & GLib.IO_IN else ""
        response = json.loads(line) if line else {"cancel": True}
        if response.get("cancel"):
            self.cancelled = True
            self.reject()
            self.bus.call(self.owner, self.device, BLUEZ + ".Device1", "CancelPairing", None,
                          None, Gio.DBusCallFlags.NONE, 8000, None, self.cancel_finished)
        elif self.pending:
            method, invocation = self.pending
            if not response.get("accept"):
                self.reject()
            else:
                pin = response.get("code", "")
                if method == "RequestPinCode" and 1 <= len(pin) <= 16:
                    invocation.return_value(GLib.Variant("(s)", (pin,)))
                elif method == "RequestPasskey" and re.fullmatch(r"[0-9]{1,6}", pin):
                    invocation.return_value(GLib.Variant("(u)", (int(pin),)))
                elif method not in ("RequestPinCode", "RequestPasskey"):
                    invocation.return_value(None)
                else:
                    self.reject()
                self.pending = None
            emit(prompt="")
        return True

    def cancel_finished(self, _connection, _result):
        self.loop.quit()


def main():
    try:
        # Leave later pairing and cancellation replies in the pipe for GLib.
        line = bytearray()
        while (byte := os.read(0, 1)) not in (b"", b"\n"):
            line.extend(byte)
        request = json.loads(line)
        bus = Gio.bus_get_sync(Gio.BusType.SYSTEM)
        {"wifi": wifi, "bluetooth": bluez}[request["service"]](bus, request)
        return 0
    except GLib.Error as error:
        remote = Gio.DBusError.get_remote_error(error) or "unavailable"
        emit(error=remote.rsplit(".", 1)[-1])
    except ValueError as error:
        emit(error=str(error) if str(error) in {
            "invalid-ssid", "invalid-password", "unsupported-security",
            "activation-failed", "activation-timeout",
            "invalid-power-preferences", "power-unconfirmed", "power-save-failed",
        } else "invalid-request")
    except (KeyError, TypeError, OSError):
        emit(error="invalid-request")
    return 1


if __name__ == "__main__":
    sys.exit(main())
