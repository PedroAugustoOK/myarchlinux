# Current task — Terminal bell and bar activity confirmations

- **Round** `terminal-bell-bar-activity`
- **Status** Authorized
- **Comparison base** `2a80f5f` on `main`
- **Next actor** Codex

## Owner instruction and authorization

> Remova esse som.
> Vamos deixar as confirmações visuais com cores padrão no na bar, não com a cor do tema ativo.
> Vamos criar uma corfirmação visual para a gravação de tela.
> Todas as configurações visuais devem aparecer no lado esquerdo do relógio, assim como o manter acordado.

Disable Foot's system bell. Give the existing stay-awake activity confirmation
a fixed color and add a fixed red recording confirmation beside it to the left
of the centered clock. Use the existing MyArch recording controller as the
source of truth, including startup, cancellation, errors, stop and shell
reload; do not report region selection as active recording. Keep unrelated
status icons and themes unchanged. Publish the plan before implementation.
Validate controller transitions and QML layout with isolated tests, validate
Foot settings, inspect deployed files and apply a reversible update to the
running shell where supported. Record verification, limitations and recovery.

The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/2a80f5f/docs/project/current-task.md)
records the terminal prompt and readability work.
