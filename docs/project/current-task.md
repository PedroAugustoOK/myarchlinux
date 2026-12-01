# Active development round

- **Round** `island-tray-row-text-roles`
- **Roadmap item** [V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a quality-gate reconciliation for Island Visual v1. Trace the stage 32 exit criteria to current evidence, distinguish satisfied synthetic criteria from open owner decisions and separately authorized runtime work, and preserve the historical baseline.
- **Comparison base** `8aee342c5c5e73f71df9df1d91e238b626d86593`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded visual comparisons with inert menu entries inside Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare plain enabled and disabled row labels in the preserved
delegate and lab row, loading only inert fixture entries. Use equal
220- and 112-unit allocations and test the normal text role, muted
state, rendered ink and compact elision. Confirm disabled rows
suppress mouse activation and use enabled rows as a positive control.

- Preserve the observed disabled color for review if it differs.
  Keep existing icons, keyboard behavior and tray routing.
- Run the focused and complete isolated Qt checks. Record the
  measurements, limits and exact next action, review the diff,
  and verify the remote delivery SHA.

## Result and review

The two rows agree on type metrics, normal foreground ink, compact
elision and enabled/disabled click routing. The existing brighter
disabled role in the preview remains a review choice.
[Tray evidence](../visual/island-tray-menu-experiment.md#paired-tray-row-text-roles).

Codex reviewed the complete diff from the recorded base. Source
inputs are inert. Both text samples share the same background; enabled
clicks serve as positive controls for the suppressed disabled clicks.
Remote main held the plan at
`da12d770e7b1d21adfc674e3d64b6d07ec6c1acc` before implementation.

The first complete run reached all four tray cases and failed the
older Music label fixture at its extra `waitForRendering` call after
the loader had settled. The fixture now uses its existing
`grabImage` and per-label ink assertions without that separate wait.
Five focused reruns of both cases confirmed the render and action
checks.

## Verification

The isolated Qt 6.12.1 offscreen/software tray fixture reported six
passes and zero skips. After the Music fixture synchronization
cleanup, five combined focused reruns reported nine passes each
with zero failures or skips. The final
`python -m unittest discover -s tests -v` run reported 19 Python,
128 differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
