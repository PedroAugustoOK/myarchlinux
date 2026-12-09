# Omarchy theme investigation

Inspected the official Omarchy repository at
[`e828d50c00739abde15ceeb8d783971447ce324f`](https://github.com/omacom/omarchy/tree/e828d50c00739abde15ceeb8d783971447ce324f).
This is a functional reference for MyArch.

- Themes live in directories and usually define semantic colors in
  `colors.toml`. They can include backgrounds, a preview and optional
  application-specific files. User themes have their own configuration
  directory. [Theme format](https://github.com/omacom/omarchy/blob/e828d50c00739abde15ceeb8d783971447ce324f/docs/theming.md).
- Theme selection stages generated files, serializes changes with a lock
  and switches the active directory. The active theme and its background
  are recorded separately. The script remembers backgrounds per theme and
  performs separate updates for the shell, Hyprland, terminals and other
  applications. [Theme switcher](https://github.com/omacom/omarchy/blob/e828d50c00739abde15ceeb8d783971447ce324f/bin/omarchy-theme-set).
- A template generates Hyprland border colors. Foot gets generated colors
  for new terminals and a separate retint operation for running terminals.
  [Hyprland template](https://github.com/omacom/omarchy/blob/e828d50c00739abde15ceeb8d783971447ce324f/default/themed/hyprland.lua.tpl) ·
  [Foot integration](https://github.com/omacom/omarchy/blob/e828d50c00739abde15ceeb8d783971447ce324f/bin/omarchy-theme-set-foot).
- Imported theme sources receive special handling before activation. See
  the upstream documentation for the exact restrictions at that revision.

MyArch currently stores its six palettes in
[DesktopTheme.qml](../../../../experiments/visual/straight-bar/appearance/DesktopTheme.qml).
The shell persists the chosen palette and a wallpaper for each selected
theme in `desktop.ini`. The existing wallpaper becomes the current
theme's saved wallpaper when first switching. Applying a theme updates the
MyArch surfaces and Hyprland border colors. A MyArch Foot launcher applies
foreground, background and selection colors while retaining other Foot
configuration. The selected palette is restored on shell startup.

The current integration covers Foot launched by the MyArch Super+Enter
binding in a new session. Terminals already open and Foot launched directly
do not receive these overrides. GTK, browser and editor appearance and a
file-based user theme format remain future work.
