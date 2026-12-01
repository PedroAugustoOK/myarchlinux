# Active development round

- **Round** `island-notification-history-empty-fade`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired tray-row text round under V32-06. Load the preserved delegate with inert entries and compare enabled and disabled roles, compact elision and disabled click suppression.
- **Comparison base** `e39b9c8d8a964bbd9b28a8318868376ac6ede55c`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Compare local synthetic notification-history motion within Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Use the preserved source and the paired history fixture with inert
collaborators at 260 units. Change both in-memory histories together.
Compare the empty-state opacity through entry, exit and a mid-fade
reversal using multiple interior samples and settled visibility.
Check the lab's immediate endpoints when animations are disabled
before the input changes.

- Preserve the history model and clear timing. Fix a proven opacity
  issue only if it is local to the sampled empty presentation.
- Run the focused history fixture and full isolated suite. Record
  reference duration, tolerances and the exact next action.
- Review the complete diff, publish the result and verify remote main.

## Result and review

At 260 units the existing 250 ms OutCubic treatments agreed in
entry, exit and mid-fade reversal. The lab also completed both
endpoints immediately when animations were disabled before the
change. [History evidence](../visual/island-notification-center-experiment.md#paired-notification-history-empty-fade).

Codex reviewed the diff from the recorded base. The compare loop
requires changing interior opacity and settled visibility on each side.
The inputs use in-memory entries and the existing inert collaborators.
Remote main held the plan at
`173e0731e0d62e4b1fae747b6f498e15232f1c64` before implementation.

## Verification

Five focused Qt 6.12.1 offscreen/software repetitions reported three
passes each, including setup and cleanup, with zero failures or skips.
The complete `python -m unittest discover -s tests -v` run reported
19 Python, 122 differential Qt, 148 integrated Qt and 16 compact Qt
passes, zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
