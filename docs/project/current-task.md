# Active development round

- **Round** `island-dashboard-contribution-edge-fades`
- **Roadmap item** [V23-05](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex extends the existing paired contribution fixture after verifying this plan on remote main.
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
