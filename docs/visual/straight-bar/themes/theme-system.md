# MyArch theme system

## Selection and behavior

The six bundled dark themes retain their existing IDs, labels, palettes and
per-theme wallpaper settings. Super+Ctrl+T opens the theme picker and
Super+Ctrl+Space opens wallpapers. The shell keeps the previous applied theme
while a new choice is being applied. A failure identifies the integration,
restores previously generated files and desktop settings where possible, and
allows the same choice to be retried. Rapid choices are coalesced; separate
helper processes serialize their writes with a per-user lock.

These are compensating operations, not a transaction spanning Hyprland,
D-Bus, terminals and files. A crash, external concurrent writer or a compositor
that changes settings despite returning failure may require reconciliation;
the saved theme is reapplied at shell startup. The `theme status` IPC returns
requested/applied IDs, the current error and adapter outcomes for diagnosis.
No automatic rollback can promise to undo every external side effect.

The Hyprland adapter respects [personal border colors](../../../project/hyprland/theme.md)
when changing a theme and when applying it again at shell startup.

## Directory themes and Omarchy compatibility

MyArch discovers theme folders containing `colors.toml`, optional
`preview.png` and optional `backgrounds/`. It reads folders in this order:
`${XDG_CONFIG_HOME:-$HOME/.config}/myarchlinux/themes/`, the installed shell's
`appearance/themes/`, `${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/themes/`, and
`/usr/share/omarchy/themes/`. The six packaged directory themes replace their matching built-in JSON data at
runtime with exactly the same IDs and colors; the generated JSON catalog stays
as a fallback and for the standalone preview. User JSON IDs retain precedence
over external directories, followed by the first directory with a given ID. The picker rescans
when opened; the currently active directory palette stays stable during a
rescan. Reload the shell to apply edits to the active directory theme.

The scanner parses TOML as data and accepts modern semantic colors and ANSI
colors, plus legacy `alacritty.toml` palettes with eight normal colors. It
translates these into MyArch's semantic palette; missing optional colors use
fallbacks, so output may differ from Omarchy. It uses mode/light markers for
the desktop light/dark preference. On first applying a directory theme with no
saved wallpaper choice, its first supported still image (or video if there is
no still image) is selected; an
explicit saved color-only choice and all previous selections are preserved.
A theme's own backgrounds and Omarchy personal backgrounds in
`~/.config/omarchy/backgrounds/<id>/` are listed alongside MyArch collections.

Videos (MP4, M4V, MOV, WebM, MKV and AVI, as supported by the installed Qt
multimedia backend) play in a loop on each output, with audio enabled only on
the first output. Picker previews are muted. Video pauses on an output when a
true fullscreen window covers its active workspace or the MyArch screensaver is
active, and resumes when uncovered. The picker validates a
video before applying it. Qt 6 Multimedia and its FFmpeg backend are required;
if unavailable or decoding fails, the desktop falls back to the theme color and
reports an error. A still image also uses a matching `loops/<same-name>.<video-extension>`
video when present and the machine is not on battery; that loop is muted and
the still remains the saved wallpaper. A matching `intros/<same-name>.<video-extension>`
plays once when a still is selected, then hands off to its loop or still; it is
silent and is not replayed on a shell reload. The exact Omarchy crossfade, fresh
login intro, and detecting coverage by ordinary windows or external lock screens
are not implemented. Video playback can consume more power.

A theme's `foot.ini` may override validated Foot color keys only; other options,
including commands, are ignored. If no theme Foot file exists, a user
`myarchlinux/themed/foot.ini.tpl` or `omarchy/themed/foot.ini.tpl` can supply
color substitutions. The bounded renderer supports color names, `_strip`,
`_rgb`, `mix` and gradient expressions; it does not execute template contents.
Only the Foot template is consumed. Supported bar/menu colors in `shell.toml`,
`shell.bar.toml` and `shell.menu.toml` are mapped to MyArch roles. Validated
Hyprland active/inactive gradients are applied unless a personal border override
is configured. Every theme uses the base `Colloid` icon theme, as selected
by the owner. Theme-specific icon colors and icon generation are not used.
If Colloid is unavailable, the existing desktop icon setting is left intact.

Compatibility remains bounded: arbitrary application-specific files, scripts,
other application templates, full per-surface shell styling and some video
transition features are not applied. The picker warns
when it detects unsupported resources. Theme names that clash with the existing
catalog do not replace it. Symlinked theme directories and symlinked palette,
preview or background folders are not loaded. Importing does not execute theme
code or modify the Omarchy installation; no images are copied or generated.

Format reference: [Omarchy theming at revision
`3f284359768be4dce2bfe0ad23fd92bcfe515d6b`](https://github.com/omacom/omarchy/blob/3f284359768be4dce2bfe0ad23fd92bcfe515d6b/docs/theming.md).

## Declarative themes

The [versioned catalog](../../../../experiments/visual/straight-bar/appearance/themes.json)
is the compatibility fallback for the six built-in themes; their runtime
sources are the matching `appearance/themes/<id>/colors.toml` directories.
`generate_theme_catalog.py`
validates it and generates `ThemeCatalog.js`; run the generator after changing
the catalog and use `--check` to verify the generated file. The generated file
contains data only. The existing four-color `terminal-colors.json` remains
available for previous consumers; `theme-colors.json` supplies validated
semantic colors and ANSI colors to newer consumers.

For personal additions, create `~/.config/myarchlinux/themes.json` with the
same `{ "version": 1, "themes": [...] }` structure. Copy a complete theme
entry from the built-in catalog as a starting point, give it a new lowercase
ID containing only letters, digits and hyphens, and edit its display name and
colors. Each entry needs all the semantic color fields, an `ansi` array of
16 `#RRGGBB` values, an `artwork` number from 1 to 6, and a validated legacy
`iconTheme` value from the bundled catalog. The icon setting is always the base
`Colloid` when available, regardless of that value. Up to 64
entries are accepted; built-in IDs cannot be replaced. The file is parsed as
data and cannot execute scripts. Restart/reload the shell session after editing
it. If a saved custom theme is unavailable, the shell does not overwrite its
saved choice or generated palette; choose an available theme to recover.

Wallpaper choices remain in `desktop.ini`; the catalog does not take ownership
of local images. A generated preview is selected by `artwork`, not a downloaded
third-party asset. Invalid catalogs are rejected and reported in the picker.

## Per-theme wallpaper collections

The live wallpaper gallery lists images in the active theme's directories:
`appearance/backgrounds/<theme-id>/` alongside the installed shell for
packaged images and `${XDG_CONFIG_HOME:-$HOME/.config}/myarchlinux/backgrounds/<theme-id>/`
for personal images. IDs are the validated catalog IDs, including custom
ones. For example, create `~/.config/myarchlinux/backgrounds/lavender/` and
place PNG, JPEG, WebP or BMP images or supported videos there; open the wallpaper picker for
Lavanda to see them. The shell does not create directories or copy, download or
generate images. Reopen the picker after creating a previously absent folder.
The **Pastas** browser still selects an image outside these collections.

The selected wallpaper is remembered independently per theme. An existing
selection remains available as **Papel atual**, even if outside a collection.
A directory theme without a saved selection uses its first supported image or
video, or its background color if none exists; an empty collection shows a message. The previous common synthetic
gallery remains available in the standalone visual preview; it is not assigned
arbitrarily to real themes. This follows the directory-per-theme idea in the
[Omarchy backgrounds manual](https://github.com/omacom/omarchy/blob/quattro/manual/39-backgrounds.md)
without copying its code or artwork.

## Adapters

- **Quickshell and Hyprland:** the active palette drives the bar, panels,
  launcher and borders; deliberate status and brand colors remain distinct.
  Semantic colors include success, warning and error.
- **Foot:** generated configuration includes foreground, background,
  selection and the 16 ANSI colors. Open Foot PTYs receive OSC 4, 10, 11, 12,
  17 and 19, which the installed Foot documents. A personal existing Foot
  configuration is never replaced; new terminals only use the include if that
  configuration includes it. Individual PTYs that cannot be accessed may not
  update. Existing explicitly colored application cells can retain their colors.
- **Neovim:** the MyArch colorscheme uses semantic surfaces and syntax colors
  when `theme-colors.json` is available; otherwise it reads the compatible
  four-color file. Open instances update via file watching and an explicitly
  chosen non-MyArch colorscheme is respected. An already-open instance using
  old Lua code needs to be reopened before using the richer palette.
- **Nautilus:** the extension updates the running process with its own CSS
  provider. The provider now uses application priority, leaving the user's GTK
  CSS at its normal higher priority. An existing Nautilus process that loaded
  the old extension must be closed and reopened to use the new priority.
- **Greeter:** when explicitly enabled in the user-owned
  `theme-integrations.json`, the helper publishes only validated colors to a
  pre-created shared greeter file. The greeter reads that file as data,
  validates it, and retains its original design colors if it is unavailable or
  invalid. It never reads the user's private home directory. The shared
  directory must be provisioned with correct owner and greeter group by the
  administrator; the helper does not create it. The notebook configuration is
  single-user and should be reviewed before extending it to other users.
- **Other apps and Helium:** the supported desktop dark preference and icon
  selection are applied, but the full palette depends on each application.
  The Chromium `BrowserThemeColor` managed policy dynamically controls the
  browser theme but prevents users changing that theme; Helium's own behavior
  and policy path need independent validation. MyArch does not silently install
  that policy or rewrite the browser profile. [Chromium policy source](https://chromium.googlesource.com/chromium/src/+/main/components/policy/resources/templates/policy_definitions/Miscellaneous/BrowserThemeColor.yaml).

## Validation and recovery

The theme helper tests cover validation, representative text contrast across all
six palettes, a real PTY, generated Foot config,
serialized writers, symbolic-link preservation and failure injection with
file/desktop-setting rollback. The Neovim test checks old and extended colors,
live updates and an alternate scheme. A private nested Hyprland test covers
selection, failure and retry, rapid changes, custom-theme restart and missing-theme
recovery, wallpapers,
six screenshot color checks, and an atomic deployment/reload/rollback probe.
The private Nautilus test checks live changes and user CSS priority. The
separate private scale test covers four logical scales and two outputs; greeter
protocol and power tests use disposable sessions. Physical-seat review and
application-specific behavior remain separate from these results.

On the notebook, previous root-owned shell and greeter snapshots and the
user's prior Neovim theme are backed up before deployment. Compare any later
changes before restoring. To stop sharing the login palette, set `"greeter"`
to `false` in `~/.config/myarchlinux/theme-integrations.json`; retain the
shared directory until its consumers have been reviewed. Restore the saved
shell/greeter snapshots and user Neovim file only after comparing them to the
current files. Close the relevant applications before replacing their code.
Specific snapshot locations and the tested swap procedure are recorded in the
[active round](../../../project/current-task.md).

The deployed runtime backup is
`/usr/local/share/myarchlinux/theme-backups/theme-20261211-v7xalxgn/`; the
previous user Neovim colorscheme is in
`~/.local/state/myarchlinux/backups/theme-20261211-v7xalxgn/nvim-theme.lua`.
The original snapshot preserves the pre-existing installed test fixture that
was different from the repository. For a runtime rollback, compare the backup
with the currently installed files first. The following exchanges directories
without deleting either version and triggers the watcher on the moved inode;
the same operation and reload were verified in a private compositor:

```sh
sudo python3 - <<'PY'
import ctypes, os
from pathlib import Path
base = Path('/usr/local/share/myarchlinux')
visual = base / 'experiments/visual'
backup = base / 'theme-backups/theme-20261211-v7xalxgn'
rename = ctypes.CDLL(None, use_errno=True).renameat2
rename.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p, ctypes.c_uint]
rename.restype = ctypes.c_int
names = ('straight-bar', 'greeter')
for name in names:
    if not (visual / name).is_dir() or not (backup / name).is_dir():
        raise SystemExit('A runtime or backup directory is missing')
def exchange(name):
    if rename(-100, os.fsencode(visual / name), -100, os.fsencode(backup / name), 2):
        raise OSError(ctypes.get_errno(), 'snapshot exchange failed')
completed = []
try:
    for name in names:
        exchange(name)
        completed.append(name)
    os.utime(backup / 'straight-bar/shell.qml', None)
except Exception:
    for name in reversed(completed):
        exchange(name)
    if 'straight-bar' in completed:
        os.utime(backup / 'straight-bar/shell.qml', None)
    raise
PY
```

This exchange swaps what the backup path contains; verify the resulting IPC and
logs before making another swap. Merge the backed-up Neovim file deliberately
if it has since been edited. Do not delete the shared greeter directory or
palette until the greeter and remaining consumers have been reviewed.
