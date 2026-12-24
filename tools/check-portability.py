#!/usr/bin/env python3
"""Read-only Arch handoff inventory. No session bus, root or network required."""
import json
import os
from pathlib import Path
import re
import subprocess

BASELINE = {
    "base": "linux linux-firmware git openssh networkmanager wpa_supplicant",
    "desktop": "hyprland quickshell foot xdg-terminal-exec qt6-declarative qt6-wayland qt6-multimedia "
               "python-gobject python-dbus gsettings-desktop-schemas dconf "
               "ttf-ibm-plex ttf-nerd-fonts-symbols-mono noto-fonts-emoji",
    "devices": "bluez bluez-utils pipewire wireplumber pipewire-alsa pipewire-pulse upower",
    "lock": "swaylock swayidle",
    "optional_integration": "xdg-desktop-portal-hyprland wl-clipboard cliphist libnotify "
                            "imagemagick grim slurp qt6-multimedia-ffmpeg",
    "optional_backlight": "brightnessctl",
    "optional_login": "greetd cage",
    "optional_capture": "omasnap gpu-screen-recorder hyprpicker tesseract "
                        "tesseract-data-por tesseract-data-eng xdg-user-dirs",
    "optional_desktop": "nautilus nautilus-python playerctl fastfetch omaview btop "
                        "kimageformats qt6-imageformats",
    "optional_package_sources": "yay flatpak",
    "optional_editor": "neovim ripgrep fd fzf unzip shfmt ttf-jetbrains-mono-nerd "
                       "tree-sitter-cli lua-language-server "
                       "stylua pyright ruff python-debugpy vscode-json-languageserver "
                       "yaml-language-server",
    "optional_lab_fonts": "noto-fonts ttf-dejavu",
}


def read(path):
    try:
        return path.read_text(errors="replace").strip()
    except OSError:
        return ""


def hardware(root):
    classes = root / "sys/class"
    cpu = re.search(r"^vendor_id\s*:\s*(\w+)", read(root / "proc/cpuinfo"), re.M)
    vendor = {"AuthenticAMD": "AMD", "GenuineIntel": "Intel"}.get(cpu[1] if cpu else "", "other/unknown")
    drm = classes / "drm"
    cards = [p for p in drm.glob("card*") if re.fullmatch(r"card[0-9]+", p.name)]
    drivers = {p.joinpath("device/driver").resolve().name for p in cards
               if (p / "device/driver").is_symlink()}
    # A missing kernel driver can leave PCI graphics without any DRM card.
    displays = [p for p in (root / "sys/bus/pci/devices").glob("*")
                if read(p / "class").startswith("0x03")]
    batteries = []
    for supply in sorted((classes / "power_supply").glob("*")):
        if (read(supply / "type") != "Battery" or read(supply / "scope") == "Device"
                or read(supply / "present") == "0"):
            continue
        batteries.append({
            "start_attribute": (supply / "charge_control_start_threshold").exists(),
            "end_attribute": (supply / "charge_control_end_threshold").exists(),
            "samsung_extension": (supply / "extensions/samsung-galaxybook").is_symlink(),
        })
    return {
        "cpu": vendor,
        "graphics_drivers": sorted(drivers),
        "amd_graphics": "amdgpu" in drivers or any(read(p / "device/vendor") == "0x1002" for p in cards)
                        or any(read(p / "vendor") == "0x1002" for p in displays),
        "accessible_render_nodes": sorted(p.name for p in (root / "dev/dri").glob("renderD*")
                                          if re.fullmatch(r"renderD[0-9]+", p.name) and not p.is_symlink()
                                          and p.is_char_device() and os.access(p, os.R_OK | os.W_OK)),
        "connected_outputs": sorted(p.parent.name.split("-", 1)[1] for p in drm.glob("card*-*/status")
                                    if read(p) == "connected"),
        "backlight_types": sorted(read(p) for p in (classes / "backlight").glob("*/type")),
        "keyboard_backlight": any((classes / "leds").glob("*:kbd_backlight")),
        "wifi_radios": len(list((classes / "ieee80211").glob("phy*"))),
        "bluetooth_controllers": len(list((classes / "bluetooth").glob("hci[0-9]*"))),
        "sound_cards": len(list((classes / "sound").glob("card[0-9]*"))),
        "batteries": batteries,
        "thinkpad_acpi": (root / "sys/module/thinkpad_acpi").is_dir(),
    }


def package_gaps(devices, installed):
    groups = dict(BASELINE)
    if devices["cpu"] in ("Intel", "AMD"):
        groups["cpu"] = devices["cpu"].lower() + "-ucode"
    if devices["amd_graphics"]:
        groups["amd_graphics"] = "linux-firmware-amdgpu mesa"
        groups["optional_amd_vulkan"] = "vulkan-radeon"
    return {group: sorted(set(names.split()) - installed) for group, names in groups.items()}


def main():
    devices = hardware(Path("/"))
    report = {"hardware": devices}
    try:
        inventory = subprocess.check_output(["/usr/bin/pacman", "-Qq"], text=True,
                                            stderr=subprocess.DEVNULL, timeout=10)
        installed = set(inventory.splitlines())
        report["missing_from_reference"] = package_gaps(devices, installed)
        report["profile_packages"] = sorted(installed & {"tuned-ppd", "power-profiles-daemon"})
    except (OSError, subprocess.SubprocessError):
        report["missing_from_reference"] = None
    config = Path(os.getenv("XDG_CONFIG_HOME") or Path.home() / ".config")
    state = Path(os.getenv("XDG_STATE_HOME") or Path.home() / ".local/state")
    report["review_existing_files"] = {
        "monitor_override": (config / "hypr/monitors.lua").is_file(),
        "input_override": (config / "hypr/input.lua").is_file(),
        "power_state": (state / "myarchlinux/power.json").is_file(),
        "greetd_config": Path("/etc/greetd/config.toml").is_file(),
    }
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
