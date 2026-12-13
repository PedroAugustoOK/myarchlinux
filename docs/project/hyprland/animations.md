# Animations

[System module](../../../experiments/visual/hyprland/defaults/animations.lua) · Personal file `~/.config/hypr/animations.lua`

The [desktop motion decision](../../decisions/0006-desktop-motion.md) sets the
direction for Hyprland and Quickshell. Hyprland workspace switches combine
opacity with travel of 6% of the output width over 180 ms. Application windows
open from 97% scale in 180 ms and close in 130 ms. Layer surfaces, including
the Quickshell panels and launcher, use matching 140 ms fades. The compositor
retains the outgoing image for the fade while input moves to the incoming
surface. Quickshell keeps one dismissal backdrop per output during the handoff
and moves the workspace marker over 180 ms. The new animation curve has no
overshoot. Previous named curves and the spring remain callable by personal
overrides.

To disable compositor animations while keeping the curves available, use

```lua
hl.config({ animations = { enabled = false } })
```

Check `hyprctl getoption animations:enabled` and `hyprctl animations`. For individual leaves, see
[Hyprland animations](https://wiki.hypr.land/configuring/core/animations/).
Quickshell transitions are separate.
