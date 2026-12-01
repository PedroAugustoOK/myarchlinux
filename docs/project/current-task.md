# Active development round

- **Round** `island-music-progress-seek-mapping`
- **Roadmap items** [V23-02 and V32-06](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex extends the paired inert Music fixture with off-center pointer and native keyboard checks after verifying this plan remotely.
- **Comparison base** `271807d52c012e67bc4f456c5b3168b86e5a311f`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue synthetic Island Visual v1 verification under the native-slider policy.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Use the pinned Music progress fixture and the 320-unit Single-mode
scene at equal 240-second durations. Compare held pointer seeking at
the quarter and three-quarter points and document its mapping on
each side. Check the preview's synthetic seek signal and state,
bounded endpoints and native arrow-key behavior with explicit focus.

- Use one-pixel tolerances for rounded event coordinates and assert
  source-area and native-slider mappings independently.
- Validate preview focus, keyboard change and local routing without
  replacing its input policy or using any real media service.
- Run the focused Music fixture and the complete isolated suite.
  Review the diff, update evidence and handoff, then publish and
  verify the remote SHA.
