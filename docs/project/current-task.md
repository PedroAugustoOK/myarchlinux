# Active development round

- **Round** `straight-bar-volume-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans the independent synthetic Monitors panel.
- **Comparison base** `1358b34db87d75f70880852241227a4cee1c1957`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue with a synthetic Volume panel from the owner's Downloads reference, in the graphical Qt preview and private Wayland host. [Wireless evidence](../audits/2026-12-04-straight-bar-wayland-host.md#wireless-panel-surfaces).

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

## Plan and acceptance

- Use the reference hierarchy of output, input and per-app levels. Provide synthetic device selection, mute and keyboard-adjustable levels. Keep the visual system rounded for the panel preview.
- Open Volume from its bar icon in both entry points. Preserve radio and launcher switching, compact bounds, and the private host's 26-unit bar reservation. Verify the controls and publish a review capture.

## Result and review

- Standalone Qt and private Wayland both open Volume from the bar. The panel
  shares the existing overlay geometry with Wi-Fi and Bluetooth.
- Ten offscreen Qt checks passed. Three private Hyprland runs verified
  geometry, mute, panel switching, and the 26-unit reservation.
- Reviewed the [standalone capture](../../experiments/visual/straight-bar/preview-volume.png)
  and the [runtime audit](../audits/2026-12-04-straight-bar-wayland-host.md#volume-panel).
