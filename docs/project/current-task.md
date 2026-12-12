# Active development round

- **Round** `status-hint-text-fit`
- **Status** Authorized; implementation pending.
- **Comparison base** `e3f515790c4d6cdf65dfc740ff50c5e8e9b1d80a`
- **Previous round** [Minimal bar hover](https://github.com/PedroAugustoOK/myarchlinux/blob/e3f5157/docs/project/current-task.md).

> Verifique nas duas ultimas prints que o texto fica recortado, não deixe isso acontecer. 
> Tire a prévie da central de notificações.

The owner authorizes fixing clipped status hints and removing the hover hint
for the notification center, while preserving its icon, accessible description
and click action. The two local screenshots are private and are not published.

## Plan and acceptance

Reproduce short and long hint sizing using synthetic Wi-Fi and volume values,
fix text measurement and wrapping within output bounds, and verify that neither
short values nor long labels are clipped at relevant widths. Retain plain-text
handling, theme, focus and positioning. Remove the bell hover hint only. Test
Qt behavior and notification activation, compare and back up installed files,
deploy reviewed changes directly, verify reload and IPC and document physical
acceptance and recovery.

## Delivery and verification

The two screenshots showed short Wi-Fi and volume labels split across two
lines. In an offscreen fixture with integer surface allocation, a synthetic
`50%` measured 25.484 logical pixels and the old 45.484-pixel frame could be
allocated at 45 pixels, leaving only 25 pixels for text and forcing a second
line. The tooltip now rounds the requested width and height upward, with two
additional logical pixels of width. Long text wraps without the former
three-line elision; the surface remains bounded by the available screen
height. The notification icon's hover handler is disabled; its accessible
description, status glyph and click action remain intact. The private
screenshots and network name were not published.

The isolated straight-bar suite passed 61 Qt cases, including integer-size
allocation of short values, an over-three-line synthetic label, text bounds,
no truncation, and notification hover suppression with click activation.
The targeted size test also passed with `QT_SCALE_FACTOR` 1, 1.25, 1.5 and 2
using offscreen software rendering. This does not establish compositor or
physical-scale behavior. The first full suite remains reported separately below.

Installed originals were byte-verified against the comparison base and copied
to `~/.local/state/myarchlinux/backups/tooltip-fit-before-v3FNTrT2/`. Codex
atomically exchanged the shell and retained the prior full snapshot at
`/usr/local/share/myarchlinux/tooltip-fit-c6u32v9g/straight-bar`. A staged copy
initially inherited mode 0600 from the checkout for `StatusTooltip.qml`, so it
was not readable by the shell. Codex corrected checkout and installed mode to
0644, confirmed both installed files match the reviewed source, then triggered
the watched previous `TopBar.qml` inode. Quickshell logged configuration loaded
at 21:47; the current three QML files were readable and their inodes were watched,
and panel, launcher and audio IPC remained available. The notification backend
was disabled. Real pointer, clipping and output-edge behavior remain for the
owner to check.

For recovery, compare and preserve subsequent changes, then follow the
[snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with `backup` set to `/usr/local/share/myarchlinux/tooltip-fit-c6u32v9g` and
`names = ('straight-bar',)`. The exchange swaps the current and snapshot trees;
verify file readability, trigger the actual watched inode if necessary, and
verify reload and IPC.

The first full-suite process exited with code 143 without a summary during the
reload investigation; its cause was not established. A repeat of
`python -m unittest discover -s tests -v` ran 84 tests in 119.679 s with three
failures, two errors and three skips. It reproduced the previously documented
missing `magick`, Island compact-focus and notification geometry failures;
the straight-bar suite passed all 61 cases. `git diff --check` passed.

**Review:** Integer-size fixture tests reproduce and prevent the observed short
label wrapping; long fixture text wraps without elision, within the screen-height
limit. The notification icon remains clickable with its accessible description.
Physical output placement and readability remain to be checked.

**Status:** Deployed; physical review pending. **Next action:** the owner hovers
Wi-Fi, volume and the notification icon to check the live display; Codex
investigates any remaining clipping without recording network names.
