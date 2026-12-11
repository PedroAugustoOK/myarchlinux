"""Update the Nautilus display palette when MyArch publishes a theme."""

import os
from pathlib import Path

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Nautilus", "4.1")
from gi.repository import Gdk, Gio, GLib, GObject, Gtk, Nautilus


class MyArchPalette(GObject.GObject, Nautilus.MenuProvider):
    """A Nautilus-only provider; it adds no context menu items."""

    def __init__(self):
        super().__init__()
        cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
        self.directory = cache / "myarchlinux/nautilus"
        self.path = self.directory / "colors.css"
        self.display = Gdk.Display.get_default()
        self.provider = None
        self.monitor = None
        try:
            self.directory.mkdir(parents=True, exist_ok=True)
            self.monitor = Gio.File.new_for_path(str(self.directory)).monitor_directory(
                Gio.FileMonitorFlags.WATCH_MOVES, None)
            self.monitor.connect("changed", self.on_changed)
            self.reload_palette()
        except (OSError, GLib.Error) as error:
            print(f"MyArch Nautilus palette monitor: {error}", flush=True)

    def reload_palette(self):
        if not self.display:
            return
        if not self.path.is_file():
            if self.provider:
                Gtk.StyleContext.remove_provider_for_display(self.display, self.provider)
                self.provider = None
            return
        try:
            css = self.path.read_bytes()
            provider = Gtk.CssProvider()
            errors = []
            provider.connect("parsing-error", lambda _provider, _section, error: errors.append(error.message))
            provider.load_from_data(css)
            if errors:
                print("MyArch Nautilus palette: " + "; ".join(errors), flush=True)
                return
            # User GTK styles must retain their documented precedence.
            Gtk.StyleContext.add_provider_for_display(self.display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
            if self.provider:
                Gtk.StyleContext.remove_provider_for_display(self.display, self.provider)
            self.provider = provider
        except (OSError, GLib.Error) as error:
            print(f"MyArch Nautilus palette: {error}", flush=True)

    def on_changed(self, _monitor, file, other, event):
        if event not in (Gio.FileMonitorEvent.CHANGES_DONE_HINT, Gio.FileMonitorEvent.CREATED,
                         Gio.FileMonitorEvent.MOVED_IN, Gio.FileMonitorEvent.MOVED_OUT,
                         Gio.FileMonitorEvent.DELETED, Gio.FileMonitorEvent.RENAMED):
            return
        if any(entry and entry.get_path() == str(self.path) for entry in (file, other)):
            self.reload_palette()

    def get_file_items(self, _files):
        return []

    def get_background_items(self, _folder):
        return []
