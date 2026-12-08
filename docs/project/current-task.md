# Active development round

- **Round** `myarch-system-baseline-selection`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `64f797c4824b215567acd8d7e2026e1253075dfe`
- **Work branch** `main`
- **Delivery** Accepted system baseline for networking, Bluetooth, kernels, and audio.
- **Next actor and action** Codex records the selected stack and checks upstream component names and boundaries.
- **Authorization** The owner selected the baseline below. This round documents the selection.

> Gerenciador de rede: NetworkManager
> Backend Wi-Fi: wpa_supplicant
> DNS: systemd-resolved
> Bluetooth: BlueZ
> Kernel: Linux padrão
> Kernel 2: CachyOS EAC
> Servidor de áudio: PipeWire
> Gerenciador de áudio: WirePlumber
> Driver de áudio: ALSA
>
> Vamos usar essa configuração.

## Plan

- Publish the accepted ownership of each system layer.
- Verify the EAC kernel package name and record boot and signing topics for
  the installation round.
- Update the handoff and roadmap. Keep the round within documentation.
