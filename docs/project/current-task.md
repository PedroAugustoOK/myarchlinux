# Active development round

- **Round** `notebook-package-manager-locale`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Comparison base** `fe2018da4267dd99737cd343b3c299deece33373`
- **Work branch** `main`
- **Next actor and action** Codex will replace the notebook's Breton locale with Brazilian Portuguese and verify pacman and yay output.
- **Authorization** The owner requested identification and removal of the unexpected system language. Brazilian Portuguese is inferred from the conversation and the notebook's existing Brazilian keyboard configuration.

> o yay/pacman as vezes muda para um lingua desconhecida. Verifique qual é, assim que identificar remova do sistema.

## Plan

- Identify the locale and reproduce the package manager output with it.
- Back up the locale configuration, generated archive and pacman configuration. Generate Brazilian Portuguese, remove Breton from the generated locales and back up the installed Breton message catalogs outside the system locale search path.
- Exclude Breton message catalogs from future package extraction. Verify the resulting locale, non-mutating pacman and yay output, and recovery instructions.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/fe2018d/docs/project/current-task.md) records the Colloid integration.
