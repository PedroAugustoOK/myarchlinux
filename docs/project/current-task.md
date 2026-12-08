# Active development round

- **Round** `myarch-system-baseline-selection`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `64f797c4824b215567acd8d7e2026e1253075dfe`
- **Work branch** `main`
- **Delivery** [Accepted system baseline](../decisions/0004-system-baseline.md) for networking, Bluetooth, kernels, and audio.
- **Next actor and action** On continuation, Codex can validate the selected audio stack with the private PipeWire pilot. DNS activation and EAC boot preparation have separate prerequisites.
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

## Result and verification

- Recorded all nine selections. Verified the package name
  `linux-cachyos-eac` against CachyOS and linked its boot and signature
  requirements. Recorded the network DNS handoff and ALSA's role.
- Read-only checks found the Arch kernel and the selected networking,
  Bluetooth and audio packages on the notebook. The notebook's
  `systemd-resolved.service` reported inactive. These observations describe
  the notebook. The decision describes the target configuration.
- Checked the documentation diff and relative links.
