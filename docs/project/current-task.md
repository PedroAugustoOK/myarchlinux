# Active development round

- **Round** `island-tray-row-text-roles`
- **Roadmap item** [V32-06](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex pairs the preserved tray delegate with the preview row after verifying this plan on remote main.
- **Comparison base** `8aee342c5c5e73f71df9df1d91e238b626d86593`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded visual comparisons with inert menu entries inside Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare plain enabled and disabled row labels in the preserved
delegate and lab row, loading only inert fixture entries. Use equal
220- and 112-unit allocations and test the normal text role, muted
state, rendered ink and compact elision. Confirm disabled rows
suppress mouse activation and use enabled rows as a positive control.

- Preserve the observed disabled color for review if it differs.
  Keep existing icons, keyboard behavior and tray routing.
- Run the focused and complete isolated Qt checks. Record the
  measurements, limits and exact next action, review the diff,
  and verify the remote delivery SHA.
