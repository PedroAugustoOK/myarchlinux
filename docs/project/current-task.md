# Active development round

- **Round** `island-dashboard-busy-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex starts a bounded keyboard round for visible child notifications in expanded groups. Check Tab reach, body activation and return to the group header if the child becomes clipped, in both compact host routes.
- **Comparison base** `6cf963b434319332d821fa760eda9f2765b3a5f7`
- **Work branch** `main`
- **Delivery** `50df8f0ad211dae500bbddc6eaeb5b375e2cc608`
- **Authorization** Continue the Dashboard and motion evidence within the isolated visual laboratory, and publish progress before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Inspect the pinned Updates and profile rotation and reset bindings.
   Compare angle samples with the laboratory under matched inert
   checking, updating and fetching states.
2. Check the Updates transition between busy states, both reduced-motion
   resets and the profile ring when the profile is unavailable. Record
   differences without altering presentation until evidence calls for it.
3. Repeat the focused comparisons, run the repository suite, and publish
   the reviewed evidence and next bounded action.

## Last completed round

The [notification reversal evidence](../visual/island-notification-center-experiment.md#reversing-a-partially-exposed-child)
was delivered in `3d57346` and reviewed in `6cf963b`. Both wrappers kept
their height at the second toggle and settled at the requested endpoint.

## Result

The [paired busy-motion tests](../visual/island-dashboard-experiment.md#paired-dashboard-busy-animations)
matched the visible Updates and profile angles at the sampled points.
The Updates mark continued through the change from checking to
updating. Both components reset when motion was disabled. When an
unavailable profile returned while its fetch remained active, the
reference ring carried its hidden rotation forward and the laboratory
ring restarted at zero.

## Verification

Five focused pairs passed. `python -m unittest discover -s tests -v`
passed all 24 Python tests in 132.170 seconds. The offscreen/software
Qt 6.12.1 suites reported 171 differential passes with the existing
software-shadow skip, 149 integrated passes, 26 compact passes and
23 straight-bar passes. `git diff --check 6cf963b` passed.

## Review

The delivery matched remote `main`. The comparison against the
recorded base and the suite log confirmed both named cases. The
profile difference is visible when an ongoing fetch outlasts a
temporary unavailable state. The published specification records
the measured return angle behavior for owner review.
