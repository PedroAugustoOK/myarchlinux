# Active development round

- **Round** `qt-validation-timeout-diagnostics`
- **Tracking** [Validation baseline](../../PROJECT_STATE.md#validation-baseline)
- **Status** `Completed`
- **Comparison base** `8c1e7b9`
- **Work branch** `main`
- **Next actor and action** Codex incorporates the validated Island Visual v1 evidence and remaining acceptance choices into the reviewable visual specification.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Preserve completed and partial Qt runner output, with a clear bounded
timeout failure. Use the observed 18-, 59- and 23-second suite times
to give differential, integrated and compact runs headroom. Keep
their environment and assertions. Verify partial logging through a
disposable short timeout and run the complete suite. Update the
validation handoff with the new bounds.

## Result and review

The isolated Qt suites share a runner that preserves their output
and emits partial logs if they time out. Codex verified a forced
timeout with both output streams and an ordinary nonzero exit.
The measured suite durations informed the 30-, 75- and 45-second
limits. Existing assertions remain in each suite.
[Validation guide](CHATGPT.md#validation-environments).

The complete run reported 19 Python, 108 differential Qt,
148 integrated Qt and 16 compact Qt passes, zero failures and the
known differential software-shadow skip.

With both external Minflair inputs unavailable, the reduced run
reported 16 Python passes, three Python skips, 148 integrated Qt and
16 compact Qt passes with zero failures. The differential suite
skipped at its source prerequisite.
