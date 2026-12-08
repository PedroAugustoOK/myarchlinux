# Active development round

- **Round** `myarch-notebook-baseline-preflight`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `84cb8ebad4ab5d24536ae8082e6a012b3d5fed55`
- **Work branch** `main`
- **Delivery** Notebook baseline verification, installation script location, and a reversible DNS transition.
- **Next actor and action** Codex checks the saved installer, verifies current services, and prepares the DNS transition if root access is unavailable.
- **Authorization** The owner requested configuration of the approved stack where possible and verification of the saved installation script.

> vamos primeiro configurar TUDO que pode ser configurado agora.
> Verifique se meu script de instalação do Arch foi salvo.

## Plan

- Locate the installation script and validate its syntax without running it.
- Verify the selected services and separate the DNS migration from EAC boot
  requirements. Preserve the current network configuration for recovery.
- Apply changes that can be authorized in this session. Publish any remaining
  prerequisite and the exact resumption step.
