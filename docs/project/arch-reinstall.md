# Clean Arch reinstall and MyArch recovery

For the current move, use the [machine handoff](machine-handoff.md) on
`main`. This earlier recovery record uses the historical GitHub tag
`pre-arch-reinstall-2026-12-08`.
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
The [first inventory](https://github.com/PedroAugustoOK/myarchlinux/blob/47eb2f5/docs/project/current-task.md#result-and-review) records the base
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
| Desktop pilot | `hyprland`, `foot`, `xdg-terminal-exec`, `quickshell`, `ttf-dejavu`, `qt6-declarative`, `qt6-wayland`, `qt6-multimedia`, `qt6-multimedia-ffmpeg`, `python-gobject` |

`brightnessctl` is optional for backlight adjustment. ImageMagick is used
by the Island capture comparisons. The diagnostic Labwc environment uses
temporary extracted packages and the GPU render node.

## Try the MyArch Hyprland configuration

From the local console, open the repository root and launch the
[standalone candidate](../../experiments/visual/hyprland/hyprland.lua).

```sh
start-hyprland -- -c "$PWD/experiments/visual/hyprland/hyprland.lua"
```

Hyprland starts the MyArch bar when this standalone session starts. The
versioned system modules and optional personal files are described
in the [layered configuration guide](hyprland-configuration.md). System
configuration shortcuts use Super+Ctrl.

| Keys | Action |
| --- | --- |
| Super+Enter | Open the selected default terminal |
| Super+Shift+F / B / M / N | Open the selected file manager / browser / music player / text editor |
| Super+Space | Open the application launcher |
| Super+Ctrl+T | Open the theme selector |
| Super+Ctrl+Space | Open the wallpaper selector |
| Super+1 through Super+9 | Switch workspace |
| Super+Ctrl+P / L / I | [Notebook power, lock and stay awake](notebook-power.md) |
| Super+Page Up / Page Down | Cycle workspaces 1–10 with wraparound; dedicated keys or keypad 9/3, with either Num Lock state |
| Super+Shift+1 through Super+Shift+9 | Move the focused window to a workspace |
| Super+arrow | Focus in that direction |
| Super+W / Super+F / Super+T | Close, fullscreen, or float the focused window |
| Super+O | Toggle the [pop/pin state](hyprland/window-pop.md) of the focused window |
| Super+left drag / Super+right drag | Move or resize a window |
| Super+Shift+Esc | Exit Hyprland |

To run the bar separately in another Hyprland session, use the foreground
entry point from a terminal at the repository root.

```sh
./experiments/visual/straight-bar/run_live.py --check
./experiments/visual/straight-bar/run_live.py
```

Stop a manually started bar with Ctrl+C. Ctrl+Alt+F1 switches to the
original console when the pilot runs on `tty2`.

To select Foot from clients using `xdg-terminal-exec`, put `foot.desktop`
first in `${XDG_CONFIG_HOME:-$HOME/.config}/xdg-terminals.list`.
Verify the selection with `xdg-terminal-exec --print-id`.

## Configure the notebook language

Enable `pt_BR.UTF-8 UTF-8` in `/etc/locale.gen`, run `sudo locale-gen`,
then run `sudo localectl set-locale LANG=pt_BR.UTF-8`. Confirm with
`localectl status` and `locale -a`. Existing terminal sessions can
retain their inherited environment until the next login. Environment
overrides such as `LC_ALL` take priority over `LANG`.
[Arch locale guide](https://wiki.archlinux.org/title/Locale_%28Portugu%C3%AAs%29).

The notebook previously generated and selected Breton (`br_FR.UTF-8`).
The repair disabled it in `/etc/locale.gen`, moved its installed message
catalogs to `/var/backups/myarch-locale-before-pt_BR`, and added
`NoExtract = usr/share/locale/br/* usr/share/locale/br_FR/*` under
`[options]` in `/etc/pacman.conf`. This keeps subsequent package
upgrades from restoring the catalogs. The Brazilian keyboard layout
is configured separately. [pacman.conf manual](https://man.archlinux.org/man/core/pacman/pacman.conf.5.en).

To reverse the notebook repair, use the root-only backup to restore the
locale entries and move the `br` directory back under `/usr/share/locale`.
Remove the added `NoExtract` line, preserving later pacman configuration
changes. Run `sudo locale-gen` and restore the previous `LANG` with
`localectl`. The backup also contains the previous locale archive and
configuration files.

## Install and configure yay

Install the Arch build prerequisites, clone the AUR recipe into a working
directory, and review its `PKGBUILD`. Build and configure yay as the regular
user.

```sh
sudo pacman -S --needed base-devel go
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
yay -Y --save --combinedupgrade --diffmenu
yay --version
```

The preferences combine the repository and AUR upgrade menus and keep
the AUR recipe diff menu enabled. They are stored in the user's yay
configuration.
[Yay options](https://jguer.github.io/yay/man.html)

## Restore the Codex account switcher

After installing Codex CLI, install the repository's
[`cx-switch` script](../../tools/cx-switch).

```sh
install -D -m 755 tools/cx-switch ~/.local/bin/cx-switch
install -D -m 755 tools/cx-add ~/.local/bin/cx-add
```

Restore the profiles from the owner's encrypted backup to
`~/.codex/accounts/`. Existing numbered filenames work. Use one file
per ChatGPT login and workspace, for example `1.json` or `1-label.json`, with
mode `600` in the private `accounts` directory. The tools use `CODEX_HOME`
when it is set. Keep these credentials private.

To register another ChatGPT account on a headless notebook, run `cx-add 2`
from a separate SSH terminal, complete the device login in your own browser,
then repeat with `cx-add 3` for a third account. Use a separate private browser
session for each identity, and never paste device codes or authentication
files into chat. The helper uses an isolated private Codex home, requests
file-based authentication and checks the login identity. For a saved profile
that needs a new login, run `cx-add --renew 2`. In the browser, choose the same
ChatGPT account and workspace as the original profile. The helper verifies the
identity before updating the existing file. The renewed login takes effect
when selected with `cx-switch 2`. If device login succeeds and the profile
cannot be saved, keep the reported staging directory private for recovery.

Device login may need to be enabled in each account's security settings or by
the workspace administrator. See [OpenAI's authentication guide](https://learn.chatgpt.com/docs/auth#login-on-headless-devices).
The helper's temporary home uses file-based storage; admin-enforced restrictions
can override that setting. No browser login is complete until the user performs
it and the helper confirms the numbered profile was saved.

Finish other CLI or IDE sessions sharing the same Codex home before switching.
Run `cx-switch 1` with `~/.local/bin` on `PATH`. The switcher identifies the
active login by ChatGPT account and workspace, saves any newer credentials to
its numbered profile, then selects the requested login and launches Codex
with `--no-daemon`. Arguments after the number are passed to Codex. If the
current login predates the switcher, save its file-based authentication under
an unused number with mode `600` before the first switch. The switcher stops
when the current identity has no unique saved profile.

## Restore the Quickshell MCP

The project-scoped Codex configuration starts a pinned server from the
user cache. Recreate that environment on a fresh Arch installation.

```sh
myarch_mcp_venv="$HOME/.cache/myarchlinux/quickshell-mcp-2.17.0"
python -m venv "$myarch_mcp_venv"
"$myarch_mcp_venv/bin/python" -m pip install 'quickshell-mcp==2.17.0'
"$myarch_mcp_venv/bin/python" -m pip check
python tools/codex_mcp_probe.py --project-profile
```

The probe opens a fresh ephemeral Codex thread using the current profile,
compares the tool list to the project's nine allowed tools, and calls
the PanelWindow lookup and static QML validation. Start a new Codex
session to use the restored server.
