# Active development round

- **Round** `island-system-usage-selector-layout`
- **Roadmap item** [V32-05](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `475a98e`
- **Work branch** `main`
- **Next actor and action** Codex compares the preserved and adapted Convex layer shadow in private Wayland.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Compare ThemedSelect's fixed padding, radius, row dimensions and open-state
contrast. Preserve the native ComboBox input and compact layout. Verify
popup rows fit the actual viewport, keyboard selection remains valid,
and model shrink closes a popup that is no longer applicable. Run the
focused selector and compact fixtures, then the full isolated suite.

## Result and review

Codex reproduced the popup row exceeding its viewport by eight units and
verified the corrected delegate width. The selectors use the source
geometry inputs and local active styling. Closing on model shrink leaves
a valid selection. [Technical report](../visual/island-system-usage-experiment.md#v32-05-selector-surfaces-and-popup-bounds).

The focused System Usage and compact popup checks reported nine and
three passes. Full offscreen validation reported 17 Python, 47
differential Qt, 145 integrated Qt and 16 compact Qt passes, with no
failures and the known direct-offscreen shadow skip.
