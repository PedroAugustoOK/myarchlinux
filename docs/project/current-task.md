# Active development round

- **Round** `live-desktop-window-design`
- **Roadmap item** [Straight bar and independent surfaces](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Comparison base** `77c54e2ed7a0af72effa2c9cdaf52ad64a876ea7`
- **Work branch** `main`
- **Next actor and action** Codex will compare the running shell's surfaces against the project's checked-in visual references and restore the established layouts.
- **Authorization** The owner requested implementation of the existing designs for the surfaces already in daily use.

> Agora que estamos construindo os sistema de vez, implemente o design das que já estamos usando agora.

## Plan

- Trace the enabled windows to their visual references and shared QML components. Restore the two-column appearance galleries and the monitor diagram where the live surfaces diverged.
- Keep real application, theme, wallpaper and monitor data connected. Preserve existing shortcuts, apply actions and preferences. Keep preview-only surfaces outside this round.
- Run the straight-bar test suite and exercise the changed windows in an isolated MyArch graphical session. Record the visual comparison and runtime results, review the delivery and publish it on main.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/77c54e2/docs/project/current-task.md) contains the Foot, yay and shortcut delivery.
