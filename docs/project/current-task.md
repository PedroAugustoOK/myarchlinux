# Active development round

- **Round** `island-logo-paired-motion`
- **Roadmap item** [V23-07](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `08fbe75`
- **Work branch** `main`
- **Next actor and action** Codex measures the notification application-label layout difference under compact and regular widths.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Drive both preserved and adapted AnimatedMinflair components with
matched duration inputs. Sample rotations and scales during intro and
periodic motion, including an interior sample, overshoot and settled
reset. Keep the existing static raster, reduced-motion and restart
checks. Document the input scaling and scope and run the complete
isolated suite.

## Result and review

Paired samples match rotation and scale through staggered entry,
overshoot, periodic counter-rotation and reset. The tests retained
static raster and local reduced-motion behavior. Codex reviewed the
equal compressed timings and the requirement for actual interior
samples.
[Evidence and limits](../visual/island-fidelity-refinement.md#paired-logo-motion).

The complete isolated suite reported 17 Python, 73 differential Qt,
146 integrated Qt and 16 compact Qt passes, zero failures and the
known differential software-shadow skip.
