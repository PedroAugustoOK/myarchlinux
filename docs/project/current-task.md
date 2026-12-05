# Active development round

- **Round** `island-system-usage-short-selector-viewport`
- **Roadmap item** [System Usage selector contract](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex inventories settled panel bounds at 320 × 360 and 640 × 360 in the isolated preview. Use the result to pick the next bounded short-viewport defect.
- **Comparison base** `7726ea6e6b6b12e69a70de7a3ed9c6bf3ee9693d`
- **Work branch** `main`
- **Delivery** `2f40e8614a8bd2cec178d74580cf9fb94ff0fa1f`
- **Authorization** Continue the isolated, keyboard-focused laboratory work on the existing synthetic selectors. Publish evidence and a handoff before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Use Qt key events at 320 × 360 in both host routes. Check
   the panel bounds, Tab reach and visible popup for the lower GPU
   selector after navigating from the storage selector.
2. If necessary, constrain the stacked cards to a scrolling viewport
   and reveal the focused selector. Check that the selected synthetic
   GPU and focus survive the popup action and Resize path.
3. Verify the compact scales, standard System Usage cases and
   repository suite. Publish the reviewed scope and result.

## Last completed round

The [short Launcher action comparison](../visual/island-launcher-experiment.md#keyboard-actions-in-a-short-viewport)
was delivered in `9ab9ae7` and reviewed in `7726ea6`. The selected
action is visible after resize and animated row expansion.

## Result

The [short System Usage check](../visual/island-system-usage-experiment.md#keyboard-selectors-in-short-windows)
found panel overflow, then a popup beyond the compact scene after
the cards were constrained. The preview now scrolls to the focused
selector within the available host height and limits popups to
available space in that viewport. The real Qt key path reaches the
lower GPU selector, chooses the second synthetic GPU, retains it
through resize and returns to storage on reverse Tab.
The first complete run found a whitespace-sensitive static fixture
check after the scene component was formatted. The updated check still
requires the synthetic usage binding inside the System Usage component.

## Verification

The short selector case passed at scales 1, 1.25, 1.5 and 2. The
standard capture run passed 16 Qt steps and produced 14 dimension-
checked PNGs in a disposable directory. `python -m unittest discover
-s tests -v` passed all 24 Python tests in 135.799 seconds.
Qt 6.12.1 offscreen/software reported 171 differential passes and
the existing software-shadow skip, 153 integrated passes,
32 compact passes and 23 straight-bar passes. `git diff --check
7726ea6` passed.

## Review

The delivery matched remote `main`. Review confirmed both the
short selector case and the standard selector and popup-resize
cases. The static fixture check still requires the synthetic
binding and the existing restricted-import checks passed.
