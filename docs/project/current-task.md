# Active development round

- **Round** `myarch-graphical-greeter`
- **Roadmap item** [Graphical login](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `f9c43244a50c541f1a97e8920e3c276da9a823f0`
- **Work branch** `main`
- **Next actor and action** Review the open preview on the notebook, then run a supervised greetd, PAM and Hyprland handoff trial on a spare VT before configuring startup.
- **Authorization** The owner previously requested a greetd login screen with a Quickshell/Qt interface and supplied its visual reference after the desktop and browser round.

> Deixei o exemplo do que devemo atingit com o greetd e quickshell na pasta de Downloads.

## Plan

- Preserve the owner-supplied `GreetD.jpg` as design evidence and implement the layout with Qt Quick controls.
- Connect the greeter to Quickshell's greetd client. Use a fixed MyArch Hyprland session command after authentication and include a Cage-based configuration example.
- Verify an isolated UI and the real client against a private protocol fixture. Keep the active graphical session and recovery TTY available. A physical PAM and seat trial is a separate acceptance step before startup changes.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/f9c4324/docs/project/current-task.md) records the manual session and browser check.

## Result and verification

- Recreated the owner-supplied reference with a light frame, dark surface,
  italic clock, coral accent, hostname, greeting, masked entry and
  shutdown confirmation. The reference uses placeholders and is retained
  beside wide and compact Qt captures. [Reference and previews](../visual/greeter/README.md).
- The Quickshell candidate uses the existing greetd client module. A new
  login asks for the account name unless a preferred user is configured.
  It handles multiple PAM prompts and asks for the fixed MyArch Hyprland
  command after successful authentication. The example uses Cage on an
  explicitly selected VT and does not configure an initial auto-login session.
- The private socket test passed with Qt offscreen and with Cage 0.3.1
  on an isolated headless Wayland backend. It covered a rejected response,
  retry, an informational message, visible and secret questions, the command
  sent after success and clean exit after daemon acknowledgement. The
  wide and compact Qt renders verified masking and were visually inspected.
- Opened the standalone Qt preview as a native Wayland window in the
  existing notebook session on tty2. The real greetd daemon is absent
  on the host. Physical PAM login, seat handoff and power policy remain
  pending for the supervised trial.
