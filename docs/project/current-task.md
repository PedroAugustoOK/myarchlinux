# Active development round

- **Round** `island-transient-upward-drag`
- **Roadmap item** [V23-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans an offscreen 2× compact fixture check under V23-02. Repeat the logical bounds and selected incident interaction checks with a verified Qt device pixel ratio, keeping compositor and physical display scope separate.
- **Comparison base** `c1711c1eb67f5cf5b466fb0fe0a7665d2126ac17`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded synthetic notification pointer comparisons.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Move the pointer upward past the declared threshold while it stays
inside each 380-unit notification. Use actual Qt events and measure
whether the provider's hover lock or the lab's dismissal path wins.
Record held and released endpoints and preserve the local policy.

- Use the inert fixture only. Run focused and complete isolated
  checks, review the scoped diff, report the next action, and
  publish with a verified remote SHA.

## Result and review

The 40-unit inside drag distinguishes the reference hover guard from
the lab dismissal path. Both retain zero horizontal offset. The
reference keeps the inert entry, while the lab finishes removal.
[Upward drag evidence](../visual/island-transient-experiment.md#paired-transient-upward-drag).

Codex reviewed the diff from the recorded base. The test observes
actual held and released Qt states with synthetic input. Remote main
held the plan at
`6beed81fef3c93197b1aac61abec84aa4f257771` before implementation.

## Verification

The Qt 6.12.1 offscreen/software focused gesture reported three
passes with zero failures or skips. The complete
`python -m unittest discover -s tests -v` run reported 19 Python,
163 differential Qt, 148 integrated Qt and 18 compact Qt passes,
zero failures and the known differential software-shadow skip.
`git diff --check` passed from the comparison base.
