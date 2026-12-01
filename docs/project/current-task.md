# Active development round

- **Round** `island-clipboard-text-row-roles`
- **Roadmap item** [V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans the paired Clipboard text deletion-motion comparison under V23-07. Sample opacity, height and displacement before the local removal and verify that the synthetic action targets the selected item only.
- **Comparison base** `e82aa980ca8ee098d04577e2dd3edb2ba4367b07`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic text and input comparisons in Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Compare a long synthetic Clipboard text entry at 640 and 260 units.
Use the preserved text delegate with an inert button and the actual
lab panel with a private history object. Check selected and ordinary
text roles, elision, settled scale, and separation from the lab's
delete control. Use a row click to verify the synthetic identifier.

- Match compatible typography and preserve local actions, icons and
  history behavior. Keep the source in text mode and avoid all real
  clipboard, image and file paths.
- Run the focused comparison, complete isolated suite and disposable
  Clipboard capture. Review and publish the evidence and exact next
  action, then verify the remote SHA.

## Result and review

The first pair measured 13 units in the lab and 12 in the reference.
The lab now matches 12-unit text. Both selection roles and the settled
selected scale agree. The 260-unit entry elides and the painted label
clears the lab's delete control. A row click routes the matching local
item identifier. [Clipboard evidence](../visual/island-clipboard-experiment.md#paired-clipboard-text-row-roles).

Codex reviewed the diff from the recorded base. The source image
branch remains disabled, the delete button is a test double, and
the observed copy intent does not mutate history. Remote main held
the plan at `ed6320fe4235fe0d0003ed210a2a07643fa64360` before implementation.

## Verification

The focused Qt 6.12.1 offscreen/software Clipboard fixture reported
four passes with zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
140 differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known differential software-shadow skip.
The disposable `qmltestrunner -input capture-clipboard` run with
preview imports reported nine passes and produced ten valid PNGs.
`git diff --check` passed from the comparison base.
