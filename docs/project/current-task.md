# Active development round

- **Round** `island-dashboard-contribution-edge-fades`
- **Roadmap item** [V23-05](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans the contribution-card header comparison under V23-05 and V32-06. Use the paired fixture to isolate title and username typography, muted color and compact fit while retaining the local mark.
- **Comparison base** `53cb8b7357335debff2f090bb0c8c66e1b0f6fc6`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded visual comparisons using synthetic data in Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare the horizontal contribution-grid edge fades in the pinned
Dashboard component and preview using equal synthetic cells and
allocated widths. Use the existing paired contribution fixture.

- At 420 and 220 units check overlay width, side and visibility at
  the start, middle and end, including both four-unit thresholds.
- Check a fitting grid hides both overlays. Sample rendered edge cells
  to distinguish a visible overlay from an unobscured cell and record
  the source and lab gradient colors.
- Preserve the current laboratory fade palette for the owner to
  review if a difference is observed. Fix proven geometry or visibility
  issues in scope. Use synthetic states and the isolated Qt harness.
- Run the focused contribution fixture and complete validation suite.
  Review the diff from the comparison base, update the visual evidence
  and concise state, publish and verify the remote SHA.

## Result and review

At both widths the source and lab settle on the same 24-unit fade
bounds and four-unit visibility thresholds. Both hide the overlays
when the grid fits. The sampled edge pixels confirm the source uses
a translucent endpoint and the lab has stronger, opaque edge
contrast. The lab retains its palette for review.
[Evidence](../visual/island-dashboard-experiment.md#paired-contribution-grid-edge-fades).

Codex reviewed the diff from the recorded base and confirmed the
fixture uses the same accent cells and viewport width on both sides.
Raster controls compare cells at the same phase with the overlay
hidden and visible. The current change introduces no runtime logic
or service access. Remote main held the plan at
`2933cf8ca6d9a5d8bb2a8621f41eb824b941128d` before implementation.

## Verification

In Qt 6.12.1 offscreen/software with the pinned Git source and
inert imports, the focused contribution fixture reported four
passes with zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
114 differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
