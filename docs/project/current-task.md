# Active development round

- **Round** `island-calendar-short-shell`
- **Roadmap item** [Compact geometry](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex exercises a long synthetic tray menu and submenu in a height-360 scene. Confirm the selected row stays reachable during keyboard navigation and when returning from the submenu.
- **Comparison base** `3463b2402cd1709dfba6da1278f6e3dd1c2dd009`
- **Work branch** `main`
- **Delivery** `d858fc4fda4488fa0bec921fa8d61b348c387190`
- **Authorization** Continue the compact synthetic visual laboratory work and publish a reviewed checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Reproduce the Calendar shell overflow with the complete month grid
   in view at widths 320 and 640 and height 360 in both host routes.
2. Fit the shell to the measured height by adjusting the outer spacing
   where needed. Preserve the calendar content sizes and navigation.
3. Verify selected scale factors, the 720-high control and the
   repository suite. Publish the reviewed result and scope.

## Last completed round

The [short viewport inventory](../visual/island-compact-geometry.md#short-viewport-inventory)
was delivered in `faeb314` and reviewed in `3463b24`. It observed
seven units of Calendar shell overflow in four height-360 cases.
The Calendar content fit in the measured scene.

## Result

The [short Calendar test](../visual/island-compact-geometry.md#calendar-shell-at-height-360)
reproduced the shell overflow. The host now uses available height
to reduce Calendar's outer padding as needed. Both tested widths
fit the full six-week grid and preserve Right and Home key navigation.
The 720-high control restores 16-unit padding, and the animated
resize back to 360 keeps Calendar focused.
The first complete run caught an unintended change to the 200-unit
interpolation fixture. The padding reduction now applies only when
the content fits the available shell budget.

## Verification

The focused Calendar passed at scales 1, 1.25, 1.5 and 2. The
72-observation audit passed and matched 68 previous bounds, with
the other four Calendar shells ending at y = 355. The standard
capture run passed nine Qt steps and produced seven valid
1280 × 720 PNGs in a disposable directory.

`python -m unittest discover -s tests -v` passed all 24 Python
tests in 136.451 seconds. Qt 6.12.1 offscreen/software reported
171 differential passes and the existing software-shadow skip,
153 integrated passes, 33 compact passes and 23 straight-bar
passes. `git diff --check 3463b24` passed.

## Review

The delivery matched remote `main`. Review confirmed the compact
Calendar and existing pill interpolation passes in the final
regression. The inventory confirmed both content sizes and the
corrected shell bounds. The focused short-window result applies to
heights that accommodate the complete calendar content.
