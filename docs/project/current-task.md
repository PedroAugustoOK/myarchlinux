# Active development round

- **Round** `straight-bar-launcher-wayland-focus`
- **Roadmap item** [V32-04 runtime host validation](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex implements and verifies the isolated launcher surface.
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
