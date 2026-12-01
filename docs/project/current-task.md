# Active development round

- **Round** `island-osd-capsule-trajectories`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `cf5e766`
- **Work branch** `main`
- **Next actor and action** Codex compares Music elapsed and duration text and compatible progress-track roles using inert inputs.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Use the existing paired center fixture with inactive notifications
and identical synthetic progress OSD. Compare intermediate capsule
width, progress and opacity on entry and exit. Verify idle geometry
and settling when reduced motion is selected during an exit. Run
the isolated complete suite and record scope and any observed
differences. Leave real OSD services and compositor behavior outside
the fixture.

## Result and review

The two capsules passed sampled entry and exit progress, width
interpolation and opacity. Codex verified the return to idle and
reduced-motion completion during an exit. The measured behavior
already matched the planned contract, so the delivery adds the
paired regression fixture and evidence.
[Evidence and scope](../visual/island-transient-experiment.md#paired-osd-capsule-trajectories).

The complete suite reported 19 Python, 109 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures
and the known differential software-shadow skip.
