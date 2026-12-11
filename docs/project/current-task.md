# Active development round

- **Round** `capture-unstick`
- **Status** Authorized. Investigation and correction in progress.
- **Comparison base** `52a303464e57328d6f83d67ba111445a3d8c38ea`
- **Previous round** [Capture menu](https://github.com/PedroAugustoOK/myarchlinux/blob/52a3034/docs/project/current-task.md).

> Não dá para utilizar nenhuma opção depois de usar Texto. Aparece "Uma captura já está em andamento"

## Plan

Diagnose the actual capture process and recover the stuck operation. Reproduce
the failure with owned test processes. Ensure OCR terminates its region selector
and releases its lock if the freeze process exits, fails, or selection is
cancelled. Verify subsequent OCR and color actions, cleanup, errors, menu
routing and the real session. Deploy with backup and document remaining
physical acceptance and recovery.
