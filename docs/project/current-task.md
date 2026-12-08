# Active development round

- **Round** `myarch-clean-arch-first-inventory`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `b30fe41c7a87b83ff43aa2fa293e235f4f367457`
- **Work branch** `main`
- **Next actor and action** Codex checks the installed base and validates the available isolated preview.
- **Authorization** The owner confirmed the fresh Arch checkout and asked to start building MyArchLinux. The [reinstall handoff](arch-reinstall.md#recover-and-resume-after-the-first-boot) sets a read-only inventory as the first round.

> estamos no arch puro minimal com o repositório clonado. Nosso objetivo é começar a construir o MyArchLinux aqui.
> Instalei o Hyprland e suas dependências inicias além do quickshell.

## Plan

- Confirm the published recovery point and compare the fresh install with the accepted system baseline.
- Check resolver readiness and pilot dependencies without modifying network, services or desktop settings.
- Run the isolated straight-bar preview suite if the Qt runner is available. Check the live entry point from the current session and record any prerequisite for local Hyprland validation.
- Publish sanitized observations, verification and the next bounded action. The round is complete when the current baseline and any remaining prerequisites are recorded.
