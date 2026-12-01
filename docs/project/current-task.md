# Active development round

- **Round** `island-dashboard-avatar-loading`
- **Roadmap item** [V23-05](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `6cd27c0`
- **Work branch** `main`
- **Next actor and action** Codex measures the Dashboard quote layout against the pinned quote component and adds source-derived decoration and text placement where supported.
- **Delivery** The commit publishing this completed round.
- **Authorization** Continue bounded work within the approved Island Visual v1 scope.

> Continue até o limite de cinco horas chegar perto de estourar.

## Plan and acceptance

Use the pinned GithubWidget rotation contract for the avatar gradient
ring. Expose a synthetic loading input in DashboardContent and keep the
fixed avatar backing and content inside the ring. Verify that motion
starts while loading and enabled, resets when loading ends or
animations are disabled, and stays stopped for the unavailable profile.
Run the focused Dashboard interaction and compact tests and a disposable
Dashboard capture run.

## Result and review

The synthetic loading state drives an 800 ms rotation of the gradient
ring. Codex verified reset and restart when loading, motion and
availability change. The backing and portrait stayed stationary.
Offscreen Qt reported five focused, three compact and six disposable
capture passes, with zero failures or skips.
[Source and fixture scope](../visual/island-dashboard-experiment.md#v23-05-profile-loading).
