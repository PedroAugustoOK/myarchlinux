# MyArch system baseline

**Status** Accepted on 2026-12-08.

The owner selected this target for MyArch integration and installation planning.
[Published owner authorization](https://github.com/PedroAugustoOK/myarchlinux/blob/fcbea56/docs/project/current-task.md).

| Layer | Selection | Responsibility |
| --- | --- | --- |
| Network management | NetworkManager | Connection profiles, activation and IP configuration |
| Wi-Fi backend | `wpa_supplicant` | Wi-Fi association and authentication under NetworkManager |
| DNS | `systemd-resolved` | System DNS resolution with per-link DNS information from NetworkManager |
| Bluetooth | BlueZ | Adapter state, pairing and device connections |
| Primary kernel | Arch `linux` | Default boot entry for daily use |
| Secondary kernel | CachyOS `linux-cachyos-eac` | Separate boot entry for workloads requiring Easy Anti-Cheat Linux v2 |
| Audio server | PipeWire | Audio streams and device routing interfaces |
| Audio session manager | WirePlumber | Audio policy, device profiles and defaults |
| Audio hardware interface | ALSA | Kernel sound drivers and access to audio hardware |

## Integration boundaries

- NetworkManager owns Wi-Fi profiles and passes DNS information to
  `systemd-resolved`. The DNS round will verify name resolution,
  the `resolv.conf` arrangement and recovery for SSH-dependent access.
  [NetworkManager configuration](https://man.archlinux.org/man/NetworkManager.conf.5) ·
  [systemd-resolved manual](https://man.archlinux.org/man/systemd-resolved.8.en).
- Quickshell supplies the panels. BlueZ handles Bluetooth connections and
  PipeWire with WirePlumber handles Bluetooth audio. ALSA is the hardware
  layer. `pipewire-alsa` and `pipewire-pulse` are separate client
  compatibility packages whose inclusion can follow application needs.
  [PipeWire in Arch](https://wiki.archlinux.org/title/PipeWire) ·
  [Bluetooth in Arch](https://wiki.archlinux.org/title/Bluetooth).
- Keep the Arch kernel as the default and give the CachyOS kernel its own
  entry. Before changing boot, verify the package source, UEFI Secure Boot
  trust, TPM 2.0, required signed modules, boot manager, and recovery. The
  upstream EAC setup targets CachyOS. Its applicability to MyArch and any
  individual game remains to be verified.
  [CachyOS EAC package](https://packages.cachyos.org/package/cachyos/x86_64/linux-cachyos-eac) ·
  [CachyOS EAC requirements](https://wiki.cachyos.org/configuration/easy_anti_cheat/#requirements).

This round records the stack. Service activation, installation, firmware
configuration and changes to boot entries belong to subsequent rounds.
