# Active development round

- **Round** `notebook-package-manager-locale`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `fe2018da4267dd99737cd343b3c299deece33373`
- **Work branch** `main`
- **Next actor and action** The owner can confirm the output in the next local login. If SSH output differs, inspect the effective LANG and LC variables in that connection.
- **Authorization** The owner requested identification and removal of the unexpected system language. Brazilian Portuguese is inferred from the conversation and the notebook's existing Brazilian keyboard configuration.

> o yay/pacman as vezes muda para um lingua desconhecida. Verifique qual é, assim que identificar remova do sistema.

## Plan

- Identify the locale and reproduce the package manager output with it.
- Back up the locale configuration, generated archive and pacman configuration. Generate Brazilian Portuguese, remove Breton from the generated locales and back up the installed Breton message catalogs outside the system locale search path.
- Exclude Breton message catalogs from future package extraction. Verify the resulting locale, non-mutating pacman and yay output, and recovery instructions.

The [previous handoff](https://github.com/PedroAugustoOK/myarchlinux/blob/fe2018d/docs/project/current-task.md) records the Colloid integration.

## Result and verification

- The original `/etc/locale.conf` selected `br_FR.UTF-8`, the sole
  generated non-default locale. The glibc definition identifies it as
  Breton for France. Reproduced Breton pacman help under that locale
  and English pacman help in a shell with `LC_ALL=C.UTF-8`.
  The installed pacman package supplied a Breton catalog. The installed
  yay package supplied Brazilian Portuguese and had no Breton catalog
  of its own.
- Verified that glibc could compile `pt_BR.UTF-8` in a temporary directory,
  then generated it system-wide, set it as the default and verified that
  `locale -a` no longer listed Breton. The package-manager configuration
  excludes the Breton catalog paths from future extraction.
  `pacman-conf NoExtract` confirmed both patterns. The previous
  configuration, archive and installed Breton catalogs are in the
  root-only backup. [Setup and recovery](arch-reinstall.md#configure-the-notebook-language).
- A clean shell read the new default. Pacman help, yay statistics and a
  read-only yay package query showed Brazilian Portuguese where translated.
  Yay's static help heading remains English. A forced `LANGUAGE=br:pt_BR`
  produced the same package-manager help as Brazilian Portuguese alone.
  A command inheriting the removed `br_FR.UTF-8` fell back to English.
- The system and user service managers reported `LANG=pt_BR.UTF-8`.
  A fresh transient user service reported Brazilian Portuguese. The
  existing graphical service remained active and the Brazilian keyboard
  configuration was verified.
