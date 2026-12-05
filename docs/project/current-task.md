# Active development round

- **Round** `island-notification-pending-removal-lifetime`
- **Roadmap item** [Motion and interaction](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex reproduces pending-removal behavior when the synthetic history delegates rebuild.
- **Comparison base** `fb462669939788916b0427c7edc700c29b163674`
- **Work branch** `main`
- **Authorization** Continue the synthetic history laboratory work. Keep removal operations scoped to fictional entries and publish a recoverable checkpoint before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Reproduce two distinct dismissals before the animations settle and
   a synthetic history arrival during a dismissal. Verify which IDs
   survive and distinguish model lifetime from visual motion.
2. If a delegate rebuild drops a pending removal, keep that operation
   with the preview history until it settles. Preserve the duration,
   new arrivals, immediate reduced-motion behavior and focus recovery.
3. Run the focused lifetime and input cases and the repository suite.
   Publish the measured result and the next action.

## Last completed round

The [compact keyboard dismissal](../visual/island-notification-center-experiment.md#keyboard-dismissal-of-a-grouped-notification)
was delivered in `ffcb9d9` and reviewed in `fb46266`. Delete shares
the existing pointer removal path and recovers the tested focus state.
