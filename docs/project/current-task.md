# Active development round

- **Round** `island-wallpaper-short-gallery`
- **Roadmap item** [Compact geometry](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex resumes the short Wallpaper comparison in the private CPU-backed Wayland fixture. Run the [existing OpenGL and Vulkan controls](../visual/island-wallpaper-experiment.md#private-wayland-validation), then exercise the 320 × 220 gallery to check the resized mask, selected border and title against the software evidence.
- **Comparison base** `d1114bce44af636a840c50d36e14fe8ac916a197`
- **Work branch** `main`
- **Delivery** `d92dfa70c37ac5a13f22ccc11e5d759f8464f214`
- **Authorization** Continue isolated preview geometry and keyboard validation using the existing synthetic assets. Publish the reviewed state before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Select a wallpaper with Qt keys, resize to 320 × 220 and
   inspect the selected card's shell, title and image bounds in
   both host routes.
2. If the gallery overflows, fit the card geometry within the
   host while preserving its proportions and keeping the search
   field and selected card reachable. Check horizontal realignment
   after the card size changes and the selected synthetic intent.
3. Repeat on selected software-rendered scales, verify the standard
   gallery and repository suite, and publish the reviewed evidence.

## Last completed round

The [long tray viewport work](../visual/island-tray-menu-experiment.md#long-tray-menus-in-short-windows)
was delivered in `5f35314` and reviewed in `d1114bc`. The tray fit
the shorter windows and recovered the visible parent row on return.

## Result

The [short gallery case](../visual/island-wallpaper-experiment.md#short-gallery-keyboard-bounds)
reproduced vertical overflow and a horizontal selection offset when
the card size changed. The gallery now reduces the cards proportionally
within the host height and positions the selection relative to the
ListView origin. The focused software tests cover the selected card,
ready image, title, query and expected local activation in both routes.

## Verification

The compact case passed in both routes at scales 1, 1.25, 1.5 and 2.
A disposable short capture was inspected at 320 × 220. The standard
capture fixture passed nine Qt steps and produced nine dimension-
checked PNGs. `python -m unittest discover -s tests -v` passed
all 24 Python tests in 139.004 seconds. Qt 6.12.1 offscreen/software
reported 171 differential passes and the existing software-shadow
skip, 153 integrated passes, 35 compact passes and 23 straight-bar
passes. `git diff --check d1114bc` passed.

## Review and session checkpoint

The delivery matched remote `main`. Review checked the compact
Wallpaper case and the existing search and keyboard case in the
complete run. The short capture shows the selected border, artwork
and title inside the shell. The short evidence uses the software
renderer. The private CPU-backed effect check is the next step.

The five-hour usage window reported 89% before this handoff was
published. The Island Visual v1 quality gate awaits owner review.
