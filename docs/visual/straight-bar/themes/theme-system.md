# MyArch theme system

[Theme and wallpaper picker refinement](picker-refinement.png)

The galleries distinguish the current theme or wallpaper with a check mark,
the keyboard candidate with an outline and hover with a quieter border.
Theme search accepts names with or without accents. The Claro and Escuro
controls show the current mode. The wallpaper picker keeps the candidate
by key when entries update and shows feedback while a requested file is
preparing to apply. The captures use synthetic wallpaper artwork.

To build and render a candidate, use the [theme authoring guide](../../../design/themes.md).

## Selection and behavior

The picker displays Lula, Oráculo and Veredas, each with a light and a dark
variant. The mode buttons select the corresponding palette while preserving
the theme family; selecting another family retains the current mode. The
selected variant and each variant's wallpaper are saved across restarts.
An old or unavailable selection migrates to Oráculo dark on startup, with the
old wallpaper choice retained under its original ID. Super+Ctrl+T opens the theme picker and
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
It disables window shadows in light mode and enables them in dark mode.
The selected mode is saved with the semantic palette for compositor reloads.

## Corner style

**Aparência → Cantos** switches the shell between Sharp and Rounded.
The native session saves this preference independently of the theme and
wallpaper. The [visual reference](../visual-coherence.md#rounded-control-preview)
shows both styles and the preview controls.

## Directory themes and Omarchy compatibility

The selectable catalog currently consists exclusively of the six owner-supplied
variants in the installed shell's `appearance/themes/`. Their names, source
revisions and artwork provenance are recorded in [the paired theme guide](paired-owner-themes.md).
The picker rescans these directories when opened. Other legacy and personal
catalog files are preserved but are not selectable under the current owner
instruction. The generated JSON catalog provides palette fallback and preview
data; a restart is needed to apply edits to the active directory palette.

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
active, and resumes when uncovered. A selected video first decodes a frame
with audio muted, including when its output is covered. Playback stays paused
on that output until it is uncovered. Qt 6 Multimedia and its FFmpeg backend
are required. A failed candidate keeps the previously displayed wallpaper.
When a wallpaper saved in an earlier session fails at startup, the desktop
tries the theme's first background and then its solid color. A still image
also uses a matching `loops/<same-name>.<video-extension>`
video when present and the machine is not on battery; that loop is muted and
the still remains the saved wallpaper. A matching `intros/<same-name>.<video-extension>`
plays silently once when a still is selected. Each output hands off to its
loop or still when its own intro ends. Companion video becomes visible after
its first decoded frame. Shell reloads restore the still and its eligible loop.
The fullscreen monitor checks follow the active workspaces and preserve the
last observed coverage during a transient query failure.
[Qt VideoOutput](https://doc.qt.io/qt-6/qml-qtmultimedia-videooutput.html) ·
[Qt video sink](https://doc.qt.io/qt-6/qvideosink.html)

A theme's `foot.ini` may override validated Foot color keys only; other options,
including commands, are ignored. If no theme Foot file exists, a user
`myarchlinux/themed/foot.ini.tpl` or `omarchy/themed/foot.ini.tpl` can supply
color substitutions. The bounded renderer supports color names, `_strip`,
`_rgb`, `mix` and gradient expressions; it does not execute template contents.
Only the Foot template is consumed. Supported bar/menu colors in `shell.toml`,
`shell.bar.toml` and `shell.menu.toml` are mapped to MyArch roles. Validated
Hyprland active/inactive gradients are applied unless a personal border override
is configured. Folder-only variants inherit `Colloid` and use the active
palette's accent; other icons continue to use the base theme. If compatible
Colloid artwork is unavailable, the helper falls back to Colloid or leaves the
existing desktop icon setting intact. See the [Nautilus guide](nautilus.md#folder-colors).

The btop shortcut uses a native theme generated from the resolved MyArch
colors. The theme publisher replaces it alongside the other application
palettes and refreshes running shortcut instances after a successful change.
[btop profile and shortcut](../resources/README.md#detailed-monitor-with-btop)

The GTK portal's Open and Save dialogs follow the active MyArch palette
and light or dark mode, including in an open dialog.
[GTK file chooser](../../../project/hyprland/file-chooser.md)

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

The bar adjusts text and status-ink contrast against the active bar and
workspace selection without modifying the six theme palettes. The MyArch
Neovim scheme chooses light or dark mode from the actual editor background and
keeps syntax and diagnostic text legible over normal, current-line and
selection surfaces. See the [editor guide](../../../project/neovim.md) and
[bar status guide](../status-icons.md#activity-confirmations).

The [versioned catalog](../../../../experiments/visual/straight-bar/appearance/themes.json)
is the compatibility fallback for the six built-in themes; their runtime
sources are the matching `appearance/themes/<id>/colors.toml` directories.
`generate_theme_catalog.py`
validates it and generates `ThemeCatalog.js`; run the generator after changing
the catalog and use `--check` to verify the generated file. The generated file
contains data only. The existing four-color `terminal-colors.json` remains
available for previous consumers; `theme-colors.json` supplies validated
semantic colors and ANSI colors to newer consumers.

Personal JSON catalogs remain on disk but are not loaded into the current
three-theme picker. Legacy theme metadata and old per-theme wallpaper choices
are preserved for recovery.

Wallpaper choices remain in `desktop.ini`; the catalog does not take ownership
of local images. If a theme preview is unavailable, the picker uses a synthetic
preview. Invalid directory palettes are rejected and reported in the picker.

## Per-theme wallpaper collections

The live wallpaper gallery lists images in the active variant's source directory,
`appearance/backgrounds/<theme-id>/` alongside the installed shell and
`${XDG_CONFIG_HOME:-$HOME/.config}/myarchlinux/backgrounds/<theme-id>/`
for personal images. For example, create
`~/.config/myarchlinux/backgrounds/oraculo-dark/` and place PNG, JPEG, WebP or
BMP images or supported videos there; open the wallpaper picker for Oráculo
in dark mode to see them. The collection directories and original files
remain user-managed. Reopen the picker after creating a previously absent folder.
The gallery shows artwork and a play marker on video tiles. Select a tile with
the pointer or use the arrow keys and Enter. Home and End jump to the first
and last tiles. Reopening the gallery reveals the current selection. It stays
open while presenting a new wallpaper, closes when the selection succeeds and
shows an error if the desktop cannot load it. Escape cancels a pending change.
Add personal files through the collection directory.
The live picker prepares the active theme's first six previews in the
background and prioritizes the selection and visible rows while open.
ImageMagick creates image previews, and FFmpeg extracts a video frame for each
video preview. Both fit within 480 pixels in either dimension. The
cache in `${XDG_CACHE_HOME:-$HOME/.cache}/myarchlinux/wallpaper-thumbnails/`
keeps up to 256 previews and 64 MiB, keyed by the original file's
metadata. If thumbnailing is unavailable, still tiles can use the original with
Qt's size limit. Video tiles keep their play marker. The desktop stages the
original file directly when the user selects a tile.
[Qt Quick image loading](https://doc.qt.io/qt-6/qml-qtquick-image.html#sourceSize-prop) ·
[FFmpeg](https://ffmpeg.org/ffmpeg.html)

Each output keeps its previous wallpaper visible while the selected
image or video loads. The incoming wallpaper blends in over 280 ms,
and the previous layer is released after the blend. A superseding choice
cancels the unfinished transition. The primary output confirms presentation
before the selection is saved for the active theme. Each output retains the
previous picture if its new file fails to load.

Both appearance pickers use matching width and content-sized rows; larger
collections scroll. In the theme search field, unmodified arrow keys navigate
the gallery, while modified arrow keys remain available for text editing.
With a single row, Up and Down select the previous and next item; with multiple
rows, they move between rows and stop at the top or bottom.

The selected wallpaper is remembered independently per theme. An existing
selection remains available in the gallery even if outside a collection.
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
- **VS Code, VSCodium, Code - OSS, Zed and Helix:** the publisher generates
  each editor's native theme from the active palette. Existing theme choices
  take precedence. The [editor integration guide](editor-integration.md)
  describes selection, live refresh, Helix reload and opt-out.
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
- **Helium:** the [browser adapter](browser-integration.md) publishes the
  accepted accent through Chromium's managed theme color and refreshes the
  open browser. It is enabled on the notebook via the user-owned
  `theme-integrations.json`. The desktop separately publishes its light/dark
  preference.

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
