# Active development round

- **Round** `island-notification-transition`
- **Roadmap item** [V23-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `dbb7f35`
- **Work branch** `main`
- **Next actor and action** Codex selects the next bounded task. V23-06 body appearance and matched reference trajectories remain open.
- **Delivery** The commit that published this completed round.
- **Authorization** Continue bounded Island Visual v1 laboratory work within the approved scope.

> Continue o desenvolvimento do MyArchLinux. Siga até consumir quase todo o limite de cinco horas.

## Plan and acceptance

Compare the preserved Minflair transition with the lab's existing replacement
behavior. Apply the source timings to outgoing and incoming roles in both
directions without changing notification body layout, popup/OSD priority or
services. Use offscreen Qt tests to observe direction symmetry, the incoming
delay, interruption and animation-disabled completion. Preserve existing
gesture and overflow coverage. Run the full isolated suite, report limits of
the evidence and publish the review. V32-01, V23-04 and the shadow portion of
V23-07 still depend on a compatible isolated graphics path.

## Result and review

Both slot directions now use the reference's outgoing 150 ms and incoming
350 ms timing with a 30 ms pause before entry. In a burst, the visible slot
is retained when the intended incoming message is superseded before it takes
over. The synthetic body and priority logic are unchanged. Source differences
and remaining fidelity questions are in the [technical report](../visual/island-transient-experiment.md#v23-06-replacement-motion).

Codex reviewed the local diff against the source timings and exercised the
two directions, overlap, fast burst, reduced motion, dismissal and existing
gesture cases. Qt 6.12 offscreen/software reported 4 focused passes and 16
capture passes in a disposable export. The full `python -m unittest discover
-s tests -v` run reported 17 Python, 47 differential Qt, 141 integrated Qt
and 16 compact Qt passes with no failures and the known differential
software-shadow skip. Historical captures and preserved source are unchanged.
