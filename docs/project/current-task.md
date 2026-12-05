# Active development round

- **Round** `island-notification-child-focus-on-resize`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Ready for review`
- **Next actor and action** Codex reviews the published resize correction and compact evidence.
- **Comparison base** `6af43f67501d3abf1208c45eb104405fd283d9a4`
- **Work branch** `main`
- **Delivery** The commit publishing this entry.
- **Authorization** Continue the isolated keyboard and geometry work. Publish the evidence and resumable state before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Focus a child notification with Tab and resize the open view in
   both host routes. Observe the focused row, visible bounds and
   activation before and after each resize.
2. If the focused row falls outside the effective viewport, use the
   history list's existing reveal behavior on viewport geometry changes.
   Keep focus with the current item and check the condition after
   focus has left the list.
3. Run focused compact scales and the repository suite and publish
   the reviewed result.

## Last completed round

The [compact grouped-child keyboard path](../visual/island-notification-center-experiment.md#compact-keyboard-access-to-grouped-notifications)
was delivered in `37b708d` and reviewed in `6af43f6`. Tab reaches
exposed children in both routes and collapse restores header focus.

## Result

The [focused resize check](../visual/island-notification-center-experiment.md#focus-during-history-viewport-resize)
reproduced an offscreen active child after height reduction. The history
list now reveals the focused child after viewport and row geometry
changes. The new test retains the row through height reduction, text
reflow at 320 units, activation and height restoration. It also confirms
that a child which has lost active focus does not scroll the list.

## Verification

The focused case passed at scales 1, 1.25, 1.5 and 2. The complete
`python -m unittest discover -s tests -v` run passed all 24 Python
tests in 133.388 seconds. Qt 6.12.1 offscreen/software reported 171
differential passes with the existing software-shadow skip, 149
integrated passes, 28 compact passes and 23 straight-bar passes.
`git diff --check 6af43f6` passed.
