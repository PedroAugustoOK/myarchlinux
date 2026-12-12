# Workspaces and gestures

[System module](../../../experiments/visual/hyprland/defaults/workspaces.lua) · Personal file `~/.config/hypr/workspaces.lua`

A three-finger horizontal gesture switches workspaces. The
[shortcut guide](../hyprland-keybindings.md#windows-and-workspaces) covers
the numbered workspaces, wheel navigation and the special workspace `magic`.
Super+Page Up and Super+Page Down cycle backward and forward through numbers
1–10, including 1 → 10 and 10 → 1. Both dedicated Page keys and keypad
Page Up/9 and Page Down/3 are bound; the keypad bindings use XKB physical
keycodes 81 and 89 and work regardless of Num Lock. They use the active
monitor's regular workspace and the supplied modulo rule even if its number is outside 1–10;
if no active monitor or workspace is available they do nothing. The existing
Super+mouse wheel navigation is unchanged.

The system has no per-workspace gap policy. To remove the outside gap only on
workspace 2, add a workspace rule.

```lua
hl.workspace_rule({ workspace = "2", gaps_out = 0 })
```

Check `hyprctl workspaces` and compare a tiled window on workspaces 1 and 2.
Workspace rules have selectors. Keep general gap changes in [Look and feel](looknfeel.md).
