# Active development round

- **Round** `post-reboot-desktop-and-browser`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Comparison base** `f50c2948f38168ce93ca0de89e801c695fde455e`
- **Work branch** `main`
- **Next actor and action** Codex will start a manual Hyprland session and verify the browser installed by the owner.
- **Authorization** The owner asked to start Hyprland and configure the installed browser before working on the login screen.

> instalei o helium-browser pelo yay e reiniciei o sistema.
> Precisamos configurar nossa tela de login (greetd com visual quickshell/QT).
> Fiz um conceito de como poderia ficar essa tela de login, mas primeiro vamos iniciar o hyprland e configurar o browser.

## Plan

- Start the existing MyArch configuration in a transient session on the notebook seat. Preserve the tty1 console and the SSH connection.
- Identify the installed package that provides `helium-browser`, verify its default browser associations and launch it in Wayland.
- Record runtime and recovery evidence. The owner's login screen concept belongs to the next round.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/f50c294/docs/project/current-task.md) recorded the notebook locale repair.
