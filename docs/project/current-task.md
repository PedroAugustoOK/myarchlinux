# Active development round

- **Round** `myarch-usable-desktop-first-pass`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `2d574f64518cf819184a6e3d4322bfe11eff7669`
- **Work branch** `main`
- **Next actor and action** Codex configures the three requested surfaces and the standalone Hyprland desktop, then verifies the local pilot.
- **Authorization** The owner directed the first usable desktop round and deferred Bluetooth investigation.

> Vamos verificar isso depois.
> Vamos fazer todas as configurações inciais do sistema para que ele seja 100% usável, mesmo que feio rsrs.
> Vamos começar configurando todas as nossas janela (applauncher, theme switcher, wallpaper switcher).
> Vamos fazer as configurações inciais do hyprland também

## Plan

- Use the installed application catalog from the existing launcher and expose
  the three requested surfaces through the Arch menu and Hyprland shortcuts.
- Restore separate theme and wallpaper windows. Apply selected MyArch
  palettes to the shell, display a chosen local image on all outputs, and
  remember these choices in the user's MyArch configuration.
- Configure the standalone Hyprland entry point to start the bar for that
  session and provide terminal, workspace, window and console controls.
  Keep it a manually launched session with the current TTY and SSH recovery.
- Verify the launcher, the two selectors, persistence and the initial
  bindings in isolated tests, then check the running notebook session.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/2d574f6/docs/project/current-task.md)
preserves the notebook, Bluetooth and MCP evidence.
