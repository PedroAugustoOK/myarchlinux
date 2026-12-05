# Active development round

- **Round** `island-dashboard-update-action-keyboard`
- **Roadmap item** [V23-05 Dashboard interaction and review](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex makes the existing synthetic Dashboard Updates action keyboard reachable.
- **Comparison base** `150b4fa0a5f137be54b3ca60a20d5f28556c2e46`
- **Work branch** `main`
- **Delivery** Pending implementation.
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
