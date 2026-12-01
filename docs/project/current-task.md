# Active development round

- **Round** `island-dashboard-contribution-header`
- **Roadmap items** [V23-05 and V32-06](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex plans the compact Music seek mapping and keyboard round. Extend the paired Music fixture beyond the midpoint to distinguish source-area seeking from native track seeking and verify the lab keyboard path.
- **Comparison base** `f6103985a9a7f173cc0a06a9d7fccf14b739b2e3`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue bounded visual comparisons and compatible refinements with synthetic data in Island Visual v1.

> Continue o desenvolvimento do MyArchLinux seguindo o AGENTS.md e o fluxo em docs/project/CHATGPT.md. Atualize a referência de origin/main, confira se há mudanças locais e retome pelo docs/project/current-task.md publicado. O último checkpoint confirmado foi 97d60db66a10d582d236b94c5d9ec7645e5e7e94. Se main estiver mais avançada, siga o checkpoint mais recente.
>
> A próxima rodada registrada compara a barra de progresso do Music ao passar o mouse, pressionar o controle e buscar uma posição no layout compacto. Use dados sintéticos e mantenha o trabalho no escopo do laboratório Island Visual v1.
>
> Publique o plano de cada rodada antes de implementar. Depois, execute os testes, registre o resultado e a próxima ação em docs/project/current-task.md, publique em main e confirme o SHA remoto. Continue com as próximas tarefas autorizadas até chegar perto do limite da janela de cinco horas, reservando margem para concluir e publicar a rodada em andamento.

## Plan and acceptance

Inspect the pinned contribution card header and its lab counterpart.
Compare title and username typography, text color and rendered ink
at equal 420- and 220-unit card allocations. Use the same fictional
username and check omission when it is empty. Keep the project-owned
mark and the existing contribution-grid and fade behavior.

- Match compatible title and username roles. Confirm both labels fit
  the measured compact header without overlap.
- Use the paired contribution fixture and only inert data. Run the
  focused fixture and the complete validation suite.
- Record conditions, differences, results and the exact next action.
  Review the diff from the comparison base and verify the remote SHA.

## Result and review

The lab separates the project-owned mark from the title and uses
the shared muted proportion for the synthetic username. The paired
fixture confirmed both roles, visible ink, compact fit and omission
of an empty username. The existing grid and fade tests pass.
[Evidence](../visual/island-dashboard-experiment.md#paired-contribution-card-header).

Codex reviewed the diff from the recorded base and confirmed the
default synthetic name remains the same and the mark retains the
local glyph. The reference uses the inert icon stub for its reserved
space. Remote main held the plan at
`46e6b8befff098c14a8526fa5bdaf367257ce13e` before implementation.

## Verification

The Qt 6.12.1 offscreen/software contribution fixture reported five
passes, zero failures and zero skips with the pinned reference and
inert imports. The complete `python -m unittest discover -s tests -v`
run reported 19 Python, 115 differential Qt, 148 integrated Qt and 16
compact Qt passes, zero failures and the known differential raster
shadow skip. The disposable `qmltestrunner -input capture-dashboard`
run with preview imports reported six passes and produced four valid
1280 × 720 PNGs. `git diff --check` passed from the comparison base.
