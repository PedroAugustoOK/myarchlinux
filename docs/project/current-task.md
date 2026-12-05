# Active development round

- **Round** `straight-bar-launcher-live-session-pilot`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex builds and verifies the launcher-only pilot on the available Hyprland session.
- **Comparison base** `9fddc67ac8e1ff28488978f5b0b29ff7883ce08e`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner granted authority to continue integration and requested published continuation checkpoints near the five-hour usage limit.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Plan and verification

- Add a launcher-only entry point that reads the current XDG application
  catalog. Keep the existing bar host and disposable-profile path available.
- Reuse the native GIO desktop-entry adapter and keyboard-first panel. Pilot
  graphical spawn-based entries and report the limitations observed.
- Verify catalog and overlay behavior in the notebook's active Hyprland
  session and exercise graphical activation under a controlled test. Keep the
  live pilot reversible and document its invocation and stop command.
- Check the five-hour usage window if the current account exposes it. Publish
  verified milestones and a continuation checkpoint as work advances.
