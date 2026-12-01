# Active development round

- **Round** `island-dashboard-contribution-wheel-routing`
- **Roadmap item** [V23-05](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired Dashboard contribution refresh-position round under V23-05. Compare what happens to a browsed grid when the in-memory dataset changes at the same length, grows, or is resized.
- **Comparison base** `a923fc3a2a7f3ad387f6448de9de1656a4c4cd16`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic Dashboard input and visual-state comparisons.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Apply actual Qt wheel events to matched isolated contribution grids.
Check vertical and horizontal wheel offsets and clamping at both
ends. In a short 320-unit Dashboard scene, exercise the lab's nested
wheel policy when the horizontal grid can move and at its boundary.

- Verify local horizontal motion holds the Dashboard position, and
  determine whether a blocked wheel event reaches the containing
  vertical view. Keep the existing colors, source policy and synthetic
  data. Correct a demonstrated local routing defect only if needed.
- Run focused differential and compact checks and the complete
  isolated suite. Report measurements and limits, then review and
  publish the result and verify the remote SHA.

## Result and review

The two grids agree on wheel offsets and endpoint clamping. In the
short compact Dashboard, a wheel moves the grid horizontally while
it can advance. At its right bound the containing Dashboard moves
vertically. [Wheel evidence](../visual/island-dashboard-experiment.md#paired-contribution-wheel-routing).

Codex reviewed the diff from the recorded base. The paired fixture
compares visible grids under equal inputs. The compact test covers
the lab's actual nested event route. Remote main held the plan at
`022b50487c8c30113dbad10e8af83b9af70ba595` before implementation.

## Verification

The focused Qt 6.12.1 offscreen/software differential and compact
checks each reported three passes with zero failures or skips.
The complete `python -m unittest discover -s tests -v` run reported
19 Python, 153 differential Qt, 148 integrated Qt and 18 compact Qt
passes, zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
