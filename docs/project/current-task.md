# Active development round

- **Round** `island-notification-urgency`
- **Roadmap item** [V23-06](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Comparison base** `aa42695`
- **Work branch** `main`
- **Next actor and action** Codex implements and validates the synthetic urgency marker contract.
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
