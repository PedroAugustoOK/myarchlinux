# Active development round

- **Round** `straight-bar-status-notifier-menus`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex connects app-provided tray menus to the independent tray surface.
- **Comparison base** `83c9db6d7633383418055c0bab3a341448f01389`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner authorized continued functionality and published handoff.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Plan and verification

- Open a registered app's menu from a menu-only row or the context action on
  a regular row. Keep primary activation on regular rows.
- Anchor the native menu to its row and dismiss it with its tray surface.
  Verify Escape, a native menu action, item removal and the bar reservation.
- Exercise the Qt routing and the actual menu protocol with generated
  StatusNotifier and D-Bus menu entries in the private Wayland session.
