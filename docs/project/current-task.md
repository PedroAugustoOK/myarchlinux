# Active development round

- **Round** `island-paired-pill-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `2420367`
- **Work branch** `main`
- **Next actor and action** Codex compares matched original and adapted notification text metrics and rendering.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Extend the paired Qt fixture beyond endpoints. Sample original and adapted
left and right progress during the same opening and closing intervals.
Require multiple intermediate samples, agreement within a declared
tolerance and preserved interruption completion. Deliberately alter one
fixture duration to check that the comparison can detect a mismatch.
Run the full suite and record the scope and limits of the evidence.

## Result and review

Both sides passed the paired open and close comparison at 0.06 progress
tolerance, with multiple interior samples and verified completion.
Changing the adapted left opening duration to 100 ms yielded an
observable difference above 0.20. Codex reviewed the actual sampling,
the negative control and the existing interruption coverage.
[Fixture limits](../visual/island-left-pill-experiment.md#paired-motion-samples).

The full offscreen suite reported 17 Python, 48 differential Qt,
145 integrated Qt and 16 compact Qt passes with zero failures and the
known software-shadow skip.
