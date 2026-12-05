# Active development round

- **Round** `island-dashboard-update-action-keyboard`
- **Roadmap item** [V23-05 Dashboard interaction and review](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded provenance check for the known WidgetLoader property-cache warning.
- **Comparison base** `150b4fa0a5f137be54b3ca60a20d5f28556c2e46`
- **Work branch** `main`
- **Delivery** `476a962b2349564ceac0c493dc027093ea7177c4` on `origin/main`.
- **Authorization** Continued keyboard access work within the inert Island Visual v1 laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Expose the existing Updates/Check rectangle as a Qt button with access
   through Tab between the contribution grid and quote. Give the compact
   dashboard the same focus-reveal behavior for the Updates card.
2. Verify key and pointer activation of the same synthetic state
   transition, focus order in both directions and the focused button's
   mapped bounds. Preserve the unfocused update surface and status text.
3. Rerun the affected suites and compare the unfocused wide capture with
   the published crops. Leave package management and real update actions
   outside the visual laboratory.

## Last completed round

The compact grid and quote keyboard coverage was published in `7e42bb9`
and reviewed in `150b4fa`.

## Result

The [compact Dashboard test](../visual/island-dashboard-experiment.md#compact-dashboard-keyboard-controls)
verified Tab and reverse Tab, Enter, Space and pointer activation of the
synthetic update state in both host routes at scales 1, 1.25, 1.5 and 2.
The pre-change control skipped the button. Both unfocused wide crops
matched the review image after the change. The full regression run is
part of the delivery review.

## Review

Compared the confirmed delivery with `150b4fa`. The Qt button retains
the existing dimensions, colors, caption, synthetic state transition and
pointer activation. The compact test exercises both host routes and the
forward and reverse focus order. The paired wide raster metrics agreed
with the settled evidence. The standard suite passed 24 Python tests,
165 differential Qt tests, 148 integrated Qt tests, 23 compact Qt tests
and 23 straight-bar Qt tests, with one known differential software-shadow
skip. `git diff --check` passed.
