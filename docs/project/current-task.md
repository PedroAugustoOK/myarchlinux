# Active development round

- **Round** `shared-sharp-window-style`
- **Status** Completed for Sharp frame geometry. Physical review remains pending.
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

## Delivery and verification

The versioned Hyprland design module now sets Sharp rounding 0 and border 2.
Personal modules still load afterward. The Quickshell reads the effective
radius and border on startup and on the Hyprland `configreloaded` event,
and updates the common PanelFrame and TopBar. Events coalesce while a read
is active. Queries are read-only, bounded and validated. Errors retain the last
values or startup Sharp fallback. Internal controls retain their own shapes.
Rounded is not an implemented preset or a finished visual design.

The update is asynchronous between processes and cannot promise the same
rendered frame. Direct runtime changes without a reload event are not tracked.
Colors still follow their existing theme roles, and shadow, blur and opacity
are not synchronized across the two technologies.

The private Hyprland and Quickshell integration test passed for startup, bar,
tiled geometry, 62 shortcuts, user overrides, live changes to both radius and
border, actual common-panel and bar properties, auto-reload and recovery.
The Qt Quick preview passed 54 cases. An initial unittest invocation used the
wrong import path; discovery with `-s tests` passed. The actual compositor
reports rounding 0, border 2, scale 1, 36 pixels reserved, 62 bindings and no
configuration errors. The live adapter returned radius 0 and border 2, and the
shortcut window opened and closed through IPC. Physical appearance and exact
cross-process update timing remain unmeasured.

Backups are `/var/backups/myarch-hyprland/design-y5rw6zlv/design.lua` and
`/usr/local/share/myarchlinux/experiments/resource-backups/shortcut-window-jqgbladv/straight-bar`.
Before recovery compare and preserve later changes. Stage and atomically rename
the former to the installed Hyprland defaults/design.lua. For the shell, use
the [snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with the latter parent directory and `names = ('straight-bar',)`. Reload and
verify configuration errors, border, corners, bar and scale.

[Hyprland IPC events](https://wiki.hypr.land/ipc/) and
[Quickshell Hyprland raw events](https://quickshell.org/docs/v0.3.1/types/Quickshell.Hyprland/Hyprland/)
document the reload notification.
