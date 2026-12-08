# Clean Arch reinstall and MyArch recovery

Recover the project from the GitHub tag `pre-arch-reinstall-2026-12-08`.
The repository contains the straight-bar source and references, Island
research, accepted system decisions, scripts, verification and handoff.
The personal backup has a separate destination outside the notebook.

## Before erasing the notebook

1. On the Omarchy desktop or another device that will survive the reinstall,
   confirm you can open GitHub, complete two-factor authentication and clone
   the project. Keep access to the account used for pushing changes.
2. Back up personal files to an encrypted external drive or another private
   destination. Include `Documents`, `Downloads/MyArch`, `Pictures`, local
   repositories, editor settings and relevant hidden configuration. Preserve
   SSH keys and account recovery material in the private backup, with access
   restricted to the owner. Take optional copies of the current Hyprland and
   Quickshell settings for reference and selectively restore them later.
3. Keep a private package inventory. From the current install, run these
   commands inside the backup destination.

   ```sh
   pacman -Qqen > installed-native.txt
   pacman -Qqem > installed-foreign.txt
   ```

   Use the lists as an inventory when choosing what to install on the new
   system. [Arch package backup guidance](https://wiki.archlinux.org/title/Pacman/Tips_and_tricks#List_of_installed_packages).
4. Open representative files from the backup on another device. Verify that
   the private archive can be unlocked and that important files can be
   restored. The current `/home` is a Btrfs subvolume on the same filesystem
   as `/`. Formatting that filesystem also erases the home subvolume and
   any snapshots stored there.
5. Prepare and boot a verified [official Arch ISO](https://archlinux.org/download/).
   Disconnect the backup drive before using the installer. Confirm the
   intended internal disk by model and size from the live environment.
   Keep access to the notebook's local console until the new system boots
   and SSH works from the Omarchy desktop.

## Install a small base

Use the [guided Arch installer](https://man.archlinux.org/man/archinstall.1)
from the official ISO. Choose the disk layout, encryption, filesystem and
bootloader explicitly at installation time. Save the generated general
configuration for reference if needed. Keep installer credentials, disk
identifiers and machine-specific copies in the private backup.

Use Arch's standard `linux` kernel for the first boot. Include firmware and
the CPU microcode appropriate for the notebook, a normal user, Git,
NetworkManager and OpenSSH for the existing two-machine workflow. Validate
the network and SSH before layering on the rest of the desktop. The second
CachyOS EAC kernel follows the
[separate boot and recovery checks](../decisions/0004-system-baseline.md).

## Recover and resume after the first boot

```sh
git clone https://github.com/PedroAugustoOK/myarchlinux.git ~/MyArchLinux
cd ~/MyArchLinux
git show --no-patch pre-arch-reinstall-2026-12-08
git status --short --branch
```

Open [PROJECT_STATE.md](../../PROJECT_STATE.md),
[the active round](current-task.md) and
[the accepted system baseline](../decisions/0004-system-baseline.md).
Resume development on the current `main`. Use the tag to inspect the
known pre-reinstall state.

The first development round on the fresh Arch should turn the accepted
baseline into small, repeatable setup steps, starting with a read-only
inventory of the new install. Configure and test NetworkManager with
`wpa_supplicant` and `systemd-resolved`, then BlueZ and PipeWire with
WirePlumber and ALSA. Add Hyprland and Quickshell after the base works.
Run the [local MyArch pilot](../visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot)
before adopting it as a startup component. Keep changes small enough to
verify boot, SSH, Wi-Fi, audio and the shell at each step.

Prompt for the first Codex session in the new installation:

> Reinstalei o Arch limpo e clonei MyArchLinux. Leia AGENTS.md, PROJECT_STATE.md
> e docs/project/current-task.md, confira o checkpoint pre-arch-reinstall-2026-12-08
> e comece pelo inventário do sistema novo. Prepare etapas versionadas e
> verificáveis para configurar a base decidida no projeto. Preserve o acesso
> SSH durante os testes e publique cada etapa validada.

## Restore the Codex account switcher

After installing Codex CLI, install the repository's
[`cx-switch` script](../../tools/cx-switch).

```sh
install -D -m 755 tools/cx-switch ~/.local/bin/cx-switch
```

Restore the profiles from the owner's encrypted backup to
`~/.codex/accounts/`. Existing numbered filenames work. Use one file
per account, for example `1.json` or `1-label.json`, with mode `600`.
The script uses `CODEX_HOME` when it is set. If the profiles are missing
or expired, sign in again and recreate the private copies.

Finish other sessions sharing the same Codex home before switching.
Run `cx-switch 1` with `~/.local/bin` on `PATH`. The script replaces
the active authentication file and launches Codex with `--no-daemon`.
Arguments after the number are passed to Codex.
