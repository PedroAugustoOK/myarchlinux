# Active development round

- **Round** `foot-visual-refinement`
- **Comparison base** `28b719c`
- **Status** Deployed, physical review pending

> atualmente parece muito largado. Como podemos dar uma atenção a mais?

## Plan and authorization

Refine the Foot appearance after the owner's review. Improve legibility and create a compact, theme-colored Bash prompt suitable for the existing Foot session, without adding dependencies, changing commands or replacing the selected shell. Preserve other terminal and noninteractive shell behavior. Render actual interactive Bash in an isolated compositor, verify terminal theme integration, save backups and apply reversible changes to new Foot sessions. Record choices, tests and recovery.

## Result and review

The plan was published as `bcd1cf5`. Refined the existing Foot typography from 8 to 9 points and added a two-line Bash prompt with muted user and host, theme-colored directory and a minimal marker. ANSI colors follow the existing terminal palette. The Bash include is restricted to interactive sessions with `TERM` beginning with `foot`, avoiding external prompt processes. The existing theme, font families, cursor, padding, animations, selected terminal, commands and keyboard bindings remain in place.

## Verification

- Foot configuration syntax passed for the font include and installed config. Fontconfig resolved IBM Plex Mono and Symbols Nerd Font Mono. A private headless compositor rendered a real interactive Bash prompt using the actual Foot configuration and a synthetic Bash profile. Labwc window decorations differ from Hyprland.
- Isolated PTY tests verified prompt selection for `foot`, preservation of an existing prompt under `xterm-256color`, noninteractive Bash, successful command execution and a directory containing command-substitution syntax. A PTY test also confirmed the installed interactive Bash prompt and command execution with history redirected to `/dev/null`.
- Verified and backed up the user Bash config and 8-point font include before changing them. The installed prompt and font matched the repository. `xdg-terminal-exec --print-id` remained `foot.desktop`. Existing terminals continue using their original shell and font until reopened. The full desktop visual, readability and owner's personal preference remain to be reviewed physically.

## Recovery and next action

The prior Bash and font files are in `~/.local/state/myarchlinux/backups/foot-refined-r9T9JDRA/`. Compare before restoring to preserve later personal edits. The [terminal guide](terminal.md) explains how to remove the scoped prompt block and restore the font. Open a new Foot window for physical review, then adjust only the elements the owner prefers.
