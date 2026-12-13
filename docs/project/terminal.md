# Foot terminal settings

Foot remains the selected terminal through `xdg-terminal-exec`. The owner
requested the current configuration in the [active round](current-task.md).

The [font include](../../config/foot/myarch-fonts.ini) selects IBM Plex Mono at
9 points, with Symbols Nerd Font Mono and Noto Color Emoji fallbacks at the
same size. The [settings include](../../config/foot/myarch-settings.ini)
sets minimum padding of 14 pixels on each edge, scrollback to 10,000 lines,
mouse scroll multiplier to 7 and a nonblinking block cursor. Foot applies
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
