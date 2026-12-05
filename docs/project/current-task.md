# Active development round

- **Round** `island-notification-child-keyboard-dismissal`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex checks and then wires Delete for an active child in the synthetic history preview.
- **Comparison base** `4db01079ce1e864c1105df852a8c4873a3b199f5`
- **Work branch** `main`
- **Authorization** Continue the keyboard-focused work with synthetic data and the existing removal path. Publish results and a resumable handoff before the session usage limit.

> Siga com o desenvolvimento e pare somente quando a o limite de cinco horas estiver perto de finazalzar.
> Fique de olho, no final atualize o repositório para eu poder continuar quando seu trabalho acabar.
> Você tem permissão total para fazer tudo.

## Plan

1. Reproduce a focused child ignoring Delete. Confirm the existing
   pointer removal lifecycle and the Clipboard Delete convention.
2. Reuse the child removal lifecycle for Delete. Keep a visible focus
   target through the timer and regrouping. If the group header
   disappears, use the existing Mute fallback. Respect an intervening
   move of keyboard focus.
3. Verify the intended IDs, both compact routes and the pointer
   regression, then run the repository suite and publish the review.

## Last completed round

The [history resize correction](../visual/island-notification-center-experiment.md#focus-during-history-viewport-resize)
was delivered in `c8e8082` and reviewed in `4db0107`. A focused child
remains reachable through height reduction and width reflow.
