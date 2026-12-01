# Active development round

- **Round** `island-calendar-paired-pointer-roles`
- **Roadmap item** [V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired transient notification hover pause and resume round under V23-06 and V23-07. Use the existing replacement fixture with an inert lock/progress model to measure pointer entry and the common leave debounce.
- **Comparison base** `c6c36472c566e9e1033c11ef765de65958a934de`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded Calendar visual and pointer measurements with a fixed synthetic date.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Using the November 2026 pair, compare actual next/previous clicks
and wheel month movement through the December–January boundary.
Compare hover fill for an ordinary day, an adjacent-month day and
the fixed current day, plus weekday and title roles.

- Keep the controlled calendar date and existing pointer policy.
  The source's live-time reset is outside the comparison.
- Run focused and complete isolated checks. Review and publish
  evidence, exact next action and verified remote SHA.

## Result and review

Both Calendar fixtures navigate the year boundary through actual
clicks and wheel events. The sampled ordinary, adjacent-month and
current-day hover roles agree, as do the weekday and title roles.
[Calendar evidence](../visual/island-calendar-experiment.md#paired-calendar-pointer-and-hover-roles).

Codex reviewed the diff from the recorded base. The fixture fixes the
date and avoids the source's live-time reset. Remote main held the
plan at `67ad8f2a978f0f9f191e6717abec0c5a0682d9fd` before implementation.

## Verification

The focused Qt 6.12.1 offscreen/software Calendar suite reported four
passes with zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
160 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
