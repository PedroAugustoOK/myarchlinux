# Active development round

- **Round** `island-notification-history-keyboard-header`
- **Roadmap item** [V23-07 notification history behavior](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex adds keyboard access to the existing synthetic notification history header controls.
- **Comparison base** `f8f571ca1e6e5a57dd5f4677d583f0fbbe1d9e3e`
- **Work branch** `main`
- **Delivery** Pending implementation.
- **Authorization** Continued keyboard access work in the inert Island Visual v1 laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Make the existing Mute and Clear All header actions reachable with
   Tab and operable with Space or Enter. Retain their pointer behavior,
   unfocused appearance, and the existing synthetic clear-all snapshot
   and animation. Give focus back to Mute when a keyboard clear disables
   Clear All.
2. Check both compact host routes using real Qt key events. Confirm focus
   order, empty-history behavior and the disabled clear action. Exercise
   the existing pointer, history appearance and arrival-during-clear
   tests.
3. Document the measured scope. Keep real notification services and the
   individual history group controls outside this round.

## Last completed round

Compact Calendar keyboard navigation was published in `f9b4de6` and
reviewed in `f8f571c`.
