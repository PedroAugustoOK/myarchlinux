# Active development round

- **Round** `island-transient-notification-hover-timing`
- **Roadmap items** [V23-06 and V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired transient horizontal drag round under V23-06. Start from the inert hover fixture, add an in-memory removal spy, and compare below-threshold snap-back and above-threshold dismissal under real Qt pointer input.
- **Comparison base** `6f94d14e21c822f65629b36078b68ea282cea174`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic transient timing and hover comparisons.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Use pointers in the existing source and lab transient fixtures to
measure entry hold, leave debounce and resumed timing. For the source
supply an inert lock and fixed remaining progress. In the lab verify
the local ratio holds under the pointer, holds immediately after exit
and progresses after the debounce.

- Record the timeout-state differences and preserve local policy.
  Leave a real notification provider and compositor input outside
  the fixture.
- Run focused and complete isolated checks. Review the diff, record
  evidence and the next action, publish and verify the remote SHA.

## Result and review

Both fixtures hold through pointer entry and the shared leave debounce.
The source reloads its fake remaining progress after one unlock.
The lab resumes its local countdown and displayed ratio.
[Hover timing](../visual/island-transient-experiment.md#paired-transient-hover-timing).

Codex reviewed the diff from the recorded base. All lock and progress
state is local to the fixture. The tests cover entry, the interior
of the debounce, release and resumed timing. Remote main held the
plan at `ebbd9902e1e89c9093d4ce24e318dfcb44c53e0b` before implementation.

## Verification

The Qt 6.12.1 offscreen/software transient fixture reported four
focused passes with no failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
161 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
