# Active development round

- **Round** `straight-bar-launcher-wayland-focus`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex prepares the standalone Wi-Fi and Bluetooth panels for the same isolated runtime with synthetic state.
- **Comparison base** `171cb6a2854e0d2b914fae3f63802c1ce4d42edd`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** Continue the isolated shell experiment with the existing synthetic launcher and a per-instance test trigger. No app launch or active-session bindings are in scope. [Clock evidence](../audits/2026-12-04-straight-bar-wayland-host.md#local-clock).

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

## Plan and acceptance

- Reuse the centered launcher in a separate Wayland surface for the single test output. Invoke it by Quickshell instance IPC, with any test shortcut defined only inside the disposable compositor.
- Test focus acquisition on the query, keys reaching it rather than the underlying client, an inert result selection and Escape, and restoration of keyboard focus. Verify the bar reservation, physical centering and cleanup.

## Result and verification

The [launcher audit](../audits/2026-12-04-straight-bar-wayland-host.md#launcher-surface-and-keyboard-focus)
records three nested Hyprland runs. The search accepted typing after an outside
click, Enter closed the selected synthetic result, and the next key reached the
original Qt client. Escape and repeated IPC toggles also closed the overlay.
The launcher occupied the physical center and preserved the bar's 26-unit
reservation. Eight offscreen passes and strict preview-component lint passed.
Remote main held plan `3fc28c7` before implementation.
