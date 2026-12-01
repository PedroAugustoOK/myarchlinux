# Active development round

- **Round** `island-system-usage-selector-layout`
- **Roadmap item** [V32-05](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Comparison base** `475a98e`
- **Work branch** `main`
- **Next actor and action** Codex matches the synthetic selectors' visual inputs and popup row bounds.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Compare ThemedSelect's fixed padding, radius, row dimensions and open-state
contrast. Preserve the native ComboBox input and compact layout. Verify
popup rows fit the actual viewport, keyboard selection remains valid,
and model shrink closes a popup that is no longer applicable. Run the
focused selector and compact fixtures, then the full isolated suite.
