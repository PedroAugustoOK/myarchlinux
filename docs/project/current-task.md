# Active development round

- **Round** `island-clipboard-short-keyboard-viewport`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex checks the synthetic Launcher under short window heights. Verify that the expanded keyboard-selected action is inside the list when resizing and that Enter delivers the matching inert intent.
- **Comparison base** `e703b2bcfc16fbfefbedeae0b25c969acbdb5673`
- **Work branch** `main`
- **Delivery** `75e05a401b746726bb2763692c44b3e406b27f2d`
- **Authorization** Continue bounded work in the isolated keyboard-focused visual laboratory and publish a resumable checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Use actual Qt arrows at 320 logical units wide to select synthetic
   rows, shrink the scene height and inspect the panel and selection bounds.
2. If the host clips the panel, cap the viewport height and retain the
   selected row when the viewport resizes. Preserve the existing
   synthetic text selection, search and matching Enter intent.
3. Verify both compact host routes and selected scale factors, run
   the repository suite and publish the reviewed result.

## Last completed round

The [pending notification removal correction](../visual/island-notification-center-experiment.md#pending-removals-across-regrouping)
was delivered in `3724593` and reviewed in `e703b2b`. Removal now survives
delegate rebuilds and preserves newly arrived entries.

## Result

The [short Clipboard check](../visual/island-clipboard-experiment.md#keyboard-navigation-in-a-short-viewport)
found that the panel overflowed a 320 × 360 scene and a height-only
cap left the selected row offscreen. The preview now clamps the
panel to the host height and reveals the keyboard selection after
viewport resizing. The compact tests verify selection, search and
the matching text intent in both routes at four scale factors.
The first complete run also found a selection reveal call after
Enter had closed the panel. The handler now returns directly after
processing Enter.

## Verification

The focused case passed in both routes at scales 1, 1.25, 1.5 and 2.
The existing keyboard copy and mode-switch case passed without the
context error. `python -m unittest discover -s tests -v` passed all
24 Python tests in 135.277 seconds. Qt 6.12.1 offscreen/software
reported 171 differential passes with the existing software-shadow
skip, 153 integrated passes, 30 compact passes and 23 straight-bar
passes. The standard Clipboard capture fixture passed nine Qt steps
and produced ten dimension-checked PNGs in a disposable directory.
`git diff --check e703b2b` passed.

## Review

The delivery matched remote `main`. Review confirmed the compact
viewport and existing keyboard-copy cases passed in the final run.
The initial regression's invalid-context error did not recur after
the Enter handler returned before revealing the list. The standard
capture sizes were verified separately.
