# Open and save dialogs

Applications that request the desktop FileChooser portal use a shared GTK
dialog in the MyArch Hyprland session. The window floats and opens in the
center of the output's usable area, up to 800 × 560 logical pixels.
On smaller outputs it starts at up to 88% of the width and 82% of the
height, with additional room for bars and other reserved screen edges.
It can still be resized.
The dialog keeps the application's requested file name, filters, folders
and normal open, save and cancel actions.
On compact outputs the file list and sidebar can scroll inside the window.
The filename field can shrink without covering the dialog actions.
[FileChooser portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.FileChooser.html) ·
[Window rules](windows.md)

The file list, sidebar, input, selection and main button use the current
MyArch palette. Light and dark mode update in an open chooser too.
The file list uses a chooser-specific Colloid overlay that makes small
monochrome folder outlines follow the palette foreground. It inherits
the regular MyArch folder theme and preserves symbolic icons and previews.
The current breadcrumb and selected sidebar location use accent marks,
and the column headers use the sidebar surface color.
The GTK service's native light or dark variant covers controls without
an explicit MyArch color. Personal GTK CSS retains its higher priority.
Applications that draw their own file dialog use their toolkit's appearance.
[Theme system](../../visual/straight-bar/themes/theme-system.md)

## Integration and recovery

The [GTK module](../../../experiments/visual/straight-bar/file-chooser/portal-theme.c)
is loaded only by the `xdg-desktop-portal-gtk` user service through the
project [drop-in](../../../experiments/visual/straight-bar/file-chooser/60-myarch-file-chooser.conf).
It tags portal file chooser windows with `myarch-file-chooser` for Hyprland.
It also puts the chooser content in a scrollable viewport and lets the
header's filename field shrink independently of its preferred width.
The theme publisher updates `myarchlinux/file-chooser/colors.css` under
the user's XDG cache directory. The module watches that directory and
replaces the provider when the file is published.
The chooser overlay uses the [licensed Colloid folder generator](../../visual/straight-bar/themes/nautilus.md#folder-colors)
and is selected only in the chooser's CSS. If compatible outlined artwork
is unavailable, GTK uses its regular icon theme.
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
