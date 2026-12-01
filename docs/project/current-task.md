# Active development round

- **Round** `island-shadow-raster`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `b0e8241`
- **Work branch** `main`
- **Next actor and action** Codex refines the Dashboard contributions card in a bounded V23-05 round.
- **Delivery** The commit that published this completed round.
- **Authorization** Continue bounded Island Visual v1 laboratory work within the approved scope.

> Continue o desenvolvimento do MyArchLinux. Siga até consumir quase todo o limite de cinco horas.

## Plan and acceptance

Use the private OpenGL and Vulkan probe with controlled colors, geometry and
inert compositor flags to exercise the original and adapted IslandBackground.
Require a visible shadow outside the shape, disappearance when shadow is
disabled, and matching samples between both paths. Keep the direct offscreen
software skip and preview settings intact. Record shadow evidence separately
from Convex and cross-component motion, then publish the round.

## Result and review

The private fixture compares the preserved and adapted Island shadows
against a white background with matched radius, blur, spread and color.
Both enabled shadows darken the exterior, five matched samples agree
within two channel units, and disabling the effects restores the backdrop.
The [report](../visual/codex-shadow-diagnostics.md#private-wayland-island-shadow-comparison)
records the remaining Convex and motion work.

`python experiments/visual/preview/audit-wayland/probe.py` reported seven
passes on OpenGL and seven on Vulkan, with zero failures or skips.
Codex reviewed the positive effect control, disabled control, matched
inputs and isolated samples. The ordinary preview and full-suite runner
are unchanged. The full suite was last run in the Music round.
