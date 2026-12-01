# Active development round

- **Round** `island-wallpaper-loader-lifecycle-diagnostic`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a compact Wallpaper-to-Launcher-to-Clipboard focus handoff check under V23-07. Queue the two input panels during the Wallpaper close and verify that the latest settled panel owns typing.
- **Comparison base** `da74b497fef000b31177857eaf5d015f42ad9850`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue a bounded isolated Loader lifecycle investigation.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

In a 320-unit offscreen lab scene, close Wallpaper immediately,
at Loader readiness and after a gallery delegate becomes ready.
Verify clean teardown in each case and recovery of focus, query,
selection and a visible synthetic card on reopening. Associate
any incubation message with its reproduced test condition.

- Leave warning handling and runtime policy in place unless the
  bounded fixture reproduces a functional failure. Preserve the
  existing suspend decision for capture reproducibility.
- Run focused and complete isolated checks. Review and record the
  next action, publish and verify the remote SHA.

## Result and review

All three compact close phases cleanly reopen and recover focus,
selection, query and the visible synthetic card. Three focused runs
reproduced the incubation messages in the two ready cases between
first teardown and reopened readiness. Runtime handling stays in
place. [Diagnostic evidence](../visual/island-wallpaper-experiment.md#bounded-wallpaper-loader-lifecycle-diagnostic).

Codex reviewed the diff from the recorded base. The case checks
positive state after reopening and distinguishes phase observations
from root cause. Remote main held the plan at
`03cb3e748416aa4dcbe9a301a288ce3a964d94f0` before implementation.

## Verification

Three focused Qt 6.12.1 offscreen/software runs reported five passes
each and zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
163 differential Qt, 148 integrated Qt and 21 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
