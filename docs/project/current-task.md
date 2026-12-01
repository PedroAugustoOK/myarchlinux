# Active development round

- **Round** `island-launcher-search-text-and-focus`
- **Roadmap item** [V32-06](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex compares the preserved ThemedSearchBar with the isolated synthetic Launcher after verifying this plan remotely.
- **Comparison base** `4d69755a87b0465a51dac48890bf294d2faa7724`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic visual and keyboard comparisons in Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare the preserved search component and the laboratory Launcher
field at 640 and 260 allocated units. Use the same placeholder
wording in the paired fixture. Compare input font, foreground,
placeholder color, contrasting surface and control bounds. Exercise
actual Qt focus and typing with a harmless synthetic query.

- Check normal typed-text and placeholder ink and report any retained
  palette or placement differences. Preserve the launcher intent
  boundary, placeholder wording, local marks and keyboard policy.
- Run the focused and complete isolated checks. Review the full diff,
  report evidence and scope, and name the exact next action.
- Publish the result on main and verify the remote SHA.
