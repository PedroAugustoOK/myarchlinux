# Active development round

- **Round** `straight-bar-power-and-session-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `bd52255b7a3ec8f72acc4b54de82f796e2fabd0f`
- **Work branch** `main`
- **Delivery** Energy and battery panel, independent session menu, visual captures and design verification.
- **Next actor and action** Codex designs and implements both surfaces in the standalone Qt preview.
- **Authorization** The owner asked to continue the approved design track. The next bounded item is the paired energy and session reference set.

> podemos avançar

## Plan

- Adapt the owner's Energy and Battery and Session Menu references to the
  square frame, flat rows and lavender focus treatment.
- Give the energy surface illustrative charging and desktop states with a
  sample profile and charge limit. Put session actions in a separate
  keyboard-first menu, with confirmation for sign-out, restart and shutdown.
- Open the surfaces from standalone preview shortcuts. Keep state and actions
  simulated within the preview and keep the existing bar and Wayland host
  entry points intact.
- Test keyboard selection, confirmation, cancellation, compact scrolling,
  and transitions to the existing preview windows. Publish sample captures.
