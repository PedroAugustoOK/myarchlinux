# Active development round

- **Round** `myarch-notebook-audio-integration`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `79215bf4f1464655660f29ba3d9c222c79abdc11`
- **Work branch** `main`
- **Delivery** Verified notebook audio stack and live MyArch output, microphone and application volume controls.
- **Next actor and action** Codex resumes from this handoff on the owner's next request.
- **Authorization** The owner asked to complete audio against the accepted ALSA, PipeWire and WirePlumber baseline.

> Configure 100% do áudio. Volte somente quando terminar.

## Plan

- Verify the notebook's ALSA devices, enabled user services and compatibility
  endpoints. Keep existing volume preferences and startup configuration.
- Complete the live panel for device selection, volume, output and microphone
  mute, playback streams and keyboard controls through the experimental host.
- Test external changes, default switching, device loss and recovery using
  private PipeWire and WirePlumber. Run the straight-bar suite and publish
  the result.

## Result and review

- The notebook's PipeWire, WirePlumber and ALSA setup already met the
  baseline. The integrated speaker and digital microphone were the
  defaults. A silent stream reached the live speaker sink.
- The experimental host provides volume and mute per playback stream,
  default-device selection, and output and microphone controls. The bar
  reflects output mute. IPC exposes output steps with the OSD and both
  mute toggles. Existing notebook settings and media key bindings were
  preserved.
- The private audio graph passed default selection, device replacement,
  live levels and mute changes, and playback stream removal. The nested
  Wayland host passed audio IPC, OSD and panel keyboard checks. The
  straight-bar suite passed all five Python checks and 40 Qt cases,
  including fixture behavior and adapter state binding.

  ```sh
  python -m unittest discover -s tests -p 'test_straight_bar*.py' -v
  ```

- The [audio audit](../audits/2026-12-04-straight-bar-wayland-host.md#notebook-audio-integration)
  records the verification boundary. Use the [runtime launch command](../visual/straight-bar/runtime-pilots.md#live-audio-controls)
  for the MyArch host with live audio.
