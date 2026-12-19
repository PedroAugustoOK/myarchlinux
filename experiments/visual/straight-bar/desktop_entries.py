"""Discover and activate graphical desktop entries in an explicit XDG catalog."""

import argparse
import json
import os
from pathlib import Path
import sys


def configure_profile(profile):
    if not profile.is_absolute():
        raise ValueError("The test profile must be an absolute directory")
    root = profile.resolve(strict=True)
    if not root.is_dir():
        raise ValueError("The test profile must be an absolute directory")

    roots = {}
    for variable, directory in (("XDG_DATA_HOME", "user"), ("XDG_DATA_DIRS", "system")):
        location = (root / directory).resolve(strict=True)
        if not location.is_dir() or not location.is_relative_to(root):
            raise ValueError(f"{directory} must be a directory inside the test profile")
        roots[variable] = location

    for variable, location in roots.items():
        os.environ[variable] = str(location)
    return tuple(roots.values())


def eligible(app, roots):
    if app is None or not app.should_show() or app.get_is_hidden():
        return False
    if roots is None:
        return True
    filename = Path(app.get_filename()).resolve()
    return any(filename.is_relative_to(root / "applications") for root in roots)


def catalog_entry(app, theme, gtk):
    entry = {"id": app.get_id(), "name": app.get_display_name()}
    icon = app.get_string("Icon")
    if icon:
        path = Path(icon)
        if path.is_absolute():
            entry["icon"] = path.as_uri()
        else:
            entry["icon"] = icon
            if theme is not None and theme.has_icon(icon):
                paintable = theme.lookup_icon(icon, None, 24, 2, gtk.TextDirection.NONE, gtk.IconLookupFlags(0))
                file = paintable.get_file()
                if file is not None and file.is_native():
                    entry["icon"] = file.get_uri()
    for key in ("GenericName", "Comment", "Keywords"):
        value = app.get_locale_string(key)
        if value:
            entry[key.lower()] = value.replace(";", " ")
    return entry


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--profile", type=Path, help="use the disposable profile")
    source.add_argument("--session", action="store_true", help="use the current XDG application catalog")
    parser.add_argument("action", choices=("list", "watch", "launch"))
    parser.add_argument("desktop_id", nargs="?")
    args = parser.parse_args()
    if (args.action == "launch") != bool(args.desktop_id):
        parser.error("launch requires a desktop ID, and list takes no ID")

    try:
        roots = configure_profile(args.profile) if args.profile else None
        import gi

        gi.require_version("GioUnix", "2.0")
        from gi.repository import Gio, GioUnix, GLib

        gtk = None
        if args.action != "launch":
            try:
                gi.require_version("Gtk", "4.0")
                from gi.repository import Gtk as gtk
            except (ImportError, ValueError):
                pass  # Quickshell can still resolve the original theme names.

        def entries():
            return [app for app in Gio.AppInfo.get_all()
                    if isinstance(app, GioUnix.DesktopAppInfo) and eligible(app, roots)]

        def publish():
            # Rebuild the lookup on catalog changes so an installed icon can
            # replace a previously missing one without restarting the shell.
            theme = gtk.IconTheme.new() if gtk is not None else None
            if theme is not None:
                if roots is not None:
                    theme.set_search_path([str(root / name) for name in ("icons", "pixmaps") for root in roots])
                theme.set_theme_name("Colloid")  # Match the launcher and shell IconTheme pragmas.
            apps = [catalog_entry(app, theme, gtk) for app in entries()]
            apps.sort(key=lambda app: (app["name"].casefold(), app["id"]))
            print(json.dumps(apps, ensure_ascii=False), flush=True)
            return False

        if args.action == "list":
            publish()
            return 0
        if args.action == "watch":
            monitor = Gio.AppInfoMonitor.get()
            pending = None

            def changed(*_):
                nonlocal pending
                if pending:
                    GLib.source_remove(pending)
                def update():
                    nonlocal pending
                    pending = None
                    return publish()
                pending = GLib.timeout_add(300, update)

            monitor.connect("changed", changed)
            publish()
            GLib.MainLoop().run()
            return 0

        app = next((app for app in entries() if app.get_id() == args.desktop_id), None)
        if app is None:
            raise ValueError("The desktop entry is unavailable in this profile")
        try:
            # The GUI outlives the helper and its Quickshell process pipes.
            flags = (GLib.SpawnFlags.SEARCH_PATH | GLib.SpawnFlags.STDOUT_TO_DEV_NULL
                     | GLib.SpawnFlags.STDERR_TO_DEV_NULL)
            started = app.launch_uris_as_manager([], None, flags, None, None, None, None)
            return 0 if started else 1
        except GLib.Error as error:
            raise ValueError(error.message) from error
    except (ImportError, OSError, ValueError) as error:
        print(f"Desktop entries: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
