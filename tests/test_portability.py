"""Test host discovery against synthetic trees without opening a device."""
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


check = load("portability", "tools/check-portability.py")
render = load("render_node", "experiments/visual/straight-bar/render_node.py")


class PortabilityTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)

    def write(self, path, content=""):
        file = self.root / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(content)
        return file

    def test_thinkpad_like_capabilities_without_private_identifiers(self):
        self.write("proc/cpuinfo", "vendor_id : AuthenticAMD")
        self.write("sys/module/thinkpad_acpi/uevent")
        self.write("sys/class/drm/card2/device/vendor", "0x1002")
        self.write("sys/class/drm/card2-eDP-2/status", "connected")
        self.write("sys/class/drm/card2-DP-1/status", "disconnected")
        self.write("sys/class/backlight/amdgpu_bl1/type", "raw")
        self.write("sys/class/leds/tpacpi::kbd_backlight/brightness")
        self.write("sys/class/power_supply/BAT0/type", "Battery")
        self.write("sys/class/power_supply/BAT0/serial_number", "private")
        self.write("sys/class/power_supply/BAT0/charge_control_start_threshold", "75")
        self.write("sys/class/power_supply/BAT0/charge_control_end_threshold", "80")
        self.write("sys/class/power_supply/private/type", "Battery")
        self.write("sys/class/power_supply/private/scope", "Device")
        report = check.hardware(self.root)
        self.assertTrue(report["thinkpad_acpi"])
        self.assertTrue(report["keyboard_backlight"])
        self.assertEqual(report["backlight_types"], ["raw"])
        self.assertEqual(report["connected_outputs"], ["eDP-2"])
        self.assertEqual(report["batteries"], [dict(start_attribute=True, end_attribute=True,
                                                   samsung_extension=False)])
        self.assertNotIn("private", json.dumps(report))
        gaps = check.package_gaps(report, {"intel-ucode", "mesa"})
        self.assertEqual(gaps["cpu"], ["amd-ucode"])
        self.assertEqual(gaps["amd_graphics"], ["linux-firmware-amdgpu"])
        self.assertEqual(gaps["optional_amd_vulkan"], ["vulkan-radeon"])
        self.assertFalse(check.package_gaps(report, {"vulkan-radeon"})["optional_amd_vulkan"])

    def test_optional_integrations_on_a_partially_restored_desktop(self):
        devices = check.hardware(self.root)
        installed = {pkg for group in check.BASELINE.values() for pkg in group.split()}
        self.assertFalse(any(check.package_gaps(devices, installed).values()))
        missing = {"omasnap", "tesseract-data-por", "nautilus", "playerctl",
                   "flatpak", "pyright", "ttf-dejavu"}
        gaps = check.package_gaps(devices, installed - missing)
        self.assertEqual({group: names for group, names in gaps.items() if names}, {
            "optional_capture": ["omasnap", "tesseract-data-por"],
            "optional_desktop": ["nautilus", "playerctl"],
            "optional_package_sources": ["flatpak"],
            "optional_editor": ["pyright"],
            "optional_lab_fonts": ["ttf-dejavu"],
        })

    def test_minimal_host_and_intel_cpu(self):
        report = check.hardware(self.root)
        self.assertFalse(report["batteries"])
        self.assertFalse(report["connected_outputs"])
        self.assertNotIn("cpu", check.package_gaps(report, set()))
        self.write("proc/cpuinfo", "vendor_id : GenuineIntel")
        gaps = check.package_gaps(check.hardware(self.root), set())
        self.assertEqual(gaps["cpu"], ["intel-ucode"])
        self.assertNotIn("amd_graphics", gaps)
        self.assertNotIn("optional_amd_vulkan", gaps)

    def test_unbound_amd_graphics_is_separate_from_cpu_vendor(self):
        self.write("proc/cpuinfo", "vendor_id : GenuineIntel")
        self.write("sys/bus/pci/devices/sample/class", "0x030000")
        self.write("sys/bus/pci/devices/sample/vendor", "0x1002")
        report = check.hardware(self.root)
        self.assertEqual(report["graphics_drivers"], [])
        gaps = check.package_gaps(report, set())
        self.assertEqual(gaps["cpu"], ["intel-ucode"])
        self.assertEqual(gaps["amd_graphics"], ["linux-firmware-amdgpu", "mesa"])

    def test_clean_desktop_integrations(self):
        devices = check.hardware(self.root)
        installed = {"hyprland", "quickshell", "dconf", "xdg-desktop-portal", "wl-clipboard"}
        gaps = check.package_gaps(devices, installed)
        self.assertIn("gsettings-desktop-schemas", gaps["desktop"])
        self.assertIn("xdg-desktop-portal-hyprland", gaps["optional_integration"])
        self.assertIn("cliphist", gaps["optional_integration"])
        self.assertNotIn("dconf", gaps["desktop"])
        installed.update({"gsettings-desktop-schemas", "xdg-desktop-portal-hyprland"})
        gaps = check.package_gaps(devices, installed)
        self.assertNotIn("gsettings-desktop-schemas", gaps["desktop"])
        self.assertNotIn("xdg-desktop-portal-hyprland", gaps["optional_integration"])

    def test_render_device_selection(self):
        node = self.write("renderD131")
        self.write("renderDinvalid")
        self.write("card1")
        with self.assertRaises(ValueError):
            render.select(directory=self.root)
        with patch.object(Path, "is_char_device", return_value=True), patch.object(render.os, "access") as access:
            access.return_value = False
            with self.assertRaises(ValueError):
                render.select(directory=self.root)
            access.return_value = True
            self.assertEqual(render.select(directory=self.root), node)
            other = self.write("renderD132")
            with self.assertRaisesRegex(ValueError, "--render-node"):
                render.select(directory=self.root)
            self.assertEqual(render.select(other, self.root), other)
            with self.assertRaises(ValueError):
                render.select(self.root / "card1", self.root)
            link = self.root / "renderD133"
            link.symlink_to(self.write("outside/renderD134"))
            with self.assertRaises(ValueError):
                render.select(link, self.root)
