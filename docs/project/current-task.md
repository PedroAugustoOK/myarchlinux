# Active development round

- **Round** `straight-bar-private-two-output`
- **Roadmap item** [V32-04 runtime host, layer-shell and multi-output](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Next actor and action** Codex starts a private nested Hyprland session and verifies the existing straight-bar host with two virtual outputs and a fullscreen test client.
- **Comparison base** `addd9db429d81d0bcb8867e8b7ee2159f2b8c01e`
- **Work branch** `main`
- **Delivery** Pending validation.
- **Authorization** Continuing the approved experimental host work, with a private compositor, disposable clients and fixture integrations.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Build on the [private Wayland environment](../audits/2026-12-04-straight-bar-wayland-host.md#environment-and-controls).
   Start from a single output, record layer geometry and reservations, then
   attach one virtual output on the private compositor's IPC socket.
2. Confirm that the current single-bar experiment reserves one top edge and
   that its launcher and panel remain on the same output. Check fullscreen
   interactions, keyboard focus after Escape, and the effect of removing
   the second virtual output. If possible, also test removal of the output
   hosting the bar using removable virtual outputs.
3. Record commands, expected and observed results, any discrepancy, and the
   exact next action. Keep physical display deployment and production output
   policy as separate decisions. This round measures the current behavior.

## Last completed round

The read-only [BlueZ Bluetooth pilot](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-bluez-bluetooth-pilot)
was delivered in `3f22c43` and reviewed in `addd9db`. The latter contains the
full regression counts and scope in its version of this file.
