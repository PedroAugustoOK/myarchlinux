# Active development round

- **Round** `island-isolated-qt-deadline-headroom`
- **Roadmap item** [Visual specification and experimental validation](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired Music metadata round under V32-06. Use the preserved MiniMusicWidget with inert media state and compare title, artist, and the empty metadata fallbacks at the corresponding lab allocations.
- **Comparison base** `cca41b6a5750c7f5b2a9711f7c6e882e7746fa74`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Maintain bounded isolated verification for Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Review recent successful differential, integrated and compact Qt
timings against the current limits. Increase the differential
allowance only if the expanded fixture suite has materially
reduced timing margin. Preserve exit, skip and partial-output
behavior, and keep all checks bounded.

- Record recent observed timings and chosen limits in the validation
  guide. Keep application code and isolation settings outside scope.
- Run the Qt runner diagnostic unit checks and the complete isolated
  suite. Review, record the next visual comparison, publish and verify
  the remote delivery.

## Result and review

The latest four completed runs reported 25.4–26.3 seconds in Qt for
the expanded differential fixture. Its previous 30-second process
limit left under four seconds of margin in the slowest sample.
The differential limit is now 40 seconds. Integrated and compact
limits remain 75 and 45 seconds. [Timings and runner behavior](CHATGPT.md#validation-environments).

Codex reviewed the diff from the recorded base. The only execution
change is the differential runner deadline. Failure propagation,
expected software-shadow skip and timeout logs keep their existing
semantics. Remote main held the plan at
`4f5b0ba2280869f56e001925e32fe1d528e3d6d3` before implementation.

## Verification

`python -m unittest discover -s tests -p test_qt_runner.py -v` passed
both status and partial-output checks. The complete isolated
`python -m unittest discover -s tests -v` run with Qt 6.12.1
offscreen/software reported 19 Python, 148 differential Qt, 148
integrated Qt and 16 compact Qt passes, zero failures and the known
software-shadow skip. Qt reported 26.3, 59.0 and 22.8 seconds for
the differential, integrated and compact suites respectively.
`git diff --check` passed from the comparison base.
