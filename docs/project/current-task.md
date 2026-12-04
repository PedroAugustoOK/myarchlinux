# Active development round

- **Round** `straight-bar-wireless-wayland-surfaces`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a synthetic Volume panel from the owner's design reference.
- **Comparison base** `18d25dbd31d46cc2c62d6cb812707fda0b2c66c5`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue the isolated shell with the existing independent Wi-Fi and Bluetooth visual fixtures. [Launcher evidence](../audits/2026-12-04-straight-bar-wayland-host.md#launcher-surface-and-keyboard-focus).

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

## Plan and acceptance

- Wire the existing bar icons to separate bounded Wayland surfaces. Keep radio data and actions synthetic, and preserve the graphical Qt preview.
- In private Hyprland, click both icons, exercise a radio disabled state and the Wi-Fi details view, and verify direct switching, closure, placement and unchanged top reservation.

## Result and verification

Three private [Wayland wireless checks](../audits/2026-12-04-straight-bar-wayland-host.md#wireless-panel-surfaces)
confirmed the separate bounds, icon switching, Wi-Fi details, disabled
Bluetooth and unchanged bar reservation. Opening the Wi-Fi panel left the
original application focused. All eight offscreen checks passed. `git diff
--check` passed. The plan was confirmed on remote main at `190b365` before
implementation.
