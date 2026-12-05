# Active development round

- **Round** `straight-bar-workspace-activation`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans the PipeWire Volume integration in a private session.
- **Comparison base** `c88cc39a3769ba6588aebbb5406526cca3c5ba0d`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner granted authority to continue integration and asked for published handoffs.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Plan and verification

- Make workspace numbers respond to press without changing the active,
  occupied and empty styling or the visibility rules.
- Update the local Qt fixture when selected. In Hyprland, send a workspace
  focus request and keep the compositor as the source of active state.
- Verify click, keyboard and accessibility behavior where applicable,
  the five fixed workspace cells, occupied extra workspaces and the existing
  launcher and bar reservation in the private compositor.


## Result and review

- Workspace cells activate the local Qt fixture and request workspace focus in
  Hyprland. The runtime remains the source of active and occupied state.
- Three private Hyprland runs passed the click, extra-workspace and
  reservation checks. The standalone Qt suite passed 18 checks.
  [Workspace activation evidence](../audits/2026-12-04-straight-bar-wayland-host.md#workspace-activation).
