# Workspaces and gestures

[System module](../../../experiments/visual/hyprland/defaults/workspaces.lua) · Personal file `~/.config/hypr/workspaces.lua`

A three-finger horizontal gesture switches workspaces. The
[shortcut guide](../hyprland-keybindings.md#windows-and-workspaces) covers
the numbered workspaces, wheel navigation and the special workspace `magic`.
The system has no per-workspace gap policy. To remove the outside gap only on
workspace 2, add a workspace rule.

```lua
hl.workspace_rule({ workspace = "2", gaps_out = 0 })
```

Check `hyprctl workspaces` and compare a tiled window on workspaces 1 and 2.
Workspace rules have selectors. Keep general gap changes in [Look and feel](looknfeel.md).
