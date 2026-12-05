# Active development round

- **Round** `straight-bar-status-notifier-pilot`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans native menus for registered tray items.
- **Comparison base** `83f6ea5db5f7ce245cd25cd8f1c4bc88c58b8b1b`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner granted authority to implement and verify integration rounds.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Plan and verification

- Preserve the single tray glyph and its motion. Add an opt-in StatusNotifier
  service to the existing independent tray panel. Show discovered entries,
  update on registration and removal, and connect their primary activation.
- Keep the fixture preview and its empty state. Mark menu-only entries as
  unavailable for activation. Native D-Bus menus are a follow-up round.
- Verify the list and activation in a private Wayland compositor and private
  session bus using generated test entries.


## Result and review

- The opt-in tray subscribes to the StatusNotifier catalog while keeping the
  existing disclosure and the standalone fixture empty state.
- Three isolated D-Bus and Wayland runs verified registration, icons, primary
  activation, menu-only behavior, removal and preservation of the reservation.
- All 20 Qt checks passed. [Capture and runtime evidence](../audits/2026-12-04-straight-bar-wayland-host.md#private-statusnotifier-tray-pilot).
