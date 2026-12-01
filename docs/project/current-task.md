# Active development round

- **Round** `island-clipboard-text-removal-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired Wallpaper card title and border comparison under V32-06. Use the preserved card with inert state and an empty artwork path to observe idle, hover and selected roles in the isolated software renderer.
- **Comparison base** `0df06efb7c669f6440867c09d4b335549e0c9945`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic Clipboard motion and lifecycle comparisons.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Exercise the preserved text-only delegate and lab row at 260 units.
Measure intermediate height, opacity, horizontal displacement and
scale through a synthetic removal. Compare settled completion and
check that the lab removes only the requested ID.

- Use in-memory data and an inert delete signal on the source.
  Preserve the existing model, timer and icon semantics. Record
  any measured timing or placement differences.
- Run focused and complete isolated checks, review the diff, and
  publish the results and next action with a verified remote SHA.

## Result and review

The 260-unit fixture observed matching intermediate height, opacity
and scale within tolerance. The source content stayed near x zero
while the lab row slid right. The inert source emitted the requested
full line. The lab removed only the target ID and preserved the next
entry. [Clipboard motion evidence](../visual/island-clipboard-experiment.md#paired-clipboard-text-removal-motion).

Codex reviewed the diff from the recorded base. The measurement covers
the live row before completion and checks the actual synthetic history
afterward. Remote main held the plan at
`f7e659aed5b7ad7440aa8fb86e271f103ef45700` before implementation.

## Verification

Five focused Qt 6.12.1 offscreen/software Clipboard reruns reported
five passes each, with zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
141 differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
