#!/usr/bin/python3
"""MyArch session power adapter. Only explicit actions change charge settings."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

UP = "org.freedesktop.UPower"
PP = "net.hadess.PowerProfiles"
LOGIN = "org.freedesktop.login1"
SAVER = "org.freedesktop.ScreenSaver"
KNOWN = ("power-saver", "balanced", "performance")
LOCK = ["swaylock", "-f", "-e", "-k", "-c", "191721", "--ring-color", "cbb8f4"]
STATE = Path(os.getenv("XDG_STATE_HOME") or Path.home()/".local/state") / "myarchlinux/power.json"
CONFIG = Path(os.getenv("XDG_CONFIG_HOME") or Path.home()/".config") / "myarchlinux/idle.json"


def read(path):
    try:
        data = json.loads(path.read_text())
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def properties(obj, interface):
    return obj.GetAll(interface, dbus_interface=dbus.PROPERTIES_IFACE, timeout=3)


def battery(bus):
    root = bus.get_object(UP, "/org/freedesktop/UPower")
    info = properties(root, UP)
    source = "battery" if info["OnBattery"] else "ac"
    devices = []
    for path in root.EnumerateDevices(dbus_interface=UP):
        obj = bus.get_object(UP, path)
        item = properties(obj, UP + ".Device")
        if item["Type"] == 2 and item["PowerSupply"] and item["IsPresent"]:
            devices.append((obj, item))
    result = dict(source=source, lid=bool(info.get("LidIsClosed")))
    if not devices:
        return result, None
    obj, item = devices[0]
    if len(devices) > 1:
        obj = None
        item = properties(bus.get_object(UP, "/org/freedesktop/UPower/devices/DisplayDevice"), UP + ".Device")
    result.update(percent=round(item["Percentage"]), state=int(item["State"]),
                  watts=round(item["EnergyRate"], 1), health=round(item["Capacity"]),
                  seconds=int(item["TimeToFull"] if item["State"] == 1 else item["TimeToEmpty"]))
    if obj and item.get("ChargeThresholdSupported"):
        result["limit"] = bool(item["ChargeThresholdEnabled"])
        end = int(item.get("ChargeEndThreshold", 0))
        if 0 < end <= 100:
            result["end"] = end
            # Some firmware keeps reporting Charging at zero rate on AC.
            result["atLimit"] = (result["limit"] and source == "ac" and end < 100
                                 and item["Percentage"] >= end and item["EnergyRate"] == 0
                                 and item["State"] in (1, 4, 5))
    return result, obj


def notify(message):
    subprocess.Popen(["notify-send", "-u", "critical", "MyArch", message],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def automatic(state, data):
    """Derive transitions without inferring the power source from charge rate."""
    low = data.get("state") == 2 and data.get("percent", 100) <= 10
    alert = low and not state.get("low")
    if low or data.get("state") in (1, 4) or data.get("percent", 0) > 12:
        state["low"] = low
    restore = state.get("once") and (data.get("source") == "battery"
                                     or data.get("state") == 4 or data.get("percent") == 100)
    return alert, restore


class Inhibitors(dbus.service.Object):
    def __init__(self, bus, update):
        self.clients = {}
        self.update = update
        self.cookie = 0
        super().__init__(bus, "/ScreenSaver")
        self.add_to_connection(bus, "/org/freedesktop/ScreenSaver")
        bus.add_signal_receiver(self.disconnected, "NameOwnerChanged", "org.freedesktop.DBus")

    SUPPORTS_MULTIPLE_OBJECT_PATHS = True

    @dbus.service.method(SAVER, in_signature="ss", out_signature="u", sender_keyword="sender")
    def Inhibit(self, application, reason, sender=None):
        self.cookie += 1
        self.clients[self.cookie] = sender
        self.update()
        return self.cookie

    @dbus.service.method(SAVER, in_signature="u", out_signature="", sender_keyword="sender")
    def UnInhibit(self, cookie, sender=None):
        if self.clients.get(cookie) == sender:
            del self.clients[cookie]
            self.update()

    def disconnected(self, name, old, new):
        if not new and name in self.clients.values():
            self.clients = {k: v for k, v in self.clients.items() if v != name}
            self.update()


class Service:
    def __init__(self):
        self.bus = dbus.SystemBus()
        self.login = dbus.Interface(self.bus.get_object(LOGIN, "/org/freedesktop/login1"), LOGIN + ".Manager")
        self.state = read(STATE)
        self.previous = None
        self.last_lid = None
        self.inhibitors = None
        self.error = ""
        self.pending = False
        self.unplugged_at = None
        session = dbus.SessionBus()
        if session.request_name(SAVER, dbus.bus.NAME_FLAG_DO_NOT_QUEUE) == dbus.bus.REQUEST_NAME_REPLY_PRIMARY_OWNER:
            self.inhibitors = Inhibitors(session, self.schedule)
        for name in (UP, PP):
            self.bus.add_signal_receiver(self.schedule, "PropertiesChanged", dbus.PROPERTIES_IFACE, bus_name=name)
        self.bus.add_signal_receiver(self.schedule, "PrepareForSleep", LOGIN + ".Manager")
        GLib.timeout_add_seconds(30, self.refresh)
        GLib.io_add_watch(sys.stdin, GLib.IO_IN | GLib.IO_HUP, self.command)

    def schedule(self, *_):
        if not self.pending:
            self.pending = True
            GLib.timeout_add(250, self.delayed)

    def delayed(self):
        self.pending = False
        self.refresh()
        return False

    def recheck_source(self):
        if self.unplugged_at is not None:
            self.refresh()
        return False

    def command(self, stream, condition):
        line = stream.readline()
        if not line:
            sys.exit(0)
        self.refresh(line.strip())
        return True

    def refresh(self, action=""):
        self.error = ""
        before = json.dumps(self.state)
        config = read(CONFIG)
        data = dict(awake=bool(self.state.get("awake")), inhibited=bool(self.inhibitors and self.inhibitors.clients))
        for key, default in (("saver", 150), ("lock", 300)):
            value = config.get(key, default)
            data[key] = value if type(value) is int and 0 <= value <= 86400 else default
        if action in ("kbd-up", "kbd-down", "kbd-toggle"):
            try:
                keyboard = dbus.Interface(self.bus.get_object(UP, "/org/freedesktop/UPower/KbdBacklight"),
                                          UP + ".KbdBacklight")
                maximum, current = keyboard.GetMaxBrightness(), keyboard.GetBrightness()
                target = current + (1 if action == "kbd-up" else -1) * max(1, round(maximum / 10))
                if action == "kbd-toggle":
                    target = 0 if current else maximum
                keyboard.SetBrightness(max(0, min(maximum, target)))
                data["keyboard"] = round(100 * keyboard.GetBrightness() / maximum)
            except (dbus.DBusException, ZeroDivisionError):
                data["keyboard"] = -1
        if action == "awake":
            self.state["awake"] = data["awake"] = not data["awake"]
        try:
            for key, method in (("suspend", self.login.CanSuspend), ("hibernate", self.login.CanHibernate)):
                data[key] = method(timeout=2) in ("yes", "challenge") and bool(shutil.which("swaylock"))
            if not resume_ready():
                data["hibernate"] = False
        except (OSError, dbus.DBusException):
            data.update(suspend=False, hibernate=False)
        try:
            status, device = battery(self.bus)
            data.update(status)
            alert, restore = automatic(self.state, data)
            data["lowAlert"] = alert
            # USB-C renegotiation can briefly look like an unplug.
            if restore and data["source"] == "battery" and data.get("percent", 0) < 100 and data.get("state") != 4:
                if self.unplugged_at is None:
                    self.unplugged_at = time.monotonic()
                    GLib.timeout_add(2050, self.recheck_source)
                restore = time.monotonic() - self.unplugged_at >= 2
            else:
                self.unplugged_at = None
            if self.last_lid != data["lid"] or action == "outputs":
                self.last_lid = data["lid"]
                update_lid(data["lid"])
            if "percent" in data:
                now = int(time.time())
                history = self.state.setdefault("history", [])
                if not history or now - history[-1][0] >= 300:
                    history.append([now, data["percent"], data["source"]])
                self.state["history"] = [h for h in history if h[0] >= now - 86400][-288:]
                data["history"] = [dict(age=(now - stamp) // 300, value=value)
                                   for stamp, value, _ in self.state["history"]]
            if "limit" in data and (restore or action in ("limit", "once")):
                if action == "once" and data["percent"] == 100:
                    raise ValueError()
                if action == "once" and (not data["limit"] or data["source"] != "ac"):
                    raise ValueError()
                enable = bool(restore or (action == "limit" and not data["limit"]))
                device.EnableChargeThreshold(enable, dbus_interface=UP + ".Device", timeout=5)
                confirmed, _ = battery(self.bus)
                if confirmed.get("limit") != enable:
                    raise ValueError()
                data.update(confirmed)
                self.state["once"] = not enable and action == "once"
        except (dbus.DBusException, KeyError, ValueError, OSError):
            self.error = "Confira a bateria e a permissão de carga"
        data["once"] = bool(self.state.get("once"))
        try:
            obj = self.bus.get_object(PP, "/net/hadess/PowerProfiles")
            props = properties(obj, PP)
            data["profiles"] = [p["Profile"] for p in props["Profiles"] if p["Profile"] in KNOWN]
            data["profile"] = props["ActiveProfile"]
            if "source" in data:
                desired = action if action in KNOWN else None
                if not desired and self.previous != data["source"]:
                    desired = self.state.get(data["source"])
                if desired and desired not in data["profiles"]:
                    raise ValueError()
                if desired in data["profiles"]:
                    obj.Set(PP, "ActiveProfile", dbus.String(desired), dbus_interface=dbus.PROPERTIES_IFACE, timeout=4)
                    data["profile"] = properties(obj, PP)["ActiveProfile"]
                    if data["profile"] != desired:
                        raise ValueError()
                    self.state[data["source"]] = desired
                self.previous = data["source"]
        except (dbus.DBusException, KeyError, ValueError):
            self.error = self.error or "Perfil de energia indisponível"
        if before != json.dumps(self.state):
            try:
                STATE.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
                temp = STATE.with_suffix(".tmp")
                temp.write_text(json.dumps(self.state))
                temp.replace(STATE)
            except OSError:
                self.error = "Não foi possível salvar as preferências"
        print(json.dumps(dict(data, error=self.error)), flush=True)
        return True


def update_lid(closed):
    # Only withdraw an internal panel if a real external output is already active.
    # Restore the user's monitor rules on reopening or unplugging the dock.
    if not os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        return
    marker = Path(os.environ["XDG_RUNTIME_DIR"]) / ("myarch-lid-" + os.environ["HYPRLAND_INSTANCE_SIGNATURE"])
    if not closed and not marker.exists():
        return
    try:
        outputs = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], timeout=2))
        internal = [m["name"] for m in outputs if re.fullmatch(r"(?:eDP|LVDS|DSI)-[0-9]+", m["name"])]
        external = any(m["name"].startswith(("DP-", "HDMI-", "DVI-", "VGA-")) and m["dpmsStatus"]
                       for m in outputs)
        if closed and external and len(internal) == 1:
            marker.touch()
            subprocess.run(["hyprctl", "eval", 'hl.monitor({output = "' + internal[0] + '", disabled = true})'],
                           stdout=subprocess.DEVNULL, check=True, timeout=3)
        elif marker.exists() and (not closed or not external):
            subprocess.run(["hyprctl", "reload"], stdout=subprocess.DEVNULL, check=True, timeout=3)
            marker.unlink(missing_ok=True)
    except (ValueError, KeyError, OSError, subprocess.SubprocessError):
        print("Monitor change unavailable", file=sys.stderr)


def resume_ready():
    return (read(CONFIG).get("hibernate") is True
            and "disk" in Path("/sys/power/state").read_text().split()
            and Path("/sys/power/resume").read_text().strip() != "0:0"
            and any("zram" not in row for row in Path("/proc/swaps").read_text().splitlines()[1:]))


def session_action(action):
    if action == "hibernate" and not resume_ready():
        notify("Hibernação indisponível · verifique a retomada")
        return 1
    if action not in ("lock", "suspend", "hibernate"):
        return 1
    # -f returns only once swaylock has acquired the Wayland lock.
    if subprocess.run(LOCK).returncode:
        notify("Não foi possível confirmar o bloqueio")
        return 1
    if action != "lock":
        result = subprocess.call(["systemctl", action])
        if result:
            notify("Operação de energia recusada")
        return result
    return 0


if __name__ == "__main__":
    os.umask(0o077)
    if len(sys.argv) > 1:
        sys.exit(session_action(sys.argv[1]))
    DBusGMainLoop(set_as_default=True)
    service = Service()
    service.refresh()
    GLib.MainLoop().run()
