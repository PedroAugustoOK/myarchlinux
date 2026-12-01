# Active development round

- **Round** `convex-layer-shadow-comparison`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `bb0af24`
- **Work branch** `main`
- **Next actor and action** Codex measures paired left-pill trajectories with the existing differential fixture.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Use the existing private Wayland fixture with matched synthetic geometry,
fill and shadow inputs. Verify a positive exterior layer effect, a negative
disabled case and matching samples across original and adapted ConvexShape.
Keep the ordinary preview and all host behavior unchanged. Record any
renderer differences and distinguish this component from the full Convex host.

## Result and review

Both variants visibly shaded the same sampled exterior and restored it
when shadow was disabled. Five samples agree within two red-channel
units. Codex reviewed the matched inputs, layer state, positive effect
and negative control. [Evidence and limits](../visual/codex-shadow-diagnostics.md#private-wayland-convex-layer-comparison).

`python experiments/visual/preview/audit-wayland/probe.py` reported eight
passes each on OpenGL and Vulkan. The ordinary preview and preserved
source are unchanged.
