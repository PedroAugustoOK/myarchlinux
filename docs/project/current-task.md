# Active development round

- **Round** `island-dashboard-quote-replacement-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex adds an in-memory replacement to the paired quote fixture after verifying the plan remotely.
- **Comparison base** `017bb037b28ec2baa1c6378752b31b7483a5d4f9`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic Dashboard motion comparisons.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Use actual Qt clicks and deterministic in-memory quotes. Sample the
source and lab fade-out and fade-in phases, quote replacement point
and settled opacity. Exercise a separate lab replacement interrupted
by disabling animations and verify a single completion.

- Preserve local quote state and avoid any operational service.
  Record timing differences and bounds of the comparison.
- Run focused and complete isolated checks. Review the recorded base,
  publish results and the next action, and verify the remote SHA.
