# Active development round

- **Round** `straight-bar-repository-test-entry-point`
- **Roadmap item** [Reliability and maintenance](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex adds the existing straight-bar Qt suite to the standard repository test command.
- **Comparison base** `9e4224d2dd603e3a15ad17ff27a618e4e003e2ef`
- **Work branch** `main`
- **Delivery** Pending implementation.
- **Authorization** Continued maintenance of the existing experimental validation.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. The standard `python -m unittest discover -s tests -v` command currently
   discovers the desktop-entry helper tests, but omits the straight-bar Qt
   suite. Register the existing QML suite using the shared timeout and
   output wrapper. Keep the new runner independent of Quickshell, Hyprland
   and live services.
2. Set private HOME and XDG paths, offscreen software rendering and
   unavailable D-Bus addresses. Skip explicitly if the Qt 6 runner is absent.
   Verify isolated execution and the skip behavior, then run the complete
   repository command and record its Python and nested Qt counts.
3. Keep the private Wayland procedures as separate runtime evidence.

## Last completed round

The Wi-Fi adapter loader failure fix was published in `17dadbb` and
reviewed in `9e4224d`.
