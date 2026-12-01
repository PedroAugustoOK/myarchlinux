# Active development round

- **Round** `island-dashboard-avatar-loading`
- **Roadmap item** [V23-05](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Comparison base** `6cd27c0`
- **Work branch** `main`
- **Next actor and action** Codex implements and validates the synthetic profile loading presentation.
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
