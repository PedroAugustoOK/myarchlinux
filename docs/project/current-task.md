# Active development round

- **Round** `island-notification-item-removal-motion`
- **Roadmap item** [V23-07 notification history motion](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded plan for keyboard expansion of synthetic notification groups.
- **Comparison base** `683eaf45847fb294b16977b64fa9e5ebe3a75e0d`
- **Work branch** `main`
- **Delivery** `bca699cec519bdf153894ccd4a5591a89876abf8` on `origin/main`.
- **Authorization** Continued synthetic history and motion work inside the isolated visual laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Load the pinned original notification item with inert dependencies and
   compare it to the local item under one common fixture. Measure local
   translation, height, opacity, scale and the synthetic completion call.
2. Check whether a second click can still expand the laboratory item
   during removal. If reproduced, disable its input for the removal
   interval and verify the original click-before-removal and completion
   behavior.
3. Record measured source and lab behavior separately. Preserve the
   laboratory's distinct expansion action before removal. Run focused
   and repository regression checks.

## Last completed round

The paired chevron motion was published in `3d96113`, its pointer check
was updated in `e8abadb`, and both were reviewed in `683eaf4`.

## Result

The [paired removal probe](../visual/island-notification-center-experiment.md#individual-notification-removal)
measured five runs and a separate source-animation control. The
affected pointer test reproduced expansion during removal and passed
with the guard. The fixture completion removed the intended item only.
The full standard regression run is in progress for review.

## Review

Compared the confirmed delivery with `683eaf4`. The property samples and
the disposable preconfigured animation are documented separately. The
source had no effective local x shift under these anchors in the sampled
state. The lab guard preserves its ordinary expansion action and lets the
existing callback remove the intended notification. The standard command
passed 24 Python tests, 166 differential Qt tests with one known shadow
skip, 149 integrated Qt tests, 25 compact Qt tests and 23 straight-bar
Qt tests. `git diff --check` passed.
