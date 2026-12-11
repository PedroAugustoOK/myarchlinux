# Supplied Hyprland defaults

These eight Lua modules are derived from the owner's `MyArchHypr.zip`
(SHA-256 `76cf7ee59caa46ce441947f79eea29153f524cc19c8c849e8d0e67530b9c76d6`),
which splits the Hyprland example configuration supplied for this round.
Hyprland 0.57.2 is distributed under the accompanying BSD 3-Clause
[license](HYPRLAND-LICENSE). The source files retain their configuration values and window rules;
the MyArch layer owns the consolidated keybindings.

Modifications: converted the archive's `#` headings to valid Lua comments,
translated a few Portuguese comments to English, disabled the documented
`epic-mouse-v1` example device, and replaced example Kitty, Dolphin and
Hyprlauncher variables with the configurable MyArch application and launcher
interfaces. `defaults.lua` documents that interface instead of defining local
variables unavailable to other modules. The example keybindings were removed in the binding-consolidation round.
No machine-specific monitor ID is
included. `autostart.lua` contains only commented examples; the MyArch
Quickshell startup is in the separate integration layer.
