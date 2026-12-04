# Active development round

- **Round** `straight-bar-live-clock`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans the isolated launcher focus and restoration experiment.
- **Comparison base** `1a422ed36d34618a318ba4b3ffa8566bd725b56e`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded work in the already authorized isolated prototype. Leave service integration and active desktop changes outside the round. [Workspace evidence](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-workspace-state).

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.

> OBS: Quando terminar publique e atualize tudo no github

## Plan and acceptance

- Bind the private runtime bar to the local system date and time at minute precision. Keep the synthetic Qt preview deterministic and retain the date-first layout and 12/24-hour switch.
- Check both formats, a live minute change and the existing geometry/focus controls before publishing. Then continue with a bounded launcher focus experiment in the same isolated environment.

## Result and verification

The [clock audit](../audits/2026-12-04-straight-bar-wayland-host.md#local-clock)
records live local time, a minute transition, both formats and the Portuguese
date. Private Hyprland passed the 26-unit reservation and focus checks.
Eight offscreen preview checks passed with zero failures or skips, including
midnight and noon formatting. The `SystemClock` binding is local to the
Wayland host. Remote main held the plan at `171ca9f` and the publication
instruction at `c328ac9` before the code changes.
