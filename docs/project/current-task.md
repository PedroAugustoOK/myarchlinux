# Active development round

- **Round** `straight-bar-agent-panel-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans the system tray button and its empty preview.
- **Comparison base** `22f46cc0fc232772ff5d559deb9835cf2ce1d56a`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue the separate synthetic panels. The owner described IA as follows.

> Direita: System tray, Internet, BLuetooth, Volume, Monitores, IA (Painel sobre o agente e assinatura)

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

## Plan and acceptance

- Make the existing IA icon open an independent information panel in both
  preview entry points. Show meaningful inactive states for the agent and
  subscription using the existing typography, icon and panel geometry.
- Keep the preview local without account data, quota estimates or provider
  calls. Verify keyboard opening and dismissal, compact bounds, switching,
  private Wayland behavior and a review capture.

## Result and review

- Both preview entry points now open the separate IA panel. It shows the
  disconnected agent and unlinked subscription states.
- All fourteen Qt checks passed. Three isolated Hyprland runs verified the
  overlay's bounds, Escape, panel switching and launcher dismissal.
- Reviewed the [standalone capture](../../experiments/visual/straight-bar/preview-agent.png)
  and the [runtime audit](../audits/2026-12-04-straight-bar-wayland-host.md#ia-panel).
