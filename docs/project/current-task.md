# Active development round

- **Round** `post-reboot-desktop-and-browser`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `f50c2948f38168ce93ca0de89e801c695fde455e`
- **Work branch** `main`
- **Next actor and action** The owner can share the login screen concept. Review it before the next greetd and Quickshell/Qt implementation round.
- **Authorization** The owner asked to start Hyprland and configure the installed browser before working on the login screen.

> instalei o helium-browser pelo yay e reiniciei o sistema.
> Precisamos configurar nossa tela de login (greetd com visual quickshell/QT).
> Fiz um conceito de como poderia ficar essa tela de login, mas primeiro vamos iniciar o hyprland e configurar o browser.

## Plan

- Start the existing MyArch configuration in a transient session on the notebook seat. Preserve the tty1 console and the SSH connection.
- Identify the installed package that provides `helium-browser`, verify its default browser associations and launch it in Wayland.
- Record runtime and recovery evidence. The owner's login screen concept belongs to the next round.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/f50c294/docs/project/current-task.md) recorded the notebook locale repair.

## Result and verification

- After reboot, Hyprland 0.57.2 started the existing MyArch configuration
  on `tty2` through the transient `myarch-manual-desktop.service`.
  Verified the active VT, the original login session on `tty1`, the
  SSH session, and the MyArch bar and background layer namespaces.
  The session can exit with Super+Shift+Escape. Ctrl+Alt+F1 switches to
  the original console. [Manual launch and recovery](arch-reinstall.md#try-the-myarch-hyprland-configuration).
- The installed package is `helcanium-bin` 159.0.8154.58-1. It provides
  `helium-browser` and registers `helcanium.desktop`. The AppLauncher
  catalog lists it as Helcanium. The package file check reported no
  missing files. [Helcanium upstream](https://github.com/lumexren/vulcanium#install-arch-linux--aur).
- Checked the live Hyprland environment with `xdg-settings` and
  `xdg-mime`. Helcanium was already selected for HTTP, HTTPS, HTML and
  XHTML. Opened a local HTTP test page through `xdg-open`; the request
  reached the test server and Hyprland reported a native Wayland window.
  The installed browser and default associations were retained.
