# Active development round

- **Round** `island-notification-group-reveal-timing`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex samples reversal of notification group clipping before expansion and collapse settle, using the stabilized paired fixture.
- **Comparison base** `735b2ef54e6b715ea28bd660280f1df42aa4af34`
- **Work branch** `main`
- **Delivery** `8d6b5d923e070ca2ea108c360752cfa226f164cc`
- **Authorization** Continue bounded, isolated visual development and publish the result and handoff before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Instrument the paired clipping case from the previous round. Record each
   trigger and each wrapper's first height change on a shared clock.
2. Compare geometric exposure against elapsed trigger time and elapsed
   time since each wrapper first moved. Use focused repeats and the full
   differential suite to assess the recorded opening gap.
3. Run the repository suite, record the observations and limits, and
   publish a reviewed handoff. Keep the work within the visual laboratory.

## Last completed round

The [paired child clipping evidence](../visual/island-notification-center-experiment.md#paired-notification-group-child-clipping)
was delivered in `604a0dd` and reviewed in `735b2ef`. The settled
endpoints repeated. The full differential run observed a larger opening
gap than the focused runs.

## Result

The [timing comparison](../visual/island-notification-center-experiment.md#reveal-timing-and-fixture-layout)
reproduced a large opening discrepancy even when the first height
changes were delivered in the same recorded millisecond. The old
fixture opened with a stale 39-unit source column despite its child
already measuring 98 units. Waiting for the source column to report
99 and the laboratory column to report 98 brought the sampled
exposure gaps below one unit in five isolated clipping runs, five
complete notification-history runs and the complete differential
suite. The changes are limited to fixture setup, tracing and evidence.

## Verification

`python -m unittest discover -s tests -v` passed all 24 Python tests
in 130.073 seconds. Qt 6.12.1 offscreen/software reported 167
differential passes with the existing software-shadow skip, 149
integrated passes, 26 compact passes and 23 straight-bar passes.
The differential suite completed in 38.973 seconds of Qt time.
`git diff --check 735b2ef` passed.

## Review

The delivery matched remote `main`. The published comparison and suite
log show that both wrappers start with their settled target heights
available. The earlier discrepancy was reproduced while that condition
was absent. The result supports the matched offscreen property motion
after layout and leaves interrupted movement open for a separate check.
