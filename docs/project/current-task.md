# Active development round

- **Round** `island-notification-group-clipping`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex opens a bounded V23-07 timing round. In the paired clipping case, record the trigger and first height change for each wrapper on a shared clock. Compare samples against both the trigger and each wrapper's first movement in focused and complete differential runs before considering any presentation change.
- **Comparison base** `ad3e1a54a4656a570a197de56be0e464d8b17be5`
- **Work branch** `main`
- **Delivery** `604a0ddea073bfcff3650b1c6892c67728078664`
- **Authorization** Resume the published V23-07 handoff within the isolated visual laboratory.

> Veja o estado atual do repositório e retome o trabalho de onde paramos.

## Plan

1. Reuse the paired notification-history fixture and confirm that the
   source and laboratory have the same group width and synthetic child
   height. Identify each clipping item and child visibility contract.
2. Observe settled and intermediate clip heights and visibility in both
   directions under offscreen software Qt. Record differences before any
   proposal for presentation changes.
3. Repeat the focused comparison, run the repository suite, and
   publish the evidence and reviewed next action.

## Last completed round

The StatusNotifier failure state and session handoff are recorded at
`ad3e1a5`. The [paired chevron evidence](../visual/island-notification-center-experiment.md#paired-group-chevron-rotation)
is the starting point for this round.

## Result

The [paired clipping evidence](../visual/island-notification-center-experiment.md#paired-notification-group-child-clipping)
records five focused offscreen/software runs at 260 logical units.
The 98-unit synthetic child stayed effectively visible in QML as each
wrapper changed its exposed height. The source clip was one unit taller
when expanded because it includes a divider. The five focused runs had
opening and closing exposure gaps below one unit. The complete
differential suite observed an opening gap up to 12.99 units and a
closing gap below one unit. The result covers geometric clipping of
one child. The opening discrepancy needs timing evidence before a
presentation change can be evaluated.

## Verification

`python -m unittest discover -s tests -v` passed all 24 Python tests
in 138.714 seconds. On Qt 6.12.1 with offscreen software rendering,
the nested suites reported 167 differential passes with the existing
software-shadow skip, 149 integrated passes, 26 compact passes and
23 straight-bar passes. The differential suite completed in 40.379
seconds of Qt time. `git diff --check ad3e1a5` passed.

## Review

The delivery matched remote `main`. Review compared it with the
recorded base and checked the differential log and Minflair revision.
The new case verifies child identity, matched inputs, partial exposure
and settled endpoints. Motion gap values are observations from the
sampler. The larger opening sample needs timing evidence to establish
its cause. The visual quality gate still awaits owner review.
