# Active development round

- **Round** `island-wallpaper-card-title-border-roles`
- **Roadmap item** [V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a paired Wallpaper search-field round under V32-06. Compare the source ThemedSearchBar configured with the pinned gallery dimensions and text size against the lab selector at wide and compact allocations.
- **Comparison base** `fbe0eab255924563588b65a0756b401c2e829b7d`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic visual comparisons within Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare source and lab 240 × 162 cards without artwork. Inject
inert selection state and a fictional name. Check title size,
weight, bounds and ink and border geometry and color in settled
idle, hover and selected states.

- Record current palette differences for review. Leave artwork
  masks, production wallpaper services and the private RHI contract
  outside this software-rendered comparison.
- Run the focused and complete isolated checks. Review the scoped
  diff, update the evidence and handoff, publish and verify the
  remote SHA.

## Result and review

The paired cards agree on title typography, placement and sampled ink,
and on border dimensions and selected accent. The lab retains its
opaque idle and hover border roles for review.
[Wallpaper evidence](../visual/island-wallpaper-experiment.md#paired-wallpaper-card-title-and-border-roles).

Codex reviewed the diff from the recorded base. The source receives a
blank image path and in-memory selection. The offscreen sample covers
the title and border. The private mask probe has independent evidence.
Remote main held the plan at
`ed2b2c36ac9ce69e302b851ea5165efc8fb89b70` before implementation.

## Verification

Qt 6.12.1 offscreen/software reported three focused passes with zero
failures or skips. The complete `python -m unittest discover -s tests -v`
run reported 19 Python, 144 differential Qt, 148 integrated Qt and
16 compact Qt passes, zero failures and the known differential
software-shadow skip. `git diff --check` passed from the comparison base.
