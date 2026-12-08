# Active development round

- **Round** `myarch-codex-account-switcher-recovery`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Authorized`
- **Comparison base** `$(git rev-parse HEAD)`
- **Work branch** `main`
- **Delivery** Publish the Codex account switcher and its reinstall instructions.
- **Next actor and action** Codex saves and verifies a portable copy of the local script.
- **Authorization** The owner asked to preserve the script used to switch Codex accounts.

> salve o arquivo script que permite trocar entre as contas do codex

## Plan

- Review the local script and preserve its numbered profile workflow without
  account identifiers or authentication files in Git.
- Test with disposable profiles and a substitute Codex executable.
- Document restoration and publish the result.
