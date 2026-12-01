# Active development round

- **Round** `island-compact-offscreen-fractional-scale`
- **Roadmap item** [V23-02](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a bounded Wallpaper Loader lifecycle diagnostic under V23-07. Reproduce the known incubation message under declared compact closure conditions and test clean teardown and subsequent reopening.
- **Comparison base** `f857f108698b623956f442c3205973a5d58ab5b2`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded isolated fractional-scale checks alongside the existing synthetic scale evidence.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Repeat the logical bounds matrix, Music keyboard, Dashboard wheel
and System Usage popup checks with requested ratios 1.25 and 1.5.
Confirm the Qt window reports each requested ratio. Record any
bounds or input failures with their condition.

- Keep application behavior and default scale 1 verification intact.
  Leave physical outputs and compositor integration separate.
- Run the complete standard suite, review scope and evidence, publish
  the result and next action, and verify the remote SHA.

## Result and review

Both isolated windows reported the requested fractional ratios.
The bounds matrix and the three selected interaction checks passed
at both ratios. The existing Wallpaper incubation messages recurred
during bounds traversal.
[Fractional evidence](../visual/island-compact-geometry.md#offscreen-compact-geometry-at-fractional-scales).

Codex reviewed the documented command, chosen cases and scope. The
standard 1× runner and application code remain outside the change.
Remote main held the plan at
`16ab86623e89e3c8ad936c35c9a8480458c0383a` before implementation.

## Verification

Qt 6.12.1 offscreen/software reported six focused passes at both
1.25× and 1.5× with zero failures or skips. The standard
`python -m unittest discover -s tests -v` run reported 19 Python,
163 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
