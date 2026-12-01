# Active development round

- **Round** `island-notification-urgency`
- **Roadmap item** [V23-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `aa42695`
- **Work branch** `main`
- **Next actor and action** Codex refines the synthetic Dashboard quote transition.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Use the pinned Minflair no-application-icon path as the reference. Draw local
normal and critical markers, use its 16-unit top-aligned geometry, and retire
the measurement that only sized the old icon tile. Keep the synthetic app
label, actual-width text measurement, replacement motion, dismissal and OSD
priority. Verify both markers render, their geometry stays constant as text
wraps, and existing overflow and replacement checks pass. Preserve historical
captures and the upstream source.

## Result and review

The local normal and critical markers now occupy the fixed 16-unit reference
box with a 2-unit top inset. Their two rendered shapes are distinct. Codex
reviewed the pinned no-application-icon path and removed the old icon-only
premeasurement. [Evidence and limits](../visual/island-transient-experiment.md#v23-06-synthetic-urgency-markers).

Qt 6.12 offscreen/software reported eight focused and sixteen disposable
capture passes. `python -m unittest discover -s tests -v` reported 17 Python,
47 differential Qt, 143 integrated Qt and 16 compact Qt passes, with zero
failures and the known software-shadow skip. Original files and historical
captures were preserved.
