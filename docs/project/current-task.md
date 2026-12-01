# Active development round

- **Round** `island-isolated-qt-deadline-headroom`
- **Roadmap item** [Visual specification and experimental validation](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Next actor and action** Codex reviews isolated test timings against the current deadlines after verifying this plan on remote main.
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
