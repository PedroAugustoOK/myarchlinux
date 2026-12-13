# Nautilus and live MyArch colors

The notebook uses official Arch `nautilus` 51.2-1 and `nautilus-python`
4.2.0-1, with GTK 4.24.2 and libadwaita 1.10.0. `Super+Shift+F` opens the
selected file manager, currently Nautilus,
`inode/directory` resolves to its desktop entry. Folder-color variants inherit
all other icons from the base `Colloid` icon theme. The package dependency
closure includes GVfs, UDisks and Localsearch;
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
files alone. Its provider now uses application priority so user GTK CSS retains
its normal higher priority. An already-running process with the old extension
must be closed and reopened once to load this revised priority. It is loaded when Nautilus starts; subsequent theme changes do not
restart the process or its windows. Colors cover the main view, header,
sidebar, dialogs, popovers, cards and accent.

## Folder colors

MyArch generates a folder-only icon theme from the locally installed Colloid
artwork using the active palette's accent. Lula, Oráculo and Veredas therefore
use red, blue and green folders respectively, with the accent of their selected
light or dark variant. Ordinary application, action, device and other icons
continue to resolve through `Colloid`. The original small monochrome folder
drawings and symbolic icons remain unchanged where the base has no color to
replace. The Quickshell launcher retains its explicit Colloid icon theme.

Generated names include the accent and a fingerprint of the source artwork.
Each directory contains only the folder override, an icon-theme index inheriting
`Colloid`, the installed Colloid GPLv3 license and a modification notice. The
source installation and any existing icon directories are never overwritten.
If Colloid or its compatible artwork/license is missing, MyArch keeps the base
Colloid when available or leaves the current icon setting untouched; the
theme status reports folder icons unavailable. Existing generated variants are
retained, including after a failed theme application. Compare and review their
consumers before removing them.

The following table records the earlier full-theme variants as history. Those
variants are not selected: comparison with the installed base found differences
outside folder icons.

| MyArch theme | Colloid variant | Folder base color |
| --- | --- | --- |
| Lavender | `MyArch-Colloid-Purple-Catppuccin` | `#ca9ee6` |
| Amethyst | `MyArch-Colloid-Purple-Dracula` | `#bd93f9` |
| Aurora | `MyArch-Colloid-Teal-Everforest` | `#83c092` |
| Sand | `MyArch-Colloid-Yellow-Nord` | `#eac985` |
| Slate | `Colloid` | Default blue |
| Coral | `MyArch-Colloid-Pink-Catppuccin` | `#f4b8e4` |

The theme helper sets the GNOME icon theme for the session, so other GTK
applications that follow this setting can also display the matching folders.
Legacy icon metadata does not select an old full variant.

The five additional variants were generated in an isolated staging directory
from [Colloid source at `ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a`](https://github.com/vinceliuice/Colloid-icon-theme/tree/ceac6608ecd0e40025cbc2ebbd32bf0e0f4ebc6a)
with its installer, then copied as new user icon directories without replacing
the existing Colloid installation. Each variant has a standard, Light and
Dark directory with required relative symlinks; together they occupy about
446 MiB. Every directory carries the upstream GPLv3 license and a MyArch
provenance notice. The generated color variants replace the source folder
color using the upstream installer; no external icon assets are stored in this
repository. Preserve all three directories together if moving a variant.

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

The earlier folder-color test used full variants and a private dconf service.
It compared
rendered Lavender and Aurora folder pixels while retaining the same process and
window across three theme changes; screenshots and image analysis were included
in the observed 0.831–0.848-second test times. The existing live Nautilus window
also showed the Lavender folder color after deployment. One early test started
dconf before setting its private activation environment and temporarily changed
the real session's icon setting; the original `Colloid` value was restored
before the test was corrected and repeated. The test now also checks that its
D-Bus daemon belongs to the private `dbus-run-session` before changing the
activation environment.

The current folder-only test uses `--icons-root PATH_TO_COLLOID_INSTALLATION`
with its own checked D-Bus and dconf services. It verifies all six paired
theme accents in a real Nautilus window, keeps the same process and window,
and compares several non-folder GTK icon lookups with the base Colloid paths
at multiple sizes and scales 1 and 2. Small folder glyphs match the originals. A test fixture
also checks collisions, invalid sources, concurrent creation and rollback.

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

For the folder-color round, the previous runtime `apply_theme.py` and
`DesktopTheme.qml` are in `/tmp/myarch-folder-backup.lgXxoO` until reboot or
cleanup; prior tracked files are at `b7c208d`. Restore them to their original
installed locations and reload the shell to revert the mapping. The added
`MyArch-Colloid-*` directories are independent of the original three `Colloid`
directories; remove only those named variants if they are no longer needed.
Restoring the GNOME `icon-theme` setting to `Colloid` restores the prior icon
selection. The private staging build can be reproduced from the pinned source
using `install.sh` with `--dest` pointing to an empty staging directory,
`--name MyArch-Colloid`, and the theme/scheme pairs shown in the table; copy
the three generated directories for each pair and its GPL license only after
checking the destination for existing files.

The theme-system update verified user GTK CSS precedence across a live theme
change in a private D-Bus and nested Wayland session. See the
[theme system guide](theme-system.md) for current adapter behavior and recovery.
