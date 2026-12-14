# Foot terminal settings

Foot remains the selected terminal through `xdg-terminal-exec`. The owner
requested the current configuration in the [active round](current-task.md).

The [font include](../../config/foot/myarch-fonts.ini) selects IBM Plex Mono at
9 points, with Symbols Nerd Font Mono and Noto Color Emoji fallbacks at the
same size. The [settings include](../../config/foot/myarch-settings.ini)
sets a 13.5-point line height, minimum padding of 14 pixels on each edge,
scrollback to 10,000 lines,
mouse scroll multiplier to 7, a nonblinking block cursor and a disabled system bell. Foot applies
output scaling to padding and may add padding to fit the character grid.
Applications can override cursor appearance. Existing terminal windows must
be reopened to load the settings.

The prior installed `foot.ini` and font include were saved under
`~/.local/state/myarchlinux/backups/foot-settings-mjJkP7L4/`. To recover,
compare current files for later edits, restore the saved `foot.ini` and
`foot-fonts.ini` as appropriate, and remove the settings include after
checking for other consumers. The theme-generated color include is independent.
The [prior reset](https://github.com/PedroAugustoOK/myarchlinux/blob/00dc2ee/docs/project/current-task.md)
records the earlier baseline and the rejected preview.

## Prompt and readability

The [Bash prompt](../../config/bash/myarch-prompt.bash) is loaded by the user
Bash configuration for interactive Foot sessions. It shows the working
directory and, in a Git branch, its name; the second line is a theme-colored
marker. It runs a read-only Git query at each prompt. Detached HEAD and
non-Git directories omit the branch. Other terminals and noninteractive
shells keep their own prompt behavior. Colors use the active terminal palette.

Interactive Foot shells use the same ANSI colors for directory entries and
text matches. Blue marks directories and grep matches, cyan marks links
and line numbers, green marks executables, red marks broken links, and
amber and magenta mark pipes and sockets. GNU diff colors added and
removed lines. The iproute2 formatter colors network information using
its native rules. The shell uses each command's automatic color mode so
ordinary redirected or piped output stays plain. The include respects
existing aliases and color variables. With `NO_COLOR` set before opening
the shell, the prompt is plain and the include skips its command defaults.
User-defined aliases still follow the user's configuration.
[GNU ls styling](https://www.gnu.org/software/coreutils/manual/html_node/General-output-formatting.html) ·
[GNU grep environment](https://www.gnu.org/software/grep/manual/html_node/Environment-Variables.html) ·
[GNU diff options](https://www.gnu.org/software/diffutils/manual/html_node/diff-Options.html) ·
[iproute2 color flag](https://man.archlinux.org/man/ip.8.en)

A private, scale-1 Labwc test measured 17-pixel rows with font-derived metrics
and 18-pixel rows with the selected 13.5-point height. The height is absolute
and scales with Foot's font zoom; different output scales and fallback glyphs
need physical review. The change retains the configured font, colors, padding,
scrollback and cursor settings.

The previous `.bashrc` and Foot settings are backed up in
`~/.local/state/myarchlinux/backups/foot-readable-NZQXJ32Z/`. To recover,
compare for later user edits, restore those files as appropriate and retire the
prompt include after confirming no remaining consumers. Newly opened terminal
windows load the changes.

## Fastfetch

The [Fastfetch configuration](../../config/fastfetch/config.jsonc) groups
system, session and hardware details, with Nerd Font icons, a compact battery
status and five terminal palette circles. The owner-provided Braille
[Arch logo](../../config/fastfetch/owner-arch-logo.txt) is installed at
`~/.config/fastfetch/owner-arch-logo.txt`. The previous project-drawn
[logo](../../config/fastfetch/arch-logo.txt) remains installed at
`~/.config/fastfetch/arch-logo.txt`. The [launcher](../../config/fastfetch/bin/fastfetch) reads the
active MyArch accent from `~/.config/myarchlinux/theme-colors.json` at every
invocation and applies it to the logo, title and labels. If the theme file is
unavailable or invalid, the native configured colors remain. The launcher
executes `/usr/bin/fastfetch` and preserves user arguments; direct calls to that
path bypass theme accent injection. Redirected or plain output uses Fastfetch's
normal color behavior.

Run `fastfetch` in Foot to see the result. The launcher is installed in
`~/.local/bin`, which the user Bash configuration puts on PATH. In an existing
Bash session that already ran the system binary, run `hash -r` or open a new
terminal. The configuration does not run Fastfetch automatically.

The previous configuration is preserved at
`~/.local/state/myarchlinux/backups/fastfetch-theme-t84yna8r/config.jsonc`.
To revert, compare the installed configuration and launcher for later personal
edits, preserve any changes, restore the saved config and remove or move
`~/.local/bin/fastfetch`. Run `hash -r` in Bash if needed. The
[active round](current-task.md) records validation and visual review.

The prior logo configuration is saved at
`~/.local/state/myarchlinux/backups/fastfetch-logo-oigk9t79/config.jsonc`.
To restore it, compare the installed files for later edits, preserve those
changes, restore that config and move or remove the new logo file after
checking for other consumers. The previous theme-aware launcher remains.

The preceding configuration, which selects the project-drawn logo, is saved at
`~/.local/state/myarchlinux/backups/fastfetch-detailed-7x0y3wjq/config.jsonc`.
To restore it, compare the installed configuration and the retained logo file
for later personal changes, preserve them and restore the saved configuration.

The configuration preceding the owner-provided logo is saved at
`~/.local/state/myarchlinux/backups/fastfetch-owner-logo-vdqxp5co/config.jsonc`.
To restore it, compare the installed configuration and owner-provided logo for
later personal edits, preserve those changes, restore the saved config, and
move or remove the artwork after checking for other consumers.
