# Active development round

- **Round** `island-dashboard-wide-composition-raster`
- **Roadmap item** [V23-05 Dashboard cards](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded plan for a paired visual review capture using the measured wide Dashboard fixture.
- **Comparison base** `a6c46ff4167cd386e5cdbd322f3a349177f64b6b`
- **Work branch** `main`
- **Delivery** `f61544ff700bdd7bc86b2771c553a42ca4f4e384` on `origin/main`.
- **Authorization** Continued Island Visual v1 evidence and review work within the existing pinned-source laboratory.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Extend the [paired wide Dashboard fixture](../visual/island-dashboard-experiment.md#paired-dashboard-composition-surfaces)
   from stationary points to a regular raster sample across the 714 × 367
   composition. Compare the full matched bounds and separately compare the
   four card regions at aligned local origins. Record dimensions, sample
   coverage and channel deltas.
2. Repeat in independent offscreen Qt processes with pinned Minflair source,
   inert services and the existing matched inputs. Record observed variation
   and applicable limits under the [capture evidence policy](../visual/island-capture-reproducibility.md).
   Keep the preview and reference sources unchanged.
3. Add the evidence to the visual specification and defect register.
   Retain owner review for any decision about remaining visual differences.

## Last completed round

The experimental status panel keyboard entry was published in `3ed3b3d`
and reviewed in `a6c46ff`.

## Result

The [wide Dashboard evidence](../visual/island-dashboard-experiment.md#wide-dashboard-raster-samples)
records 3,624 changed positions among 16,468 whole-view samples and a
per-card breakdown. Matching contribution data reduced the fixture
difference, and the quote surface remains the broadest local difference.
Four focused processes and two full differential processes passed. The
complete standard command passed 24 Python tests and reported one known
software-shadow skip in the differential Qt suite.

## Review

Compared the confirmed delivery with `a6c46ff`. The changes affect only
the paired test and evidence. The fixture supplies common data before the
single scene grab, checks the composition and crop bounds, and reports the
grid step, count and RGB deltas without setting a fidelity threshold.
The specification links to the regional counts and retains the visual
review decision. `git diff --check` passed.
