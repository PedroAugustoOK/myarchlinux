# Active development round

- **Round** `straight-bar-private-two-output`
- **Roadmap item** [V32-04 runtime host, layer-shell and multi-output](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes the fix plan for the duplicate launcher IPC handler observed during output replacement.
- **Comparison base** `addd9db429d81d0bcb8867e8b7ee2159f2b8c01e`
- **Work branch** `main`
- **Delivery** The commit publishing this entry records and reviews the validation.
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

## Result and review

The [private output audit](../audits/2026-12-04-straight-bar-wayland-host.md#two-virtual-outputs-and-fullscreen)
records the compositor commands and observations. Two virtual outputs had one
26-unit reservation. Bluetooth and the launcher followed the bar output.
Fullscreen hid the bar at the sampled point, and Escape from the launcher
restored Qt client input on the original fullscreen output and on the other
output in a separate test. Both output-removal paths and host exit recovered
the expected layers and reservations. The primary removal reproducibly logged
a duplicate launcher IPC registration warning. It did not prevent the
post-transition toggle in the observed runs.

Reviewed the compositor snapshots against the single-output experiment's
source selection and the documented control values. The first unsuccessful
input probes used pixel coordinates instead of logical extents and created a
new virtual keyboard for individual key presses. The confirmed runs use
logical pointer extents and retain one virtual keyboard during each focus
sequence. The host code was unchanged in this validation round.
