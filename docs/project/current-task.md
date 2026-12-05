# Active development round

- **Round** `island-notification-child-keyboard-access`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex checks keyboard access to exposed notification children in the compact visual preview.
- **Comparison base** `8bed7e3bde7faa72171ebcef22cf35137ab39d63`
- **Work branch** `main`
- **Authorization** Continue bounded work on the keyboard-focused synthetic visual laboratory. Publish progress and a recovery point before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Use actual Qt key events in the compact host to test whether Tab
   reaches a visible child notification and skips a collapsed group.
2. If needed, give exposed children a focus treatment and the same
   Enter and Space body toggle used for the group. Reveal the focused
   child's control area in the host viewport and restore focus to the
   group header when the child is hidden by collapse.
3. Check both compact host routes, selected offscreen scale factors,
   existing pointer behavior and the repository suite. Record the
   approved synthetic scope and the reviewed result.

## Last completed round

The [Dashboard busy-motion comparison](../visual/island-dashboard-experiment.md#paired-dashboard-busy-animations)
was delivered in `50df8f0` and reviewed in `8bed7e3`. The specification
records the profile ring difference at reappearance during a fetch.
