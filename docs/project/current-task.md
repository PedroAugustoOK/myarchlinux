# Active development round

- **Round** `straight-bar-notifications-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `bbef258b465366d6ce6b6f4dc271057342fc874b`
- **Work branch** `main`
- **Delivery** The independent Notifications design, captures and verification.
- **Next actor and action** Codex implements and verifies the new notifications surface.
- **Authorization** The owner asked to continue with the Notifications panel in the design phase.

> Perfeito. Podemos seguir para o painel de notificações.

## Plan

- Use the square reference for a compact list with timestamps, a preview
  Do Not Disturb state, and actions shown when a notification is expanded.
- Add a bell after Monitors, preserving the relative order of the existing
  status buttons. Use sample data for recent, archive, history and empty states.
- Integrate the shared panel with the Qt preview and experimental Quickshell
  host. Verify keyboard focus, compact width, panel switching and the
  read-through history flow. Publish review captures.
