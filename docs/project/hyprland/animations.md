# Animations

[System module](../../../experiments/visual/hyprland/defaults/animations.lua) · Personal file `~/.config/hypr/animations.lua`

The [desktop motion decision](../../decisions/0006-desktop-motion.md) sets the
direction for Hyprland and Quickshell. Hyprland workspace switches combine
opacity with travel of 6% of the output width over 180 ms. Application windows
open from 97% scale in 180 ms and close in 130 ms. Layer surfaces, including
the Quickshell status panels and launcher, fade in over 90 ms and out over
80 ms. Hyprland shares these timings across layer surfaces, so third-party
layers also use them unless a personal override changes them. The compositor
retains the outgoing image for the fade while input moves to the incoming
surface. Quickshell keeps one dismissal backdrop per output during the handoff
and moves the workspace marker over 180 ms. The new animation curve has no
overshoot. Previous named curves and the spring remain callable by personal
overrides.

The installed shell exposes **Aparência → Animações**. Before an explicit
choice it reads the compositor's current enable switch at startup and on
configuration reload. An explicit choice
is stored in the shell's desktop settings and applied to both the project
Quickshell transitions and Hyprland's `animations:enabled` switch; it is
reapplied after compositor configuration reloads. The menu reports a failure
if the compositor cannot be queried or updated. It does not rewrite personal
Hyprland configuration or replace its curves. The preference does not control
animations inside third-party applications, the greeter, or animated wallpaper
playback; it does disable the project wallpaper crossfade.

The tray application's menu uses an 85 ms eased list entrance and directional
submenu handoff. Its surface height adjusts over 90 ms. The compositor owns
the layer fade and briefly scales the tray drawer and app menu from 94%.
The app menu waits for a short quiet interval in its asynchronously supplied
entries before mapping, with a 240 ms maximum wait for empty or slow menus.
An experimental accent trail was removed after owner review;
the owner chose fast, simple motion without elaborate effects.
Disabling animation finishes an active list or wallpaper transition immediately;
input and functional hover delays remain available.

To disable compositor animations manually while keeping the curves available, use

```lua
hl.config({ animations = { enabled = false } })
```

Check `hyprctl getoption animations:enabled` and `hyprctl animations`. For individual leaves, see
[Hyprland animations](https://wiki.hypr.land/configuring/core/animations/).
Manual compositor changes alone do not update an explicitly saved shell
preference; choose the desired state in the Appearance menu instead.
