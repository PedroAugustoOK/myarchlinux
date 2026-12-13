# Active development round

- **Round** `foot-visual-design`
- **Comparison base** `69e7641`
- **Status** Deployed, physical review pending

> vamos utilizar somente o foot como terminal, o kitty está instalado por conta do hyprland. Primeiro vamos cuidar do visual.

## Plan and authorization

Design a minimal Foot appearance consistent with the existing MyArch theme and animated Hyprland windows. Preserve the existing font size, theme integration, shell, shortcuts and Kitty installation. Add a readable, separately maintained visual include, validate Foot's effective configuration and render a synthetic preview in an isolated compositor. Compare and back up existing settings before applying the include to the user's Foot configuration. Verify new windows, document the choices and recovery, then publish.

## Result and review

The plan was published as `63fbf29`. The [Foot visual include](../../config/foot/myarch-appearance.ini) adds 12 × 10 minimum padding and a steady beam cursor. It leaves the 8-point font, theme color integration, shell prompt, shortcuts, selected terminal and Hyprland animation settings intact. The user's prior direction selected Foot and did not request removal of Kitty.

## Verification

- `foot --check-config` passed for the appearance file, an isolated combined configuration and the installed user configuration using Foot 1.28.0. The installed include matched the repository file.
- A private headless Labwc compositor rendered a synthetic Foot window with the current MyArch palette, font and appearance. The preview contained sample text only. Labwc decorations in that capture are not representative of Hyprland.
- Verified the original user config against the two existing MyArch includes and backed it up. A separate synthetic Foot window appeared in the active Hyprland session and was closed. `xdg-terminal-exec --print-id` remained `foot.desktop`.
- The current live windows retain their previous appearance until reopened. Cursor and padding need physical acceptance. No claim is made about measured latency, font readability across all displays or terminal-internal smooth cursor animation.

## Recovery and next action

The verified previous config is at `~/.local/state/myarchlinux/backups/foot-visual-GoPOJxrJ/foot.ini`. Compare it with the current config and preserve subsequent personal changes before removing the appearance include. The [terminal guide](terminal.md) records file locations. Next physically review the Foot window opened with Super+Enter; adjust appearance according to owner feedback before starting prompt or keyboard work.
