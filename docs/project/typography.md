# System typography

The installed desktop typography is IBM Plex Sans for general interface text, IBM Plex
Mono for fixed-width text, Material Symbols Rounded for supported shell icons,
Symbols Nerd Font Mono for Nerd Font glyphs, and Noto Color Emoji for color
emoji. Colloid remains the application icon theme. The greeter uses IBM Plex
Sans, with the italic face for the clock.

The [Quickshell design baseline](../decisions/0007-shell-interface-type.md)
uses IBM Plex Mono in the standalone preview and in the forthcoming shell
redesign.

## Installed configuration

On the development notebook the official Arch packages `ttf-ibm-plex` 6.4.0-2,
`ttf-nerd-fonts-symbols-mono` and its `ttf-nerd-fonts-symbols-common` dependency
3.5.1-1, and `noto-fonts-emoji` 1:20260924-1 provide the faces. Other installed
fonts, including JetBrains Mono Nerd Font, were preserved. The shell already
ships a limited Material Symbols Rounded font subset and IBM Plex Sans faces;
their license notices are next to those files. The greeter's power controls use
text in the system interface family. The bar explicitly selects Symbols Nerd
Font Mono for the Arch glyph. The subset does not provide every Material icon.

The user's Fontconfig aliases are installed from
[60-myarch-fonts.conf](../../config/fontconfig/conf.d/60-myarch-fonts.conf) to
`~/.config/fontconfig/conf.d/60-myarch-fonts.conf`. The generic sans and
monospace aliases prefer Plex and retain fallback families; the emoji alias
prefers Noto Color Emoji. Individual applications and toolkits may use their own
font settings and select fallbacks differently. Browser page fonts are not
forced.

The desktop interface settings are `IBM Plex Sans 11`, document text
`IBM Plex Sans 12` and monospace `IBM Plex Mono 11`. Foot includes both the
existing theme-generated colors and `~/.config/myarchlinux/foot-fonts.ini`,
installed from [myarch-fonts.ini](../../config/foot/myarch-fonts.ini). Foot
uses IBM Plex Mono, Symbols Nerd Font Mono and Noto Color Emoji in that order.
The explicit 9-point size follows the current terminal settings and is adjustable
in that file. Neovim inherits the terminal font. Existing Foot windows need to be
reopened for their font configuration to take effect; some other applications
may likewise need a restart. The theme color mechanism remains independent.

## Evidence and acceptance

`python -m unittest discover -s tests -p 'test_typography.py' -v` checks generic
font selection, real Pango shaping of Portuguese accents, one Nerd glyph and an
emoji in an isolated profile, and Foot configuration parsing. An isolated
Labwc/nested Hyprland session rendered those three samples in Foot at output
scales 1 and 1.5; screenshots were visually inspected. The private shell
geometry check passed at scales 1, 1.25, 1.5 and 2. The centered greeter,
power interactions and greetd protocol were checked in isolation.
These checks do not replace physical-seat acceptance: review readability and
glyph alignment on the notebook, reopen Foot with Super+Enter, and inspect the
greeter during the next login. The 8-point terminal size is a retained
baseline, not a recommendation established by a physical reading test.

## Recovery

The previous Foot configuration and the three pre-change desktop settings are
saved in `~/.local/state/myarchlinux/backups/typography-zyeyy4la/`. Compare
`foot.ini` with the current configuration before restoring it, preserving any
new edits. Compare `gsettings-before.json` with current values and restore only
the desired keys using `gsettings set org.gnome.desktop.interface KEY VALUE`.
Remove the new Fontconfig or Foot font include only after checking that the file
still matches the project version and that no later settings depend on it;
remove its include from Foot first. Do not remove font packages without checking
their other consumers.

The previous root-owned shell and greeter directories are preserved at
`/usr/local/share/myarchlinux/typography-backups/typography-20261211-t55n_1hs/`.
For recovery, first compare those snapshots with the current runtime and
preserve any subsequent changes. The atomic directory-exchange procedure and
watcher notification in the [theme recovery guide](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
can be adapted by substituting this typography backup path. The procedure swaps
the saved and active directories; it is not safe to assume that the backup path
still contains the original files after an exchange.
