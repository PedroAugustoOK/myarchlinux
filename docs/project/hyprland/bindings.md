# Keyboard and mouse bindings

[System module](../../../experiments/visual/hyprland/defaults/bindings.lua) · Personal file `~/.config/hypr/bindings.lua`

See the [complete list of shortcuts](../hyprland-keybindings.md) and the
[application roles](applications.md). To move the close action from Super+W
to Super+Q, remove the existing key first.

```lua
hl.unbind("SUPER + W")
hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Fechar janela" })
```

[Hyprland unbind](https://wiki.hypr.land/configuring/core/binds/#unbind)
matches the original key spelling and case, and removes all previous matches.
Two declarations for one key can both execute. Check `hyprctl binds` locally
or open **Configuração → Atalhos de teclado** in the central menu. Descriptions
appear in that window. Avoid putting private information in them.
