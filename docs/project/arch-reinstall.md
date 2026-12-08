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

Start with the [initial MyArch configuration plan](#initial-myarch-configuration-plan).
The [first inventory](current-task.md#result-and-review) records the base
already available on the fresh install.

Prompt for the first Codex session in the new installation:

> Reinstalei o Arch limpo e clonei MyArchLinux. Leia AGENTS.md, PROJECT_STATE.md
> e docs/project/current-task.md, confira o checkpoint pre-arch-reinstall-2026-12-08
> e comece pelo inventário do sistema novo. Prepare etapas versionadas e
> verificáveis para configurar a base decidida no projeto. Preserve o acesso
> SSH durante os testes e publique cada etapa validada.

## Initial MyArch configuration plan

The owner requested the plan before changing the fresh install.

> Ótimo! Vamos criar um plano de configurações inciais primeiro.
>
> 15 ações no plano.

The plan starts from the [fresh Arch inventory](current-task.md) and the
[accepted baseline](../decisions/0004-system-baseline.md). Steps 1–5 cover
recovery, network access and the package baseline. Steps 6–9 verify
local devices and the compositor. Steps 10–15 prepare and review the
keyboard-focused desktop. Open a bounded round before each change, retain
the applicable rollback, and publish verification once GitHub write access
is restored. System and personal configuration changes follow the
[authorization workflow](CHATGPT.md#prepare-and-authorize).

| # | Action | Acceptance |
| --- | --- | --- |
| 1 | Restore GitHub write access and set the desired Git identity for this clone. | Publish the pending commits without force and verify the remote tip. |
| 2 | Verify recovery from the local console and the stock Arch boot entry. Keep current network and Hyprland configuration copies in private storage. | Local login works, the current boot entry is identified, and the owner can locate the copies before applying changes. |
| 3 | Check NetworkManager, the `wpa_supplicant` backend and SSH from the workstation. | Wi-Fi reconnects locally and a new SSH session succeeds. |
| 4 | Move DNS to `systemd-resolved` using the [existing procedure](notebook-dns.md) from the local console. | Both the system resolver and `resolvectl` resolve names, a fresh SSH connection succeeds, and the rollback path is recorded. |
| 5 | Record the minimal package set for the base and desktop, separating required components from optional diagnostics. | Each requirement maps to an installed package or a specific gap. Machine inventories and private data stay outside Git. |
| 6 | Validate PipeWire, WirePlumber and ALSA with the laptop hardware. | Speaker or headphone playback, mute, and microphone capture work in the local session. |
| 7 | Validate BlueZ with a chosen peripheral. | Pairing and reconnection work, including audio routing if the peripheral is a headset. |
| 8 | Establish a local Hyprland session with the installed packages. | A local terminal opens, input works, and the session can exit cleanly to the console. |
| 9 | Review the notebook display and input settings in Hyprland. | The chosen resolution, scale, keyboard layout and touchpad behavior are usable on the physical hardware. |
| 10 | Draft a minimal, versioned Hyprland candidate configuration. | Reviewable settings cover the terminal, keyboard, workspace navigation and window actions. Machine-specific values have a local configuration path. |
| 11 | Validate the keyboard workflow with the approved candidate configuration in a controlled session. | Terminal, workspace switching, window focus and close actions work. The original configuration can be restored. |
| 12 | Run the isolated straight-bar suite and the live session preflight. | The suite passes and the preflight sees an active Hyprland output. |
| 13 | Start the [MyArch bar in the foreground](../visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot). | The bar reserves its space and releases it on exit. The Arch menu, launcher, keyboard focus, and available audio and connectivity panels work in the session. |
| 14 | Test the daily-use sequence after a clean login. | The owner can open a terminal and launcher, switch workspaces, reconnect to Wi-Fi, check audio, and end the foreground pilot. Record any reproducible defects. |
| 15 | Publish the verified initial setup and review readiness for adoption. | The handoff records the configurations used, verification, rollback, and a separate proposal if startup integration is ready for approval. |

The [active round](current-task.md) tracks the completed checks and the
remaining notebook acceptance. Evaluate the secondary CachyOS EAC boot
entry in its own round after the primary system is stable.

## Minimal package baseline

This is the set used for the first MyArch configuration. Keep firmware
and microcode appropriate to the machine.

| Area | Packages used |
| --- | --- |
| Arch and development access | `linux`, `linux-firmware`, `systemd`, `openssh`, `git` |
| Wi-Fi and DNS | `networkmanager`, `wpa_supplicant`; resolved is provided by the installed `systemd` |
| Bluetooth and audio | `bluez`, `bluez-utils`, `pipewire`, `wireplumber`, `pipewire-alsa`, `pipewire-pulse` |
| Desktop pilot | `hyprland`, `kitty`, `quickshell`, `ttf-dejavu`, `qt6-declarative`, `qt6-wayland`, `python-gobject` |

`brightnessctl` is optional for backlight adjustment. ImageMagick is used
by the Island capture comparisons. The diagnostic Labwc environment uses
temporary extracted packages and the GPU render node.

## Try the MyArch Hyprland configuration

From the local console, open the repository root and launch the
[standalone candidate](../../experiments/visual/hyprland/hyprland.lua).

```sh
start-hyprland -- -c "$PWD/experiments/visual/hyprland/hyprland.lua"
```

| Keys | Action |
| --- | --- |
| Super+Enter | Open Kitty |
| Super+1 through Super+9 | Switch workspace |
| Super+Shift+1 through Super+Shift+9 | Move the focused window to a workspace |
| Super+arrow | Focus in that direction |
| Super+Q | Close the focused window |
| Super+Shift+Esc | Return to the console |

For local input or output overrides, set `MYARCH_HYPRLAND_LOCAL` to the
absolute path of a private Lua file before starting the session.

Inside Kitty, change to the repository root, run the preflight and start
the bar in the foreground.

```sh
./experiments/visual/straight-bar/run_live.py --check
./experiments/visual/straight-bar/run_live.py
```

Stop the bar with Ctrl+C. Check that the top reservation is released, then
use the compositor's exit shortcut. A normal session can be started with
its usual configuration path when leaving the pilot.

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
