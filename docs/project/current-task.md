# Active development round

- **Round** `island-transient-horizontal-drag`
- **Roadmap item** [V23-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired transient upward-gesture round under V23-06. Use the existing inert drag fixture to compare an upward movement that crosses the threshold while the pointer remains inside the notification.
- **Comparison base** `db9fa48da1c2b6bfd826370c86ad12f94b0abd3c`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic notification pointer and motion comparison.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Use the paired 380-unit notification fixture with no real provider.
Send actual Qt horizontal drags visibly below and above the declared
quarter-width threshold. Observe held displacement, snap-back and
settled notification state with an inert source-removal spy.

- Preserve the local policy and report any input or lifecycle
  difference. Keep vertical gestures and compositor input outside
  this round.
- Run the focused and complete isolated suites, review the scoped
  diff, publish verification and the next action, and verify the
  remote SHA.

## Result and review

Both fixtures move while the pointer is held. The below-threshold
drag returns to zero with the notification active. The longer drag
dismisses. The source removes one in-memory entry and the lab
completes its local removal. [Horizontal drag evidence](../visual/island-transient-experiment.md#paired-transient-horizontal-drag).

Codex reviewed the diff from the recorded base. The fixture checks
held displacement before release and the distinct local completion
signals. Remote main held the plan at
`bf5c7a766e896b63b33b5eff7b60b04ec38edc15` before implementation.

## Verification

The focused Qt 6.12.1 offscreen/software drag test reported three
passes without failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
162 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
