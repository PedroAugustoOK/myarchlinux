# MyArch system defaults

[hyprland.lua](../hyprland.lua) defines the ordered list of modules. The
[configuration guide](../../../../docs/project/hyprland-configuration.md)
maps each category to its personal override, examples and recovery steps.

The original eight modules were adapted from the owner's `MyArchHypr.zip`
(SHA-256 `76cf7ee59caa46ce441947f79eea29153f524cc19c8c849e8d0e67530b9c76d6`),
which split the Hyprland example. Hyprland 0.57.2 is distributed under the
accompanying BSD 3-Clause [license](HYPRLAND-LICENSE).

MyArch corrected Lua headers, translated comments, omitted inactive examples,
split appearance and gestures by subject, separated window rules from shortcuts
and exposed rule handles for personal settings. The effective example options
and three window rules remain. MyArch supplies the bindings, startup hook and
theme integration. Application choices are resolved by role at launch.
