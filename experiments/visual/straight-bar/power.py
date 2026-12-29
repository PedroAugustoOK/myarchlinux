#!/usr/bin/python3
"""MyArch session power adapter. Restore only confirmed charge preferences."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

UP = "org.freedesktop.UPower"
PP = "net.hadess.PowerProfiles"
LOGIN = "org.freedesktop.login1"
SAVER = "org.freedesktop.ScreenSaver"
SUPPLIES = Path("/sys/class/power_supply")
CHARGE_HELPER = Path("/usr/local/libexec/myarch-charge")
CHARGE_POLICY = Path("/usr/share/polkit-1/actions/org.myarchlinux.charge.policy")
KNOWN = ("power-saver", "balanced", "performance")
IDLE_DEFAULTS = {"saver": 150, "lock": 300, "off": 600, "lockedHibernate": 1800,
                 "motion": True, "battery": True}
STATE = Path(os.getenv("XDG_STATE_HOME") or Path.home()/".local/state") / "myarchlinux/power.json"
CONFIG = Path(os.getenv("XDG_CONFIG_HOME") or Path.home()/".config") / "myarchlinux/idle.json"


def read(path):
    try:
        data = json.loads(path.read_text())
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def idle_settings(config):
    result = {}
    for key, default in IDLE_DEFAULTS.items():
        value = config.get(key, default)
        valid = type(value) is type(default) and (type(value) is bool or 0 <= value <= 86400)
        result[key] = value if valid else default
    # An old custom lock deadline always takes priority over newer stages.
    if result["lock"] and result["saver"] >= result["lock"]:
        result["saver"] = 0
    if result["off"] <= max(result["saver"], result["lock"]):
        result["off"] = 0
    return result


def change_idle(action):
    match = re.fullmatch(r"idle:(saver|lock|off|lockedHibernate|motion|battery):([0-9]{1,5})", action)
    if not match or CONFIG.is_symlink():
        raise ValueError()
    key, value = match[1], int(match[2])
    if type(IDLE_DEFAULTS[key]) is bool:
        if value > 1:
            raise ValueError()
        value = bool(value)
    config = json.loads(CONFIG.read_text()) if CONFIG.exists() else {}
    if not isinstance(config, dict):
        raise ValueError()
    settings = idle_settings(config)
    settings[key] = value
    if idle_settings(settings) != settings:
        raise ValueError()
    config.update(settings)
    CONFIG.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=CONFIG.parent) as directory:
        path = Path(directory) / CONFIG.name
        path.write_text(json.dumps(config, indent=2) + "\n")
        path.replace(CONFIG)


def lock_command():
    theme = read(CONFIG.with_name("theme-colors.json"))
    colors = theme.get("colors")
    if not isinstance(colors, dict):
        colors = {}
    light = theme.get("mode") == "light"

    def shade(key, fallback, factor=1, base=0):
        value = colors.get(key)
        if not isinstance(value, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", value):
            return fallback
        return "".join(f"{round(base + factor * int(value[i:i+2], 16)):02x}" for i in (1, 3, 5))

    background = shade("foreground", "0b0e0c", .25) if light else shade("frame", "0b0e0c", .5)
    ink = shade("frame" if light else "foreground", "dce6d8")
    accent = shade("accent", "91b77d", .6 if light else 1, 102 if light else 0)
    warning = shade("warning", "edc980", .6 if light else 1, 102 if light else 0)
    error = shade("error", "ee8787", .6 if light else 1, 102 if light else 0)
    args = ["swaylock", "-f", "-e", "-k", "-c", background, "--font", "IBM Plex Mono",
            "--indicator-idle-visible", "--indicator-radius", "58", "--indicator-thickness", "4",
            "--line-uses-inside", "--key-hl-color", ink, "--bs-hl-color", warning,
            "--separator-color", background, "--layout-bg-color", background,
            "--layout-border-color", background, "--layout-text-color", ink]
    for suffix, ring in (("", accent), ("-ver", ink), ("-clear", accent),
                         ("-caps-lock", warning), ("-wrong", error)):
        args.extend([f"--inside{suffix}-color", background, f"--ring{suffix}-color", ring,
                     f"--text{suffix}-color", ink])
    return args


def session_locked():
    try:
        return json.loads(subprocess.check_output(["hyprctl", "-j", "locked"], timeout=2))["locked"] is True
    except (OSError, subprocess.SubprocessError, ValueError, KeyError, TypeError):
        return False


def display_power(action):
    if action == "display-off" and idle_settings(read(CONFIG))["lock"] and not session_locked():
        return 1
    mode = "disable" if action == "display-off" else "enable"
    command = 'hl.dsp.dpms({action = "' + mode + '"})'
    return 0 if subprocess.check_output(["hyprctl", "dispatch", command], timeout=3).strip() == b"ok" else 1


def properties(obj, interface):
    return obj.GetAll(interface, dbus_interface=dbus.PROPERTIES_IFACE, timeout=3)


def adjustable_threshold(native):
    """Recognize documented interfaces without writing a test value."""
    if not re.fullmatch(r"BAT[0-9]+", native):
        return None
    supply = SUPPLIES / native
    if not ((supply / "extensions/samsung-galaxybook").is_symlink()
            and os.access(CHARGE_HELPER, os.X_OK) and CHARGE_POLICY.is_file()
            and os.access("/usr/bin/pkexec", os.X_OK)):
        return None
    try:
        end = int((supply / "charge_control_end_threshold").read_text())
        return end if 30 <= end <= 100 else None
    except (OSError, ValueError):
        return None


def set_threshold(native, target):
    if type(target) is not int or not 30 <= target <= 100:
        raise ValueError("Invalid charge limit")
    subprocess.run(["/usr/bin/pkexec", "--disable-internal-agent", str(CHARGE_HELPER), native, str(target)],
                   stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, timeout=5, check=True)
    if adjustable_threshold(native) != target:
        raise ValueError("Charge limit not confirmed")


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
    native = str(item.get("NativePath", ""))
    end = adjustable_threshold(native) if obj else None
    if end is not None:
        result.update(chargeDevice=native, chargeMinimum=30, limit=end < 100, end=end)
    elif obj and item.get("ChargeThresholdSupported"):
        result["upowerSlot"] = native if re.fullmatch(r"BAT[0-9]+", native) else "system"
        result["limit"] = bool(item["ChargeThresholdEnabled"])
        end = int(item.get("ChargeEndThreshold", 0))
        if 0 < end <= 100:
            result["end"] = end
    if "end" in result:
        # Some firmware keeps reporting Charging at zero rate on AC.
        result["atLimit"] = (result["limit"] and source == "ac" and end < 100
                             and item["Percentage"] >= end and item["EnergyRate"] == 0
                             and item["State"] in (1, 4, 5))
    return result, obj


def notify(message):
    subprocess.Popen(["notify-send", "-u", "critical", "MyArch", message],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def charge_control(data):
    if "chargeDevice" in data:
        return "samsung:" + data["chargeDevice"]
    if "upowerSlot" in data:
        return "upower:" + data["upowerSlot"]
    return None


def charging_once(state, data):
    # An unscoped legacy flag must never start a write on another controller.
    control = charge_control(data)
    return control is not None and state.get("once") == control


def automatic(state, data):
    """Derive transitions without inferring the power source from charge rate."""
    low = data.get("state") == 2 and data.get("percent", 100) <= 10
    alert = low and not state.get("low")
    if low or data.get("state") in (1, 4) or data.get("percent", 0) > 12:
        state["low"] = low
    restore = charging_once(state, data) and (data.get("source") == "battery"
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
        self.charge_device = None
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

    def percentage(self, data, action, restore):
        native = data["chargeDevice"]
        initial = self.charge_device != native
        self.charge_device = native
        preferences = self.state.get("charge")
        if not isinstance(preferences, dict):
            preferences = {}
        saved = preferences.get(native)
        if type(saved) is not int or not 30 <= saved <= 100:
            saved = None
        if action.startswith("charge:"):
            target = int(action.removeprefix("charge:"))
        elif action == "once":
            if not data["limit"] or data["source"] != "ac" or data["percent"] >= 100:
                raise ValueError()
            saved, target = data["end"], 100
        elif restore or action == "limit":
            resume = saved if saved and saved < 100 else 80
            target = resume if restore or not data["limit"] else 100
        elif initial and saved is not None:
            target = 100 if charging_once(self.state, data) else saved
        else:
            return
        if target != data["end"]:
            set_threshold(native, target)
            confirmed, _ = battery(self.bus)
            if confirmed.get("chargeDevice") != native or confirmed.get("end") != target:
                raise ValueError()
            data.update(confirmed)
        if action == "once" or action.startswith("charge:") or action == "limit":
            preferences[native] = saved if action == "once" else target
            self.state["charge"] = preferences
        if restore or action in ("limit", "once") or action.startswith("charge:"):
            self.state["once"] = charge_control(data) if action == "once" else False

    def refresh(self, action=""):
        self.error = ""
        before = json.dumps(self.state)
        if action.startswith("idle:"):
            try:
                change_idle(action)
            except (OSError, ValueError):
                self.error = "Não foi possível salvar a proteção de tela"
        data = dict(awake=bool(self.state.get("awake")), inhibited=bool(self.inhibitors and self.inhibitors.clients))
        data.update(idle_settings(read(CONFIG)))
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
            data["suspend"] = self.login.CanSuspend(timeout=2) in ("yes", "challenge") and bool(shutil.which("swaylock"))
        except (OSError, dbus.DBusException):
            data["suspend"] = False
        data["hibernateReason"] = hibernate_reason(self.login)
        data["hibernate"] = not data["hibernateReason"]
        data["locked"] = bool(data["hibernate"] and data["lockedHibernate"] and session_locked())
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
            if "chargeDevice" in data:
                self.percentage(data, action, restore)
            elif action.startswith("charge:"):
                raise ValueError()
            elif "limit" in data and (restore or action in ("limit", "once")):
                if action == "once" and data["percent"] == 100:
                    raise ValueError()
                if action == "once" and (not data["limit"] or data["source"] != "ac"):
                    raise ValueError()
                enable = bool(restore or (action == "limit" and not data["limit"]))
                device.EnableChargeThreshold(enable, dbus_interface=UP + ".Device", timeout=5)
                confirmed, _ = battery(self.bus)
                if confirmed.get("limit") != enable or charge_control(confirmed) != charge_control(data):
                    raise ValueError()
                data.update(confirmed)
                self.state["once"] = charge_control(data) if action == "once" else False
        except (dbus.DBusException, KeyError, ValueError, OSError, subprocess.SubprocessError):
            self.error = self.error or "Confira a bateria e a permissão de carga"
        data["once"] = charging_once(self.state, data)
        try:
            obj = self.bus.get_object(PP, "/net/hadess/PowerProfiles")
            props = properties(obj, PP)
            data["profiles"] = [p["Profile"] for p in props["Profiles"] if p["Profile"] in KNOWN]
            data["profile"] = props["ActiveProfile"]
            if "source" in data:
                desired = action if action in KNOWN else None
                if desired and desired not in data["profiles"]:
                    raise ValueError()
                if not desired and self.previous != data["source"]:
                    # A replacement profile provider may expose a smaller set.
                    desired = self.state.get(data["source"])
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
    """Require early resume and a matching kind of active swap. Logind checks the mapping."""
    try:
        args = Path("/proc/cmdline").read_text().split()
        device = Path("/sys/power/resume").read_text().strip()
        offset = int(Path("/sys/power/resume_offset").read_text())
        if ("noresume" in args or "disk" not in Path("/sys/power/state").read_text().split()
                or not re.fullmatch(r"[0-9]+:[0-9]+", device) or device == "0:0"
                or not any(arg.startswith("resume=") for arg in args)):
            return False
        for line in Path("/proc/swaps").read_text().splitlines()[1:]:
            name, kind, size, used, _ = line.split()
            if name.startswith("/dev/zram") or int(size) <= int(used):
                continue
            if kind == "file" and offset > 0 and f"resume_offset={offset}" in args:
                return True
            if kind == "partition" and offset == 0:
                number = os.stat(name).st_rdev
                if device == f"{os.major(number)}:{os.minor(number)}":
                    return True
    except (OSError, ValueError):
        pass
    return False


def hibernate_reason(login=None):
    if read(CONFIG).get("hibernate") is not True:
        return "Hibernação indisponível · configure a retomada em disco"
    if not resume_ready():
        return "Retomada indisponível · verifique a inicialização e a swap"
    if not Path("/usr/lib/modules", os.uname().release, "vmlinuz").is_file():
        return "Kernel atualizado · reinicie antes de hibernar"
    if not shutil.which("swaylock"):
        return "Bloqueio de tela indisponível"
    try:
        if login is None:
            obj = dbus.SystemBus().get_object(LOGIN, "/org/freedesktop/login1")
            login = dbus.Interface(obj, LOGIN + ".Manager")
        if login.CanHibernate(timeout=2) == "yes":
            return ""
    except dbus.DBusException:
        pass
    return "Hibernação indisponível no momento · verifique o logind"


def session_action(action):
    if action in ("display-off", "display-on"):
        return display_power(action)
    automatic = action == "hibernate-idle"
    if automatic:
        if not idle_settings(read(CONFIG))["lockedHibernate"] or read(STATE).get("awake"):
            return 1
        action = "hibernate"
    if action == "hibernate":
        reason = hibernate_reason()
        if reason:
            notify(reason)
            return 1
    if action not in ("lock", "suspend", "hibernate"):
        return 1
    # -f returns only once swaylock has acquired the Wayland lock.
    if not automatic and not session_locked() and subprocess.run(lock_command()).returncode:
        notify("Não foi possível confirmar o bloqueio")
        return 1
    if action != "lock":
        command = ["systemctl", action]
        if action == "hibernate":
            if not session_locked():
                return 1
            command = ["systemctl", "--no-ask-password", "--check-inhibitors=yes", action]
        result = subprocess.call(command)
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
