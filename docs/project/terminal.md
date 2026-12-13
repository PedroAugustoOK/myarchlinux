# Foot terminal appearance

The selected terminal is Foot. `Super+Enter` resolves through
`xdg-terminal-exec` to the configured terminal. On the reference session it
resolves to Foot. The current visual include is
[myarch-appearance.ini](../../config/foot/myarch-appearance.ini).

The visual settings add 12 × 10 logical pixels of minimum padding and a steady
beam cursor. The compositor supplies window transitions. The existing theme
and font includes supply colors and typography, including the 9-point
IBM Plex Mono default. Applications can override cursor appearance. Foot's
[configuration manual](https://man.archlinux.org/man/foot.ini.5.en) describes
padding and cursor options. The interactive Bash prompt is in [myarch-prompt.bash](../../config/bash/myarch-prompt.bash). It uses the Foot palette to show the user, host and working directory on one line and a prompt marker below. The user Bash configuration loads it only for interactive Foot sessions. No Git, plugins or external processes run for each prompt.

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

The subsequent visual refinement backed up the pre-change Bash configuration
and font include in `~/.local/state/myarchlinux/backups/foot-refined-r9T9JDRA/`.
For recovery, compare the current files with these backups, preserve later
personal edits, remove the MyArch Foot prompt block from `.bashrc` and restore
the previous font include as appropriate. The prompt file can be retired after
checking its consumers. Changes appear in newly opened Foot sessions.

New interactive Foot Bash sessions draw a short decorative line once before
the first prompt. The animation takes 75 ms plus process startup and uses the
existing terminal palette. The previous prompt file is preserved at
`~/.local/state/myarchlinux/backups/foot-line-VCrTgiWr/bash-prompt.bash`.
Compare it with the current file before restoring any later personal changes.
