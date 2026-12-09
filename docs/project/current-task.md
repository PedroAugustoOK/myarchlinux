# Active development round

- **Round** `greeter-review-after-reboot`
- **Roadmap item** [Graphical login](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `109f8b6b9042c52a77fbf544c9d6e3a175bda37a`
- **Work branch** `main`
- **Authorization** The owner requested starting Hyprland and reviewing the login screen.

> reiniciei o notebook. Inicie o hyprland novamente e revise a tela de login.

## Plan

- Start the existing manual desktop on tty2 with tty1 and SSH available for recovery.
- Review the greeter implementation and test its account, power actions, animation and authentication behavior. Correct confirmed in-scope defects.
- Open the revised preview on the notebook, record checks and publish the review.

[Previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/109f8b6/docs/project/current-task.md).

## Review and verification

- The existing MyArch Hyprland session and bar started on tty2 after reboot.
  The original tty1 login and SSH remained available.
- The login preview previously used a fixed time. It now updates the clock
  each second. The preview identifies the current account and the notebook
  host name. The live greeter example reads the host name from procfs,
  because the minimal installation does not include the hostname binary.
- The power menu wraps within compact windows. The Qt test passed action
  confirmation and compact bounds, and the isolated greetd protocol test
  passed. Restart and shutdown were not executed.
- The revised preview was opened as a Wayland window on the notebook.
  The greetd and Cage packages remain absent, so physical authentication
  and logind power authorization remain pending.
