# Active development round

- **Round** `island-music-progress-hover-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans the paired notification-history empty-state fade under V23-07. Use the existing synthetic history fixture to sample visible opacity on entry, exit and reversal.
- **Comparison base** `ef4a36e15534309483d0d776e83ba4623efb009d`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic Music visual comparisons and compatible refinements in Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare the source and lab track-height transitions on pointer entry
and exit with animations enabled. Sample multiple interior heights
and their elapsed times, compare the declared duration and easing,
and check the immediate geometry with lab animations disabled.

- Align a demonstrated track-motion difference if it can be fixed
  locally. Preserve native handle travel and seek routing.
- Run the focused Music fixture and full isolated suite. Record
  conditions, tolerances and evidence limits.
- Review the diff from the base and publish the result and exact next
  action. Verify the remote SHA.

## Result and review

The paired trace exposed the lag from the linear hover interpolation.
The lab now uses the source's 150 ms OutQuad track transition. The
fixture compares pointer entry and exit at four progress landmarks
and checks immediate endpoints with lab motion disabled.
[Evidence](../visual/island-control-music-experiment.md#paired-music-track-hover-motion).

Codex reviewed the diff from the recorded base. The duration and
easing are source findings. The timed fixture records track height
at runtime with a 24 ms comparison tolerance. Native handle geometry
and seek plumbing remain separate. Remote main held the plan at
`7d46a9e8ba64a596f827bbd8ed1dfaaec90b6394` before implementation.

## Verification

Five focused repetitions of the Qt 6.12.1 offscreen/software motion
test each reported three passes, including setup and cleanup, with
zero failures and zero skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
121 differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
