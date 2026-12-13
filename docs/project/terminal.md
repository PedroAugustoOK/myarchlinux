# Foot terminal appearance

The selected terminal is Foot. `Super+Enter` resolves through
`xdg-terminal-exec` to the configured terminal. On the reference session it
resolves to Foot. The current visual include is
[myarch-appearance.ini](../../config/foot/myarch-appearance.ini).

The visual settings add 12 × 10 logical pixels of minimum padding and a steady
beam cursor. The compositor supplies window transitions. The existing theme
and font includes supply colors and typography, including the retained 8-point
IBM Plex Mono default. Applications can override cursor appearance. Foot's
[configuration manual](https://man.archlinux.org/man/foot.ini.5.en) describes
padding and cursor options. This round does not configure the shell prompt or
new shortcuts.

For an existing user config, inspect it before adding the include. Store the
visual file under the user's MyArch configuration directory and include it from
Foot's configuration, retaining any personal settings. Validate with
`foot --check-config` and open a new terminal to see the changes. Existing
Foot windows are unaffected until reopened.

The notebook's previous Foot configuration was copied to
`~/.local/state/myarchlinux/backups/foot-visual-GoPOJxrJ/foot.ini`. To recover,
compare that copy with the current file, remove only the MyArch appearance
include if still present and retain any later personal edits. Retire the visual
file after verifying no other config uses it. Do not remove the theme or font
includes. `xdg-terminal-exec --print-id` checks the currently selected terminal.
