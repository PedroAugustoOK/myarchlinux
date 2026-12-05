# Active development round

- **Round** `island-notification-child-keyboard-dismissal`
- **Roadmap item** [Compact geometry and input](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex exercises pending synthetic removals while the history model changes. Test two distinct dismissals before their animations settle and an arrival during one dismissal. Preserve the requested IDs across delegate lifetimes if the tests reproduce a loss.
- **Comparison base** `4db01079ce1e864c1105df852a8c4873a3b199f5`
- **Work branch** `main`
- **Delivery** `ffcb9d938ae9c3fb10c54dbcd88f8d2cf4f67230`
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

## Result

The [compact dismissal test](../visual/island-notification-center-experiment.md#keyboard-dismissal-of-a-grouped-notification)
reproduced the missing Delete action. Focused children now use the
existing removal mechanics. The group header retains focus through the
animated removal and regrouping when it survives. Mute receives focus
when the group becomes a standalone row. The check also preserves a
move to Mute during an animation and verifies the exact IDs after
each dismissal.

## Verification

The compact case passed in both routes at scales 1, 1.25, 1.5 and 2.
`python -m unittest discover -s tests -v` passed all 24 Python tests
in 134.072 seconds. Qt 6.12.1 offscreen/software reported 171
differential passes with the existing software-shadow skip, 149
integrated passes, 29 compact passes and 23 straight-bar passes. The
integrated pointer removal check passed. `git diff --check 4db0107`
passed.

## Review

The delivery matched remote `main`. Review checked the pointer
removal and compact keyboard passes and compared the revised code
with the recorded base. The new keyboard route shares the existing
removal animation, and its focus recovery covers active header and
Mute targets through the tested regrouping.
