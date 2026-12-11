# Session environment

[System module](../../../experiments/visual/hyprland/defaults/envs.lua) · Personal file `~/.config/hypr/envs.lua`

Both cursor size variables start at 24. Set them together to keep cursor sizes
consistent across clients.

```lua
hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")
```

Environment variables are inherited by processes when they start. Check a
new session and newly launched clients. A reload cannot update the environment
inside an existing application. Keep application selections in the
[role preferences](applications.md).
