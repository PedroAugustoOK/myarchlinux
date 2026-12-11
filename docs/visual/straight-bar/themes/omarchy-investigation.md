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

MyArch now stores its six built-in palettes as validated declarative data in
[themes.json](../../../../experiments/visual/straight-bar/appearance/themes.json),
with generated QML and an optional validated user catalog. The
[theme system guide](theme-system.md) documents persistence, application,
recovery and compatibility with the previous four-color data file. The
[historical system review](system-review-2026-12-11.md) records the original
implementation and the partial-application failure that prompted the update.

The [Nautilus integration](nautilus.md) changes colors in an already-open
process, subject to personal GTK CSS priority. Foot gets a generated include
and OSC updates, while Neovim uses semantic colors when available. The GNOME
dark preference is advisory to supporting applications. A validated minimal
palette is optionally shared with the separate greeter account; it does not
read private home files.

Browser-specific palette integration remains unverified. The Chromium
[BrowserThemeColor policy](https://chromium.googlesource.com/chromium/src/+/main/components/policy/resources/templates/policy_definitions/Miscellaneous/BrowserThemeColor.yaml)
prevents the user changing the managed browser theme, so no policy or browser
profile is silently changed. GTK and Qt applications have different supported
appearance interfaces and may not follow every MyArch color.
