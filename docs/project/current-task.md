# Active development round

- **Round** `capture-selector-stdin`
- **Status** Authorized. Correction in progress.
- **Comparison base** `9154068218ff3f3849a45743f7efd0e9cd7ed684`
- **Previous round** [Capture recovery](https://github.com/PedroAugustoOK/myarchlinux/blob/9154068/docs/project/current-task.md).

> Ainda não funcina.
> Selecionei Texto e não apareceu a opção para copiar. Depois tente de novo e mensagem de "Uma captura já está em andamento" voltou a aparecer.

## Plan

The real Slurp process was blocked reading the open stdin pipe inherited from
Quickshell, with no selector layer. Correct non-input capture commands to use a
closed stdin. Recover the identified owned stuck process and reproduce the
actual open-pipe condition in isolated Hyprland. Verify the selector appears,
cancellation and consecutive calls release the lock, and simulated OCR copies
text. Deploy the reviewed helper with backup, verify the real session and
document physical end-to-end acceptance separately.
