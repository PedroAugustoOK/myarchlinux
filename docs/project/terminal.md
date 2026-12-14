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

The [Fastfetch configuration](../../config/fastfetch/config.jsonc) displays
system, session and hardware information in three groups with Nerd Font icons,
terminal palette colors and palette circles. The default distribution logo
is not configured or replaced. Missing information is omitted by Fastfetch;
the terminal's Nerd Font fallback supplies the icons. Run `fastfetch` in Foot
to see it. The configuration does not run Fastfetch automatically.

The file was installed at `~/.config/fastfetch/config.jsonc` without replacing
an existing configuration. To revert, compare the installed file for later
personal edits, preserve those edits if needed, and move or remove the file.
The [active round](current-task.md) records verification and visual review.
