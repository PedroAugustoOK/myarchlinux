# Active development round

- **Round** `island-launcher-short-action-viewport`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex checks the synthetic System Usage panel in a 320 × 360 scene. Verify Tab reach and popup selection for the lower GPU card when the stacked cards exceed the available height.
- **Comparison base** `c47f9b21e29fb93b668bc87951055a658f704770`
- **Work branch** `main`
- **Delivery** `9ab9ae75905f7d843740f7d19fa95f24671e3b9d`
- **Authorization** Continue the isolated visual and keyboard work. Keep the Launcher intents synthetic and publish a resumable checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Expand an action list with the keyboard, select a secondary
   action, and resize to a short window. Test both host routes.
2. If the panel overflows, constrain the list to the host height.
   Reveal the selected action, including when its expanded result
   is taller than the available list. Verify Enter delivers the
   matching inert intent.
3. Repeat at selected scales, check the normal Launcher geometry and
   repository suite, and publish the reviewed outcome.

## Last completed round

The [short Clipboard viewport](../visual/island-clipboard-experiment.md#keyboard-navigation-in-a-short-viewport)
was delivered in `75e05a4` and reviewed in `c47f9b2`. Resize keeps the
keyboard-selected row visible, and Enter returns after closing the panel.

## Result

The [short Launcher case](../visual/island-launcher-experiment.md#keyboard-actions-in-a-short-viewport)
reproduced panel overflow and a clipped selected action after a
height-only cap. The panel now fits the short host, and the list
reveals the selected action after column layout and row expansion.
The test drives the second Workshop Browser action with actual Qt
keys before and after resizing, and verifies the inert intent.

## Verification

The focused action case passed in both routes at scales 1, 1.25, 1.5
and 2. `python -m unittest discover -s tests -v` passed all 24 Python
tests in 135.514 seconds. Qt 6.12.1 offscreen/software reported 171
differential passes and the existing software-shadow skip, 153
integrated passes, 31 compact passes and 23 straight-bar passes.
The normal Launcher capture run passed ten Qt steps and produced
eleven dimension-checked PNGs in a disposable directory.
`git diff --check c47f9b2` passed.

## Review

The delivery matched remote `main`. Review checked the short action
case and the existing Launcher keyboard case in the complete run.
The compact second action is visible after resize and re-expansion,
and Enter delivers its inert intent. The standard captures retained
their expected dimensions.
