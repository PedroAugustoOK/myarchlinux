# Active development round

- **Round** `straight-bar-agent-panel-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex implements and verifies the independent IA panel.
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
