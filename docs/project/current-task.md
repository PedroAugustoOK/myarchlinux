# Active development round

- **Round** `island-dashboard-update-action-keyboard`
- **Roadmap item** [V23-05 Dashboard interaction and review](../../ROADMAP.md#defect-register)
- **Status** `Ready for review`
- **Next actor and action** Codex verifies the remote delivery and full regression run, then reviews update activation and focus order.
- **Comparison base** `150b4fa0a5f137be54b3ca60a20d5f28556c2e46`
- **Work branch** `main`
- **Delivery** The commit publishing this entry adds keyboard access to the synthetic Updates button.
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
