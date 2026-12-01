# Active development round

- **Round** `qt-validation-timeout-diagnostics`
- **Tracking** [Validation baseline](../../PROJECT_STATE.md#validation-baseline)
- **Status** `Authorized`
- **Comparison base** `8c1e7b9`
- **Work branch** `main`
- **Next actor and action** Codex retains partial output when an isolated Qt runner times out.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Preserve completed and partial Qt runner output, with a clear bounded
timeout failure. Use the observed 18-, 59- and 23-second suite times
to give differential, integrated and compact runs headroom. Keep
their environment and assertions. Verify partial logging through a
disposable short timeout and run the complete suite. Update the
validation handoff with the new bounds.
