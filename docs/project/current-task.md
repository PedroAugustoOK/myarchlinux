# Active development round

- **Round** `island-notification-child-focus-on-resize`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex checks the focused child during compact notification history resizes.
- **Comparison base** `6af43f67501d3abf1208c45eb104405fd283d9a4`
- **Work branch** `main`
- **Authorization** Continue the isolated keyboard and geometry work. Publish the evidence and resumable state before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Focus a child notification with Tab and resize the open view in
   both host routes. Observe the focused row, visible bounds and
   activation before and after each resize.
2. If the focused row falls outside the effective viewport, use the
   history list's existing reveal behavior on viewport geometry changes.
   Keep focus with the current item and check the condition after
   focus has left the list.
3. Run focused compact scales and the repository suite and publish
   the reviewed result.

## Last completed round

The [compact grouped-child keyboard path](../visual/island-notification-center-experiment.md#compact-keyboard-access-to-grouped-notifications)
was delivered in `37b708d` and reviewed in `6af43f6`. Tab reaches
exposed children in both routes and collapse restores header focus.
