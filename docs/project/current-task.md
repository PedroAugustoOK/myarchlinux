# Active development round

- **Round** `straight-bar-status-notifier-menus`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans a read-only NetworkManager Wi-Fi panel pilot.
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


## Result and review

- The opt-in tray now opens native menus for menu-only and regular entries
  through the documented input paths.
- The Qt suite passed all 20 checks. Three private Wayland and D-Bus runs
  verified native selection, Escape, panel switching, service removal and
  preservation of the bar reservation.
- Reviewed the [native menu capture and evidence](../audits/2026-12-04-straight-bar-wayland-host.md#native-statusnotifier-menus).
