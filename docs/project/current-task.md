# Active development round

- **Round** `clock-launcher-feedback`
- **Status** Authorized; implementation pending.
- **Comparison base** `353e47c40e8f05a1f210dba25fcedf01b659be51`
- **Previous round** [Bar icon states](https://github.com/PedroAugustoOK/myarchlinux/blob/353e47c/docs/project/current-task.md).

> Agora uma série de correções:
> Ao clicar no relógio ele fica com o texto colorido para sempre, mesmo depois de fechar o calendário.
> Remover o texto "iniciando" ao abrir um aplicativo no AppLauncher.

## Plan and acceptance

The owner authorizes these corrections and their deployment. Make clock text
follow the open calendar state rather than persistent focus while retaining a
visible keyboard focus cue. Remove only the launcher starting message; preserve
the in-flight guard, completion and failure feedback. Test mouse and keyboard
calendar open/close and launcher success, failure and duplicate activation with
fixtures. Compare installed files, save verified originals, apply directly,
verify reload and IPC, document recovery and physical acceptance, and publish.
