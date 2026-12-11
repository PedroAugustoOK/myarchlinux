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

The theme helper writes a Foot color include and creates the user's
Foot configuration with that include when no configuration exists. It
preserves an existing Foot configuration. The standalone MyArch Foot launcher
can supply colors as overrides; Super+Enter now resolves the user's default
terminal through `xdg-terminal-exec`. Open Foot terminals receive foreground,
background and cursor colors through OSC sequences when their PTYs are
available to the current user. Other ANSI colors remain Foot defaults.

All current MyArch palettes are dark. The helper sets the supported GNOME
dark preference. The GTK portal backend supplies the standard desktop
appearance setting to applications. On the notebook, the portal reports
`prefer-dark`. Apps choose whether to follow it.

The [Nautilus integration](nautilus.md) now updates its GTK 4/libadwaita
colors in an already-open process. The inspected Omarchy GNOME helper sets
the light/dark preference, Adwaita theme and Adwaita icons; it does not pass
the complete palette to Nautilus. The MyArch extension and palette writer
are project-owned and do not modify the user's GTK stylesheets.

The [Neovim integration](../../../project/neovim.md) reads the active palette
and updates running editor instances. Browser palette-specific integration and a
file-based user theme format remain future work. GTK 4/libadwaita and Chromium have
distinct mechanisms and application-specific behavior. A browser management
policy changes user-facing browser controls and requires separate validation.
[Portal appearance](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.Settings.html) ·
[libadwaita appearance](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/1-latest/styles-and-appearance.html) ·
[Chromium theme policy](https://chromium.googlesource.com/chromium/src/+/376fc41e87a058f7a7b300b0ec3a4982b4ec0960/components/policy/resources/templates/policy_definitions/Miscellaneous/BrowserThemeColor.yaml).
