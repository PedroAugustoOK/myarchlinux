# Active development round

- **Round** `island-notification-group-reveal-reversal`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Ready for review`
- **Next actor and action** Codex reviews the paired reversal evidence and records the next motion comparison.
- **Comparison base** `5fbc74792c0345f3e78ffc0169ba1226c704fd2a`
- **Work branch** `main`
- **Delivery** The commit publishing this entry.
- **Authorization** Continue the documented V23-07 visual laboratory work and publish a recoverable handoff as the session usage limit approaches.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Reuse the stabilized paired notification group and reverse the
   transition while each wrapper is between its expanded and collapsed
   heights, in both directions.
2. Observe continuity at reversal, the direction of later movement and
   settled clipped exposure. Record any differences before proposing
   changes to the preview.
3. Repeat the focused comparison, run the repository suite, and publish
   the reviewed evidence and the next bounded action.

## Last completed round

The [timing follow-up](../visual/island-notification-center-experiment.md#reveal-timing-and-fixture-layout)
in `8d6b5d9` stabilized the source column before measuring. The review
at `5fbc747` confirmed sampled exposure gaps under one logical unit
across complete transitions in both directions.

## Result

The [reversal evidence](../visual/island-notification-center-experiment.md#reversing-a-partially-exposed-child)
covers both directions at an intermediate child exposure. The test
verifies continuity at the second toggle, intermediate heights toward
the new target, and settled exposure. The largest observed gaps in five
focused runs were 0.99 logical unit when reversing to closed and 0.57
when reversing to open.

## Verification

`python -m unittest discover -s tests -v` passed all 24 Python tests
in 130.870 seconds. Qt 6.12.1 offscreen/software reported 169
differential passes with the existing software-shadow skip, 149
integrated passes, 26 compact passes and 23 straight-bar passes.
`git diff --check 5fbc747` passed.
