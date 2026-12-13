# Desktop motion

**Status:** Accepted by owner direction.

> As animações devem ser fluidas e minimalistas. Essa será nossa filosofia.

Use short, restrained movement to show what changed. Keep input responsive
throughout. Prefer small distances, consistent timing and curves without
overshoot. Animate a shared indicator when selection moves. Use a continuous
backdrop and fading surfaces when replacing a shell panel.

Hyprland owns desktop window and layer fades. Quickshell owns movement inside
its surfaces. Avoid applying multiple fades to the same panel and keep
temporary visuals separate from input ownership. Validate transitions in
isolation and review the feel on the physical display before widening the
scope. The first pass is documented in the [animation guide](../project/hyprland/animations.md).
