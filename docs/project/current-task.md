# Active development round

- **Round** `myarch-graphical-greeter`
- **Roadmap item** [Graphical login](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Comparison base** `f9c43244a50c541f1a97e8920e3c276da9a823f0`
- **Work branch** `main`
- **Next actor and action** Codex will build and verify an isolated Quickshell login candidate from the owner's reference.
- **Authorization** The owner previously requested a greetd login screen with a Quickshell/Qt interface and supplied its visual reference after the desktop and browser round.

> Deixei o exemplo do que devemo atingit com o greetd e quickshell na pasta de Downloads.

## Plan

- Preserve the owner-supplied `GreetD.jpg` as design evidence and implement the layout with Qt Quick controls.
- Connect the greeter to Quickshell's greetd client. Use a fixed MyArch Hyprland session command after authentication and include a Cage-based configuration example.
- Verify an isolated UI and the real client against a private protocol fixture. Keep the active graphical session and recovery TTY available. A physical PAM and seat trial is a separate acceptance step before startup changes.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/f9c4324/docs/project/current-task.md) records the manual session and browser check.
