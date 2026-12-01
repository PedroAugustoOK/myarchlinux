# Active development round

- **Round** `island-compact-offscreen-scale-two`
- **Roadmap item** [V23-02](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a bounded fractional Qt scale check under V23-02. Repeat the selected offscreen geometry and input checks at verified 1.25× and 1.5× ratios and record any rounding differences.
- **Comparison base** `2475038685fcd34c9be77d0584503e79e52385fb`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded isolated geometry and interaction checks. Physical display and compositor integration require separate authorization.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Report the Qt window's observed pixel ratio and run the compact
bounds matrix plus selected keyboard, wheel and popup checks with
`QT_SCALE_FACTOR=2` in an isolated software-rendered window. Keep
the standard validation run at 1×. Report successes or concrete
differences as synthetic evidence.

- Preserve scope and runtime behavior. Record the command and
  boundary between logical geometry and physical integration.
- Run complete standard validation, review, publish the outcome
  and exact next action, and verify the remote SHA.

## Result and review

The isolated Qt window reported pixel ratio 2. The logical bounds
matrix and selected Music keyboard, Dashboard wheel and System Usage
popup cases passed. [Scale evidence](../visual/island-compact-geometry.md#offscreen-compact-geometry-at-scale-two).

Codex reviewed the diff from the recorded base. The fixture logs
the observed ratio. The runner's default remains 1× and the 2×
run uses isolated software rendering. Remote main held the plan at
`ef3788d4c3e1bb56356d0f83d52c02551aa8a9ca` before implementation.

## Verification

Qt 6.12.1 offscreen/software at the observed 2× ratio reported six
focused passes, zero failures and zero skips. The
[scale evidence](../visual/island-compact-geometry.md#offscreen-compact-geometry-at-scale-two)
lists the selectors and reproduction environment. The standard 1×
`python -m unittest discover -s tests -v` run reported 19 Python,
163 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
