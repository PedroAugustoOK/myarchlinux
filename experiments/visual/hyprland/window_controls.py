"""Choose the MyArch title button default for an unconfigured user."""

from gi.repository import Gio


SCHEMA = "org.gnome.desktop.wm.preferences"
KEY = "button-layout"


def apply_default():
    source = Gio.SettingsSchemaSource.get_default()
    schema = source.lookup(SCHEMA, True) if source else None
    if schema is None or not schema.has_key(KEY):
        return

    settings = Gio.Settings.new_full(schema, None, None)
    if (settings.get_user_value(KEY) is None and settings.get_string(KEY) == "appmenu:close"
            and settings.is_writable(KEY)):
        settings.set_string(KEY, ":")
        Gio.Settings.sync()


if __name__ == "__main__":
    apply_default()
