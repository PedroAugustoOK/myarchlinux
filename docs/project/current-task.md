# Active development round

- **Round** `shared-sharp-window-style`
- **Status** Authorized, implementation in progress.
- **Comparison base** `74fe5a109445f4fe04e4760f39323fb19cedb596`
- **Previous round** [Floating bar](https://github.com/PedroAugustoOK/myarchlinux/blob/74fe5a1/docs/project/current-task.md).

> Agora vamos definir os dois tipos de designs que as janelas podem ter (Sharp ou Rounded), primeiro vamos trabalhar somente nas sharp. Tanto as janelas do Quickshell e Hyprland devem ter as mesma configurações e serem atualizadas juntas ao mesmo tempo. Como vamos fazer isso funcionar com a nossa configuração do hyprland padrão?

## Plan

Set the Sharp baseline in the versioned Hyprland design module. Keep personal
modules last. Synchronize the outer frame width and corner radius of Quickshell
surfaces with the effective Hyprland configuration on startup and reload,
without overriding user files. Retain theme-specific color behavior and
internal control shapes. Rounded is a future design, with no preset or selector
in this round. Test reload, user overrides and existing surfaces in private
Wayland before a reversible live installation. Document synchronization,
limitations, rollback and remaining physical review.
