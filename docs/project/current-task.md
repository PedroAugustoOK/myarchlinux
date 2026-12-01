# Active development round

- **Round** `island-notification-text-comparison`
- **Roadmap items** [V23-06 and V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `4c58233`
- **Work branch** `main`
- **Next actor and action** Codex isolates center-pill geometry and motion and checks whether the original and adapted components can be driven by the same inputs.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Drive the preserved notification delegate and the adapted body with the
same title, text width, font, baseline palette and no application artwork.
Stub the notification icon and progress geometry without service behavior.
Check compact and regular widths, short and elided content, matching
font metrics, and a visible render signal for both sides. Document
intentional discrepancies and scope before making any design claim.

## Result and review

The matched fixtures passed at widths 356 and 256 with short and long
content. Layout, typography and render samples were compared after
explicitly checking that each side painted text. The private Qt Quick
suite reported twelve passes each on OpenGL and Vulkan, with zero failures
or skips. Codex reviewed the fixture against the source and kept the
result limited to text in the controlled palette.
[Fixture and limits](../visual/island-transient-experiment.md#matched-notification-text-evidence).
