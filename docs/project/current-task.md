# Active development round

- **Round** `island-compact-music-keyboard-reach`
- **Roadmap item** [V23-02](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex exercises native focus traversal in the compact synthetic host after verifying this plan remotely.
- **Comparison base** `b7b2ffc525f1cd3a16e7abb8dfcbc6e930b8429d`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic keyboard checks. Preserve the native slider and host focus policies.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Open Music at 320 units through the center, right and Single lab
routes. Starting at scene focus, use Qt Tab events to observe native
Slider reachability without forcing its focus. If reached, check
local arrow-key seeking and verify that disabled media cannot seek.

- Record route and focus limits. Leave compositor focus, production
  services, and any focus policy changes outside this round.
- Run the focused compact check and full isolated suite. Review the
  scoped diff, publish evidence with the exact next action, and
  verify the remote SHA.
