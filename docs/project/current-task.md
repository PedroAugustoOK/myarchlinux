# Active development round

- **Round** `island-dashboard-profile-geometry`
- **Roadmap item** [V23-05](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `4681dee`
- **Work branch** `main`
- **Next actor and action** Codex refines the synthetic System Usage selector surfaces and popup layout.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Match the pinned profile card's 54/50/44-unit avatar layers, ring-only
hover scale, name and bio typography constraints, and empty avatar box.
Keep fictional data and local symbols. Verify both profile states and
compact scroll behavior with Qt, plus disposable Dashboard captures.
Leave loading services, original logos and external links outside scope.

## Result and review

Codex matched the profile's fixed avatar geometry and ring-only hover,
applied the pinned typography constraints, and sized the empty avatar
backing at 64 units. The source markup, external links and assets were
preserved. [Technical report](../visual/island-dashboard-experiment.md#v23-05-profile-geometry).

The focused integrated, compact and disposable capture fixtures reported
four, three and six passes respectively on Qt 6.12 offscreen/software,
with no failures or skips.
