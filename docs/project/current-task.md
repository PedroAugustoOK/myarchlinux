# Active development round

- **Round** `straight-bar-statusnotifier-unavailable-state`
- **Roadmap item** [Straight-bar service pilots](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex resumes V23-07 with the paired notification group fixture. At the same synthetic width and with matching synthetic child heights, sample the clipped child region during expansion and collapse, including intermediate height and visibility. Record the result before proposing changes.
- **Comparison base** `99f1fb51bff65aedd0b51ff561edce86da7ef565`
- **Work branch** `main`
- **Delivery** `d17d60da8f26e000fbd49f5b19a28939223e8e7e`
- **Authorization** Continue the existing opt-in tray experiment and validate its adapter failure state with private services.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Check the StatusNotifier panel in default preview mode, with the
   loaded service and an empty list, and with a deliberately unresolved
   adapter import in a disposable checkout.
2. If the explicit adapter error shows the preview message, identify the
   missing adapter in the panel and preserve the native empty-list case.
3. Confirm the message states in Qt and the private host. Rerun the live
   menu test on the fixture's private D-Bus and the repository suite.

## Last completed round

The differential Qt process deadline was adjusted in `c6ed7b9` and the
complete regression reviewed in `99f1fb5`.

## Result

The [private tray controls](../audits/2026-12-04-straight-bar-wayland-host.md#statusnotifier-adapter-import-failure)
reproduced the wrong preview text on explicit import failure and confirmed
three distinct messages after the fix. The private native-menu regression and
lint passed. The Qt fixture covers the new text and its transition to the
empty native list.

## Review and session checkpoint

The delivery SHA matched remote `main`. The default, native empty and
adapter error states were observed separately in the private host. The
native-menu check verified that dispatch and dismissal still work with
registered synthetic items. The load-error label applies to the explicit
adapter import and the tests ran outside the active desktop session.

`python -m unittest discover -s tests -v` passed all 24 Python tests in
138.166 seconds. Qt reported 166 differential passes with the existing
software-shadow skip, 149 integrated, 26 compact and 23 straight-bar
passes. `git diff --check` passed against the comparison base.

The five-hour Codex usage window reported 88% at the end of development.
Resume from the [paired chevron fixture](../../tests/qml/tst_notification_history.qml)
and the [group-motion evidence](../visual/island-notification-center-experiment.md#paired-group-chevron-rotation).
The height and clipping study is pending. The [visual quality gate](../visual/island-visual-quality-gate.md#current-island-visual-v1-gate)
still awaits owner review.
