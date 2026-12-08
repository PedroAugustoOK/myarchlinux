# Active development round

- **Round** `myarch-codex-account-switcher-recovery`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `f301671c55ccca41cc3f1a395b9976080377ac9d`
- **Work branch** `main`
- **Delivery** Publish the Codex account switcher and its reinstall instructions.
- **Next actor and action** The owner includes the private profiles in the encrypted backup and restores the script after reinstalling.
- **Authorization** The owner asked to preserve the script used to switch Codex accounts.

> salve o arquivo script que permite trocar entre as contas do codex

## Plan

- Review the local script and preserve its numbered profile workflow without
  account identifiers or authentication files in Git.
- Test with disposable profiles and a substitute Codex executable.
- Document restoration and publish the result.

## Result and review

- [The portable switcher](../../tools/cx-switch) supports the existing
  numbered profile filenames. The authentication file is installed
  with private permissions. Credentials stay in the private backup.
- Verified numbered profile selection, argument forwarding, private
  file permissions and rejected selections with disposable fixtures.
  The installed Codex CLI accepted `--no-daemon --version`.
- [Restore after reinstalling Arch](arch-reinstall.md#restore-the-codex-account-switcher).
