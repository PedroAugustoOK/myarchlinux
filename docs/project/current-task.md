# Active development round

- **Round** `island-notification-history-keyboard-header`
- **Roadmap item** [V23-07 notification history behavior](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a paired motion plan for the notification group chevron.
- **Comparison base** `f8f571ca1e6e5a57dd5f4677d583f0fbbe1d9e3e`
- **Work branch** `main`
- **Delivery** `a450b3c08fc4b369374a3d5d58f6472aa2a8ba41` on `origin/main`.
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

## Result

The [history header keyboard check](../visual/island-notification-center-experiment.md#compact-history-header-keyboard-controls)
passed in both preview routes at scales 1, 1.25, 1.5 and 2. It verifies
Mute, Clear All, focus return, and the arrival that survives an animated
keyboard clear. The pre-change control failed to reach Mute. The standard
regression command runs for review.

## Review

Compared the confirmed delivery with `f8f571c`. Both keys and pointer
clicks use the existing synthetic actions, and focus returns to Mute
before the pending clear disables the button. The delayed clear keeps
its captured ID set, so the newly arrived fixture entry is preserved.
The standard command passed 24 Python tests with 165 differential Qt
passes and the known software-shadow skip, 148 integrated Qt passes,
25 compact Qt passes and 23 straight-bar Qt passes. `git diff --check`
passed.
