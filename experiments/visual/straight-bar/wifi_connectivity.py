"""Observe NetworkManager Wi-Fi connectivity on the system bus."""

import ipaddress
import json
import sys
import time
from urllib.parse import urlsplit

from gi.repository import Gio, GLib

from wireless_request import NM, NM_PATH, PROPERTIES, call, emit

DEVICE = NM + ".Device"
WIRELESS = DEVICE + ".Wireless"
IP_INTERFACES = {NM + ".IP4Config", NM + ".IP6Config"}
LOGIN = "org.freedesktop.login1"
CHECK_FIELDS = {"ConnectivityCheckAvailable", "ConnectivityCheckEnabled", "ConnectivityCheckUri"}
CONNECTIVITY = {1: "none", 2: "portal", 3: "limited", 4: "full"}
FAMILIES = ("4", "6")


def portal_url(value):
    if any(ord(char) <= 32 or ord(char) == 127 or char == "\\" for char in value):
        return ""
    try:
        url = urlsplit(value)
        return value if url.scheme in ("http", "https") and url.hostname and url.username is None else ""
    except ValueError:
        return ""


def family_state(config, connectivity):
    if not config.get("AddressData"):
        return ""
    has_route = config.get("Gateway") or any(route.get("prefix") == 0 for route in config.get("RouteData", []))
    return CONNECTIVITY.get(connectivity, "unknown") if has_route else "local"


def summary(families, check, limited_seconds):
    states = set(families.values()) - {"", "local"}
    if not states:
        return "local" if "local" in families.values() else "configuring"
    if check != "enabled":
        return check
    if "portal" in states:
        return "partial-portal" if "full" in states else "portal"
    if "full" in states:
        return "partial" if len(states) > 1 else "full"
    if "limited" in states:
        return "limited" if limited_seconds >= 3 else "checking"
    return "none" if states == {"none"} else "unknown"


class WifiConnectivity:
    def __init__(self, bus):
        self.bus = bus
        self.owner = ""
        self.devices = []
        self.configs = set()
        self.sessions = {}
        self.snapshot = {}
        self.changed = set()
        self.refresh_source = 0
        self.limited_source = 0
        self.initial = True
        self.sleeping = False
        self.probe = None
        self.generation = 0
        self.loop = GLib.MainLoop()
        Gio.bus_watch_name_on_connection(bus, NM, Gio.BusNameWatcherFlags.NONE, self.appeared, self.vanished)
        bus.signal_subscribe(NM, PROPERTIES, "PropertiesChanged", None, None, Gio.DBusSignalFlags.NONE,
                             self.properties_changed)
        for signal in ("DeviceAdded", "DeviceRemoved"):
            bus.signal_subscribe(NM, NM, signal, NM_PATH, None, Gio.DBusSignalFlags.NONE, self.devices_changed)
        bus.signal_subscribe(LOGIN, LOGIN + ".Manager", "PrepareForSleep", "/org/freedesktop/login1",
                             None, Gio.DBusSignalFlags.NONE, self.prepare_for_sleep)
        GLib.io_add_watch(sys.stdin, GLib.PRIORITY_DEFAULT, GLib.IO_IN | GLib.IO_HUP, self.read_request)

    def get(self, path, interface):
        return call(self.bus, self.owner, path, PROPERTIES, "GetAll", GLib.Variant("(s)", (interface,)),
                    timeout=1500)[0]

    def publish(self, snapshot):
        if self.snapshot != snapshot:
            self.snapshot = snapshot
            emit(connectivity=snapshot)

    def appeared(self, _bus, _name, owner):
        self.owner = owner
        self.devices_changed()

    def vanished(self, *_args):
        self.owner = ""
        self.devices = []
        self.invalidate()

    def invalidate(self):
        self.sessions.clear()
        self.changed.clear()
        self.configs.clear()
        self.publish({})

    def devices_changed(self, *_args):
        try:
            self.devices = call(self.bus, self.owner, NM_PATH, NM, "GetDevices", timeout=1500)[0]
        except GLib.Error:
            self.devices = []
        self.schedule()

    def properties_changed(self, _bus, sender, path, _interface, _signal, params):
        if sender != self.owner or self.sleeping:
            return
        interface, changed, invalidated = params.unpack()
        names = set(changed) | set(invalidated)
        if interface == DEVICE and path in self.devices:
            self.changed.update((path, family) for family in FAMILIES if f"Ip{family}Connectivity" in names)
            if names & {"State", "ActiveConnection", "Ip4Config", "Ip6Config", "Ip4Connectivity", "Ip6Connectivity"}:
                self.schedule()
        elif (interface == NM and path == NM_PATH and names & CHECK_FIELDS
              or interface == WIRELESS and path in self.devices and "ActiveAccessPoint" in names
              or interface in IP_INTERFACES and path in self.configs):
            self.schedule()

    def prepare_for_sleep(self, _bus, _sender, _path, _interface, _signal, params):
        self.sleeping = params.unpack()[0]
        self.invalidate()
        if not self.sleeping:
            self.schedule()

    def schedule(self):
        if not self.refresh_source:
            self.refresh_source = GLib.idle_add(self.refresh)

    def read_device(self, path, check, uri, configs, accepted):
        device = self.get(path, DEVICE)
        active = device.get("ActiveConnection", "/")
        if device.get("DeviceType") != 2 or not device.get("Managed") or device.get("State") != 100 or active == "/":
            return None
        name = device["Interface"]
        access_point = self.get(path, WIRELESS).get("ActiveAccessPoint", "/")
        states = {}
        details = {}
        route_key = []
        for family in FAMILIES:
            ip_path = device.get(f"Ip{family}Config", "/")
            config = {} if ip_path == "/" else self.get(ip_path, f"{NM}.IP{family}Config")
            configs.add(ip_path)
            states[family] = family_state(config, device.get(f"Ip{family}Connectivity"))
            details[f"ip{family}"] = ", ".join(f"{item['address']}/{item['prefix']}"
                                               for item in config.get("AddressData", []))
            details[f"gateway{family}"] = config.get("Gateway", "")
            if family == "4":
                details["dns4"] = ", ".join(item.get("uri") or item["address"]
                                            for item in config.get("NameserverData", []))
            else:
                details["dns6"] = ", ".join(str(ipaddress.IPv6Address(bytes(address)))
                                            for address in config.get("Nameservers", []))
            route_key.append((ip_path, config.get("AddressData"), config.get("Gateway"), config.get("RouteData")))
        key = (self.owner, path, active, access_point, route_key, check, uri)
        previous = self.sessions.get(name)
        if previous and previous["key"] == key:
            session = previous
        else:
            self.generation += 1
            session = {"key": key, "id": self.generation, "fresh": set(), "limited_since": None}
        if self.initial or accepted == session["id"]:
            session["fresh"].update(FAMILIES)
        session["fresh"].update(family for family in FAMILIES if (path, family) in self.changed)
        families = {family: state if state in ("", "local") or (check == "enabled" and family in session["fresh"])
                    else "unknown" for family, state in states.items()}
        now = time.monotonic()
        if "limited" in families.values():
            if session["limited_since"] is None:
                session["limited_since"] = now
            age = now - session["limited_since"]
        else:
            session["limited_since"] = None
            age = 0
        state = summary(families, check, age)
        return name, session, {"id": session["id"], "state": state, "families": families, "details": details}

    def refresh(self, accepted=None):
        self.refresh_source = 0
        if self.limited_source:
            GLib.source_remove(self.limited_source)
            self.limited_source = 0
        if not self.owner or self.sleeping:
            return False
        try:
            manager = self.get(NM_PATH, NM)
        except GLib.Error:
            self.invalidate()
            return False
        check = ("unavailable" if not manager.get("ConnectivityCheckAvailable") else
                 "enabled" if manager.get("ConnectivityCheckEnabled") else "disabled")
        uri = portal_url(manager.get("ConnectivityCheckUri", ""))
        sessions = {}
        snapshot = {}
        configs = set()
        for path in self.devices:
            try:
                entry = self.read_device(path, check, uri, configs, accepted)
            except GLib.Error:
                continue  # A device or IP configuration can disappear during the read.
            if entry:
                name, session, status = entry
                sessions[name] = session
                status.update(canCheck=check == "enabled", portalUrl=uri if status["state"] in
                              ("portal", "partial-portal") else "")
                snapshot[name] = status
        self.initial = False
        self.sessions, self.configs = sessions, configs
        self.changed.clear()
        self.publish(snapshot)
        deadlines = [sessions[name]["limited_since"] + 3 for name, status in snapshot.items()
                     if status["state"] == "checking"]
        if deadlines:
            self.limited_source = GLib.timeout_add(max(1, int((min(deadlines) - time.monotonic()) * 1000) + 1),
                                                   self.announce_limited)
        return False

    def announce_limited(self):
        self.limited_source = 0
        self.schedule()
        return False

    def read_request(self, _source, condition):
        if not condition & GLib.IO_IN:
            self.loop.quit()
            return False
        # Leave the next request in the pipe so the GLib watch can wake for it.
        line = sys.stdin.buffer.raw.readline()
        if not line:
            self.loop.quit()
            return False
        request = json.loads(line)
        self.reconcile()
        status = self.snapshot.get(request["interface"], {})
        same_session = status.get("id") == request["id"]
        if request.get("action") == "portal":
            emit(portalRequest=request["id"], portalUrl=status.get("portalUrl", "") if same_session else "")
            return True
        if request.get("action") != "check" or self.probe is not None:
            return True
        if not status.get("canCheck") or not same_session:
            emit(probeFinished=request["id"], success=False)
            return True
        self.probe = request["id"]
        self.bus.call(self.owner, NM_PATH, NM, "CheckConnectivity", None, None,
                      Gio.DBusCallFlags.ALLOW_INTERACTIVE_AUTHORIZATION, 25000, None, self.probe_finished)
        return True

    def reconcile(self, accepted=None):
        if self.refresh_source:
            GLib.source_remove(self.refresh_source)
        self.refresh(accepted)

    def probe_finished(self, bus, result):
        probe, self.probe = self.probe, None
        try:
            bus.call_finish(result)
        except GLib.Error:
            emit(probeFinished=probe, success=False)
        else:
            # The method result is global. Only re-read the matching device generation.
            self.reconcile(probe)
            emit(probeFinished=probe, success=True)


if __name__ == "__main__":
    WifiConnectivity(Gio.bus_get_sync(Gio.BusType.SYSTEM)).loop.run()
