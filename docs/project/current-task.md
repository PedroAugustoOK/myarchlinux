# Active development round

- **Round** `myarch-notebook-audio-integration`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `79215bf4f1464655660f29ba3d9c222c79abdc11`
- **Work branch** `main`
- **Delivery** Verified notebook audio stack and live MyArch output, microphone and application volume controls.
- **Next actor and action** Codex completes and verifies the audio adapter and panel.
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
