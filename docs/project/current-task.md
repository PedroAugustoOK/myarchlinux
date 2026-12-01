# Active development round

- **Round** `island-compact-latest-input-focus`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans a concise visual-review evidence reconciliation. Update the current gate and owner-review choices against the published synthetic comparisons, including offscreen scale, queued focus and the distinct notification policies.
- **Comparison base** `0b093e49b8a7618eb9df0f22972c278c40b3dfc0`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic Loader and input focus comparisons.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Start with Wallpaper in an animated 320-unit scene. Request
Launcher and then Clipboard during Wallpaper's close. Verify the
latest panel loads, owns the text input, and routes real Qt typing
to its local query. Check the host reaches idle and Wallpaper
reopens with its own clean query and focus.

- Preserve the existing queue and runtime policy. Run the focused
  compact check and complete standard suite. Review the scoped
  diff, publish evidence and exact next action, and verify the
  remote SHA.

## Result and review

Clipboard supersedes Launcher during Wallpaper's close and owns the
settled input. Actual Qt typing updates the Clipboard query. After
idle, Wallpaper reopens with its own focus and clean query.
[Compact handoff evidence](../visual/island-center-expansion.md#compact-latest-panel-input-focus).

Codex reviewed the diff from the recorded base. The fixture observes
real Loader item changes and uses Qt key events with inert state.
Remote main held the plan at
`cdc5fb2be22772a59cd676f7d2602223e6908ebc` before implementation.

## Verification

Three focused Qt 6.12.1 offscreen/software runs reported three
passes each and zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
163 differential Qt, 148 integrated Qt and 22 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
