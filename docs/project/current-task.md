# Active development round

- **Round** `straight-bar-volume-pipewire-pilot`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex plans StatusNotifier items and activation in the independent system tray panel.
- **Comparison base** `3eb769da351da7aaa9c62dfa358af8bc03d5e653`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner authorized integration and requested continuation checkpoints.

> você tem autorização total para fazer tudo. Siga e verifique o limite de cinco horas, se chegar perto do fim autualize o repositório e tudo que for preciso para eu continuar em outra sessão.

## Plan and verification

- Add an opt-in Quickshell PipeWire backend for the existing Volume panel.
  List graphical audio outputs and inputs, expose the current default devices,
  and connect their device selection, playback mute and level controls.
- Keep the standalone Qt fixture runnable. In the PipeWire mode, show only the
  controls backed by the service. Per-app stream controls are a separate round.
- Use a private PipeWire server with virtual audio nodes and no physical
  input or sound device. Compare panel actions and externally written levels
  against the server, verify behavior when a device is absent, and publish the
  scope of the pilot.


## Result and review

- The opted-in Wayland host reads and updates the default source and sink
  through the native PipeWire adapter. The standalone preview remains usable.
- Three private runs verified device selection, external changes, separate
  slider writes, mute and missing-source behavior. The physical session's
  audio service was outside the test.
- All 19 Qt checks passed. [Capture and runtime evidence](../audits/2026-12-04-straight-bar-wayland-host.md#private-pipewire-volume-pilot).
