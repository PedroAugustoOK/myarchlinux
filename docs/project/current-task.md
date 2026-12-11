# Active development round

- **Round** `shortcut-order-and-bind`
- **Status** Completed. Physical keyboard and window review remain pending.
- **Comparison base** `9bf7d34006f27f3757932f3aba2a2cbb7b55f093`
- **Previous round** [Hyprland modules](https://github.com/PedroAugustoOK/myarchlinux/blob/9bf7d34/docs/project/current-task.md).

> Coloque a bind Super + Ctrl + K para janela de atalhos. Também verifique se ela segue o as nova configuração do Hyprland.
> Também reorganize os itens da janela de atalhos para que eles fiquem em uma ordem mais harmoniosa e que faça sentido, atualmente estão soltos em ordem aleatória quase.

## Plan

Add the described system binding and order the live registered inventory by
function, keeping unknown personal bindings visible and user overrides intact.
Test ordering, current Hyprland precedence and live window updates in isolation.
Deploy the two reviewed files with private backups, preserve monitor scale and
verify the active session. Record recovery and remaining physical review.

## Delivery and verification

The default system binding toggles the shortcuts panel with Super+Ctrl+K.
The adapter reads registered compositor bindings, so personal overrides and
undescribed bindings remain visible. It sorts known Portuguese descriptions
by function and workspace number, followed by other entries. Custom descriptions
that happen to share a prefix may appear with that group.

Five inventory tests passed, including sanitization, unknown bindings and
ordering. The private Hyprland and Quickshell test passed with the new 62-entry
inventory, the old binding shapes, user overrides, automatic refresh, theme and
monitor precedence and window swap. The live compositor reported 62 unique
bindings, one new key combination, no configuration errors and scale 1.
IPC opened and closed the live panel, and the installed adapter returned all
62 entries. Physical key activation and visual review remain pending.

The two installed files match the repository. Previous installed copies are in
`/var/backups/myarch-hyprland/shortcut-order-a98ah4rc`. Restore the matching
relative files to the installation after comparing later changes, using staged
copies, then reload and check errors, bindings and monitor scale. The first
ordering test required updating its assumption about input order. No personal
configuration was edited.
