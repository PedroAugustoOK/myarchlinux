# Active development round

- **Round** `island-compact-offscreen-scale-two`
- **Roadmap item** [V23-02](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex runs a compact Qt software subset at verified offscreen scale 2 after remote plan verification.
- **Comparison base** `2475038685fcd34c9be77d0584503e79e52385fb`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded isolated geometry and interaction checks. Physical display and compositor integration require separate authorization.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Report the Qt window's observed pixel ratio and run the compact
bounds matrix plus selected keyboard, wheel and popup checks with
`QT_SCALE_FACTOR=2` in an isolated software-rendered window. Keep
the standard validation run at 1×. Report successes or concrete
differences as synthetic evidence.

- Preserve scope and runtime behavior. Record the command and
  boundary between logical geometry and physical integration.
- Run complete standard validation, review, publish the outcome
  and exact next action, and verify the remote SHA.
