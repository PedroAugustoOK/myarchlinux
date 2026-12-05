# Active development round

- **Round** `island-tray-short-menu-viewport`
- **Roadmap item** [Synthetic tray keyboard navigation](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex checks the synthetic Wallpaper gallery at 320 × 220. Verify selected card and title bounds after resizing, keyboard scrolling and delivery of the corresponding synthetic wallpaper ID.
- **Comparison base** `a044a35b8640a03f4197fbfaf6cf6dad5bafede5`
- **Work branch** `main`
- **Delivery** `5f35314aeb7fe24e3ae6a070c0102ab7a73e9fc9`
- **Authorization** Continue the keyboard-focused preview laboratory with inert tray actions. Publish evidence and a resumable checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Measure a long synthetic tray menu and its submenu when the
   window shrinks to height 360 in both host routes. Use Qt keys
   to follow and activate the selected rows.
2. If needed, constrain the menu height while retaining its
   existing scroll and selection behavior during resize and return
   from the submenu.
3. Repeat the focused scales, run the repository suite and
   publish the reviewed outcome.

## Last completed round

The [Calendar shell correction](../visual/island-compact-geometry.md#calendar-shell-at-height-360)
was delivered in `d858fc4` and reviewed in `a044a35`. The short
shell fits and the complete month grid retains its dimensions.

## Result

The [long tray check](../visual/island-tray-menu-experiment.md#long-tray-menus-in-short-windows)
found shell overflow and a hidden parent row on return from a
submenu after a height-only cap. The tray now fits its host
viewport and reveals the selection after the column places its
rows. The test selects the submenu's last row, restores the
parent on Back and verifies an inert nested activation with Enter.

## Verification

The compact case passed at scales 1, 1.25, 1.5 and 2 in both
routes. The standard tray capture fixture passed ten Qt steps and
produced eleven dimension-checked PNGs with distinct menu states.
`python -m unittest discover -s tests -v` passed all 24 Python
tests in 137.044 seconds. Qt 6.12.1 offscreen/software reported
171 differential passes and the existing software-shadow skip,
153 integrated passes, 34 compact passes and 23 straight-bar
passes. `git diff --check a044a35` passed.

## Review

The delivery matched remote `main`. Review confirmed both the
standard long menu test and the new short-window return path. The
captured standard menu states retained their expected dimensions,
and the new compact test drove the inert nested action by keyboard.
