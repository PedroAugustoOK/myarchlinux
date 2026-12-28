# Open and save dialogs

Applications that request the desktop FileChooser portal use a shared GTK
dialog in the MyArch Hyprland session. The window floats and opens in the
center of the output, up to 800 × 560 logical pixels. On smaller outputs it
uses up to 88% of the width and 82% of the height. It can still be resized.
The dialog keeps the application's requested file name, filters, folders
and normal open, save and cancel actions.
[FileChooser portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.FileChooser.html) ·
[Window rules](windows.md)

The file list, sidebar, input, selection and main button use the current
MyArch palette. Light and dark mode update in an open chooser too.
The GTK service's native light or dark variant covers controls without
an explicit MyArch color. Personal GTK CSS retains its higher priority.
Applications that draw their own file dialog use their toolkit's appearance.
[Theme system](../../visual/straight-bar/themes/theme-system.md)

## Integration and recovery

The [GTK module](../../../experiments/visual/straight-bar/file-chooser/portal-theme.c)
is loaded only by the `xdg-desktop-portal-gtk` user service through the
project [drop-in](../../../experiments/visual/straight-bar/file-chooser/60-myarch-file-chooser.conf).
It tags portal file chooser windows with `myarch-file-chooser` for Hyprland.
The theme publisher updates `myarchlinux/file-chooser/colors.css` under
the user's XDG cache directory. The module watches that directory and
replaces the provider when the file is published.
[GTK module loading](https://docs.gtk.org/gtk3/running.html) ·
[CSS providers](https://docs.gtk.org/gtk3/class.CssProvider.html)

Build the module from the checkout on Arch with the compiler, pkg-config
and GTK 3 headers.

```sh
cc -shared -fPIC -O2 -Wall -Wextra -Wno-unused-parameter -Werror \
  -Wl,--as-needed,-z,defs -o libmyarch-file-chooser.so \
  experiments/visual/straight-bar/file-chooser/portal-theme.c \
  $(pkg-config --cflags --libs gtk+-3.0 gmodule-2.0)
```

The drop-in points to the module under the installed
`straight-bar/file-chooser/` directory. Reload the user units and restart
only `xdg-desktop-portal-gtk.service` after installation or rollback with
the file dialogs closed. Subsequent theme changes use the running service.
The [active round](../current-task.md) records the deployed file checksums
and rollback snapshot.
