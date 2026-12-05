# Active development round

- **Round** `island-notification-pending-removal-lifetime`
- **Roadmap item** [Motion and interaction](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex checks the Clipboard panel in short compact windows. Verify that arrow navigation and resizing keep the selected synthetic row visible and that Enter delivers the matching local intent.
- **Comparison base** `fb462669939788916b0427c7edc700c29b163674`
- **Work branch** `main`
- **Delivery** `3724593a003a4bb7d7ace6c5219ee7569b6c6ed1`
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

## Result

The [pending removal checks](../visual/island-notification-center-experiment.md#pending-removals-across-regrouping)
failed in the prior preview when two removals overlapped or an arrival
rebuilt the target delegate. The panel now owns the animated removal by
ID, while the delegate consumes the panel's pending state. Both
requested removals complete, a new arrival survives, and pending
operations settle if motion is disabled or the panel is destroyed.

## Verification

The focused notification-history run passed seven Qt cases including
setup and cleanup. `python -m unittest discover -s tests -v` passed
all 24 Python tests in 134.743 seconds. Qt 6.12.1 offscreen/software
reported 171 differential passes and the existing software-shadow
skip, 153 integrated passes, 29 compact passes and 23 straight-bar
passes. `git diff --check fb46266` passed.

## Review

The delivery matched remote `main`. Review confirmed both earlier
failing cases, immediate settlement, teardown and the compact Delete
focus regression in the complete run. The dismissal timer now
survives a rebuilt delegate, and the resulting state is filtered
against the live synthetic history by ID.
