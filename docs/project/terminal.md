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

The [configuration](../../config/fastfetch/config.jsonc) groups readings under
Sistema, Sessão and Hardware. Each group uses a terminal palette color for
its title, icons and labels. A muted frame surrounds the labels and extends
above and below the values. The right edge is open so long readings can use
the available width. When adding a metric, match the eleven-cell key and
the section's color. The visual divider stays at column 16 in both plain
and styled output.

RAM and root disk show used and total sizes. Fastfetch uses the underlying
occupancy to select green through 70%, amber above 70% through 90%, and red
above 90%. The shared Lua formatter applies this color to the used size and
keeps the total neutral. Battery displays its charge percentage. Redirected
output keeps the same readings without ANSI codes. This configuration uses
Fastfetch's Lua support, verified with Arch's Fastfetch 2.73.1.
[Fastfetch format strings](https://github.com/fastfetch-cli/fastfetch/wiki/Format-String-Guide)

The [launcher](../../config/fastfetch/bin/fastfetch) reads the active MyArch
accent for the name and logo on every run. In an interactive Foot
terminal it shows a transparent PNG generated from the installed
`/usr/share/pixmaps/archlinux-logo.svg` using
ImageMagick. The 512 × 512 PNG cache is stored under
`myarchlinux/fastfetch/` in the XDG cache home (normally `~/.cache/`) and
keyed by source and color. Arch's `filesystem` package provides the original
SVG. The trademark declaration and proportions are kept.
[Arch artwork](https://archlinux.org/art/) ·
[Trademark policy](https://terms.archlinux.org/docs/trademark-policy/)

The automatic image requires Foot, Sixel and ImageMagick. It reserves 14
columns at terminal widths of 65–89 columns and 24 at widths of 90 or more,
with a four-column gap before the readings. Narrower terminals, `NO_COLOR`
and redirected output omit the automatic image. Explicit logo and configuration
options are passed through. The earlier owner-provided
[Braille artwork](../../config/fastfetch/owner-arch-logo.txt) and project-drawn
[logo](../../config/fastfetch/arch-logo.txt) are available in the repository.

The [section frame round](current-task.md#fastfetch-section-frame-recovery)
records the previous launcher and configuration for recovery. Compare the
installed files with the delivered versions to identify later personal edits
before restoring the saved copies. The PNG cache is recreated on demand.
