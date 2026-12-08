# Active development round

- **Round** `myarch-usable-desktop-first-pass`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Ready for review`
- **Comparison base** `2d574f64518cf819184a6e3d4322bfe11eff7669`
- **Work branch** `main`
- **Next actor and action** The owner tries Super+Space, Super+Shift+T and Super+Shift+W in the running notebook session and reports the next daily-use gap.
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

## Result and verification

- The launcher uses the existing session application catalog and opens
  from Super+Space or **Aplicativos** in the Arch menu. **Aparência**
  opens independent theme and wallpaper windows. The themes recolor MyArch
  surfaces. The wallpaper window browses local images, checks that the
  candidate decodes and applies it to all active outputs. Preferences
  are stored in the user's MyArch configuration.
- The standalone Hyprland candidate starts the bar with the session.
  It provides keyboard bindings for the terminal, windows, workspaces,
  appearance controls and returning to the console. The live notebook
  showed both appearance layers opening and closing and retained SSH.
  The notebook's existing appearance choices were left in place.
- The isolated straight-bar suite passed all ten Python unittest entries
  and all 41 Qt cases. In a private Hyprland session, the actual startup
  hook mapped the bar and background, the application catalog started
  Kitty, and the two appearance actions saved a selected slate palette
  and local image. A fresh private session restored both preferences.
- Review confirmed this delivery covers the requested starting set.
  System-wide application theming and Bluetooth diagnostics are outside
  this round. [Session shortcuts](arch-reinstall.md#try-the-myarch-hyprland-configuration).
