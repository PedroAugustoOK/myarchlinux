# Active development round

- **Round** `straight-bar-statusnotifier-unavailable-state`
- **Roadmap item** [Straight-bar service pilots](../../ROADMAP.md#development-phases)
- **Status** `Ready for review`
- **Next actor and action** Codex confirms the published tray delivery and the standard regression before updating the session handoff.
- **Comparison base** `99f1fb51bff65aedd0b51ff561edce86da7ef565`
- **Work branch** `main`
- **Delivery** The commit publishing this entry adds the StatusNotifier load error label and its evidence.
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
empty native list. The full regression is in progress.
