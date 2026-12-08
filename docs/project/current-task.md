# Active development round

- **Round** `myarch-notebook-baseline-preflight`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Blocked`
- **Comparison base** `84cb8ebad4ab5d24536ae8082e6a012b3d5fed55`
- **Work branch** `main`
- **Delivery** Notebook baseline verification, installation script location, and a reversible DNS transition.
- **Next actor and action** The owner can run the prepared DNS migration from the notebook terminal with administrator privileges. Codex then verifies both DNS paths and SSH name resolution.
- **Authorization** The owner requested configuration of the approved stack where possible and verification of the saved installation script.

> vamos primeiro configurar TUDO que pode ser configurado agora.
> Verifique se meu script de instalação do Arch foi salvo.

## Plan

- Locate the installation script and validate its syntax without running it.
- Verify the selected services and separate the DNS migration from EAC boot
  requirements. Preserve the current network configuration for recovery.
- Apply changes that can be authorized in this session. Publish any remaining
  prerequisite and the exact resumption step.

## Checkpoint and verification

- Located the existing installation script in the owner's home directory.
  Its Bash syntax passed. The Archinstall directory also contains an
  installation log. The local installer and log were inspected without
  execution and their contents stay outside Git.
- NetworkManager, wpa_supplicant, BlueZ, PipeWire and WirePlumber were
  active. A PulseAudio-compatible request reached PipeWire. Arch `linux`
  is installed. The notebook reported Secure Boot disabled and no TPM 2.0
  support exposed to the running system. EAC boot setup remains a separate
  hardware and recovery round.
- The [prepared DNS migration](notebook-dns.md) passed its read-only
  preflight on the notebook. Bash syntax and ShellCheck passed. Tests with
  simulated services verified successful migration, explicit restore and
  automatic rollback after a resolver failure.
- The current SSH session requires a password for sudo, so DNS remains
  inactive. To resume, run `sudo bash tools/configure_resolved.sh --apply`
  from the notebook's local terminal and verify local and SSH names afterward.
