# Nautilus and live MyArch colors

The notebook uses official Arch `nautilus` 51.2-1 and `nautilus-python`
4.2.0-1, with GTK 4.24.2 and libadwaita 1.10.0. `Super+E` opens Nautilus,
`inode/directory` resolves to its desktop entry, and the GNOME icon theme is
Colloid. The package dependency closure includes GVfs, UDisks and Localsearch;
the Arch `xdg-user-dirs` package also installs its normal user-session target
link. These are package dependencies or package defaults, not MyArch services.

For comparison, Omarchy's [GNOME theme helper at the inspected revision](https://github.com/omacom/omarchy/blob/e828d50c00739abde15ceeb8d783971447ce324f/bin/omarchy-theme-set-gnome)
sets Adwaita light/dark mode and Adwaita icons. Those settings do not provide
the full MyArch palette to Nautilus. Libadwaita documents its
[CSS color variables](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/main/css-variables.html).

The project-owned [theme helper](../../../../experiments/visual/straight-bar/apply_theme.py)
atomically publishes the selected palette to `$XDG_CACHE_HOME/myarchlinux/nautilus/colors.css`
(or `~/.cache/myarchlinux/nautilus/colors.css`). The project-owned
[Nautilus Python extension](../../../../experiments/visual/straight-bar/nautilus_theme.py)
monitors that directory and replaces a Nautilus-only CSS provider as soon as a
new file arrives. It keeps the previous provider if the replacement fails to
parse. It adds no menu item and leaves the user's GTK 3 and GTK 4 configuration
files alone. It is loaded when Nautilus starts; subsequent theme changes do not
restart the process or its windows. Colors cover the main view, header,
sidebar, dialogs, popovers, cards and accent; icon artwork remains Colloid.

The notebook's user extension is a symlink at
`~/.local/share/nautilus-python/extensions/myarch_theme.py` to the installed
project source in `/usr/local/share/myarchlinux/experiments/visual/straight-bar/`.
The installed shell calls the updated helper when applying a theme. The current
palette was published before Nautilus was opened, and the live window was
visually checked. No real theme change was forced on the owner's desktop.

## Verification

The straight-bar suite passed 18 Python tests and 48 Qt cases. The private
`tests/wayland/nautilus_live_theme.py --labwc-root PATH_TO_EXTRACTED_LABWC`
test launches a real Nautilus in a separate D-Bus and nested Wayland session,
then uses the actual theme helper to switch palettes three times. It compares
the rendered colors and verifies the process and window remain unchanged. It
also confirms an invalid replacement leaves the previous palette visible.
Observed end-to-end times in the final run were 0.220–0.282 seconds, including helper
execution, screenshot and image analysis; this is an observation, not a
zero-latency guarantee. A DRM render node and isolated Labwc tree are required.
The owner can review the running window and switch themes in the actual session.

## Recovery

The previous installed `apply_theme.py` and `hyprland.lua` were saved in the
root-owned `/tmp/myarch-nautilus-backup.lYRZpQ` until reboot or cleanup; the
prior tracked sources are in `820b679`. Restore them to their respective
installed directories if reverting the integration; Hyprland may reload its
configuration when its file changes and restore the configured output scale.
Remove only the MyArch
extension symlink to stop loading it in future Nautilus processes. The prior
GNOME icon setting was `Adwaita`, and the previous effective directory handler
was `kitty-open.desktop`; restore those settings explicitly if desired. A
running Nautilus process retains its loaded provider until it exits. Preserve
other existing GTK, MIME and extension configuration when reverting.
