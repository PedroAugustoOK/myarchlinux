# Active development round

- **Round** `myarch-five-hour-runtime-pilot`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `4fdc54808cc2459634f8ff8d35a8664cecc7473d`
- **Work branch** `main`
- **Delivery** Live notifications, backlight controls and a repeatable local runtime pilot.
- **Next actor and action** Codex implements native notifications and tests them on a private session bus.
- **Authorization** The owner requested an executed five-hour development plan and granted permission to carry it out.

> Crie um plano de desenvolvimento utilizando o limite de cinco horas do plano.
> Execute-o
> Você tem permissão para fazer tudo.

## Plan

The five-hour window is a maximum planning budget. Publish verified
checkpoints as each delivery completes so the round can resume if the
account window ends early.

| Budget | Work | Acceptance |
| --- | --- | --- |
| 30 min | Reconcile the repository and publish the plan | Confirm the base revision and choose bounded parts of the straight-bar runtime. |
| 100 min | Live notifications | Receive, replace and close notifications over private D-Bus. Verify a banner, DND, archive and action behavior. |
| 65 min | Backlight control | Wire the existing brightness OSD to the Linux backlight backend. Verify device discovery, step boundaries, failure feedback and unavailable hardware in isolation. |
| 70 min | Local start and integration checks | Provide a single foreground start command, preflight and explicit notification ownership. Exercise the actual straight-bar host. |
| 35 min | Final validation and handoff | Run the repository suite, record hardware and environment limits, publish and verify the final Git revision. |

The work targets the experimental straight-bar host. The nested test
uses private IPC and bus endpoints. The standalone design preview
continues to use fixtures.
