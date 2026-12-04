# Active development round

- **Round** `straight-bar-system-tray-preview`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex publishes the proposed isolated desktop-entry launcher round for owner approval.
- **Comparison base** `02eb38d81e5e5ce0e902ce8dfe3353d1d0c07c02`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue the isolated bar design within the owner's instructions.

> Além disso o botão do system tray deve ser apenas um "<". Que vai para esquerda ao passar o mouse por cima.

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

## Plan and acceptance

- Preserve the tray's sole `<` glyph and leftward hover movement.
- Make the glyph a keyboard- and pointer-operable disclosure for a separate
  tray preview. Use an empty state for the preview session.
- Verify the glyph motion, compact bounds, Escape, mutual exclusion, and
  private Wayland behavior. The isolated preview has no StatusNotifier
  integration or tray actions.

## Result and review

- The tray glyph remains `<` and moves left on hover. Activation opens the
  standalone tray preview in both entry points.
- All sixteen Qt checks passed. Three isolated Hyprland runs verified the
  bounds, empty state, panel switching and reservation.
- Reviewed the [tray capture](../../experiments/visual/straight-bar/preview-tray.png)
  and [runtime audit](../audits/2026-12-04-straight-bar-wayland-host.md#system-tray-disclosure).
