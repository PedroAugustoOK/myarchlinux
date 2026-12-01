# Active development round

- **Round** `island-center-paired-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `8f91622`
- **Work branch** `main`
- **Next actor and action** Codex compares the two directions of notification replacement against the preserved animation.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Load the preserved center pill and the adapted partial center in the
existing offscreen Qt fixture. Supply the same idle clock and inert
panel inputs, and keep transient services inactive. Compare dimensions,
position and fades at fixed progress landmarks. Sample opening and
closing progress and check interruption, loader and closing completion.
Record the scope separately from host and compositor behavior.

## Result and review

The preserved and adapted center passed eight geometry landmarks in
both directions and the intermediate timing, interrupted close,
completion and loader checks. Codex reviewed fixture scope and made
the closing tests wait for the actual callback separately from the
numeric progress assertion. The comparison uses a synthetic panel and
inert transient inputs.
[Evidence and limits](../visual/island-center-expansion.md#paired-center-pill-motion).

The isolated full suite reported 17 Python, 52 differential Qt,
145 integrated Qt and 16 compact Qt passes with zero failures and the
known differential software-shadow skip.
