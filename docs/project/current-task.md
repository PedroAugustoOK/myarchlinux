# Active development round

- **Round** `island-dashboard-profile-statistics`
- **Roadmap items** [V23-05 and V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `2bc4959`
- **Work branch** `main`
- **Next actor and action** Codex samples matched Music visualizer geometry and motion with inert level inputs.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Compare the synthetic statistics with the pinned profile fixture.
Use the source-derived row height, spacing, label/value typography
and separate local mark geometry. Exercise both the four-row state
and a synthetic state without the commit count at regular and
compact widths. Preserve scrolling and verify that the featured
repository follows the shortened list without overlap.

## Result and review

Both widths passed the row, color and text measurements. Removing
the optional statistics row moves the featured card by 32 units while
preserving the gap. Codex reviewed the visible label ink, source
matching and disabled external interactions.
[Evidence and scope](../visual/island-dashboard-experiment.md#v23-05-matched-profile-statistics).

The complete isolated suite reported 17 Python, 86 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures and
the known differential software-shadow skip. The disposable Dashboard
capture reported six passes.
