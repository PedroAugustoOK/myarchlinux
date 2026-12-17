# Resume MyArch on a new Arch machine

The December 16 move is a **clean Arch install and Git recovery** from a
Galaxy Book2 to a ThinkPad T14 Gen 5 AMD. Use published `main` for
development. The [December 8 reinstall notes](arch-reinstall.md) describe
the earlier notebook. Its tag, partition layout and installed package list
are historical references.

## Before retiring the old machine

Keep the old disk intact until the new machine works. Prove access to GitHub
and account recovery from another device. Verify a private backup of work,
documents, keys, credentials, personal wallpapers, local themes and any
study inputs needed later. Open representative restored files. Git contains
neither the personal backup nor a bootable image. Preserve old configuration
for comparison and restore personal files selectively.

## First boot and development

1. Follow the [Arch installation guide](https://wiki.archlinux.org/title/Installation_guide)
   for the target. Start with the [project baseline](../decisions/0004-system-baseline.md),
   a usable local console, `linux`, firmware, networking, a normal account,
   `git` and `python`. Keep a recovery medium available. Select disk, encryption,
   bootloader, keyboard and locale locally. The QEMU security fixtures use
   disposable disks and are unsafe for installation.
2. For the AMD target review [amd-ucode](https://archlinux.org/packages/core/any/amd-ucode/),
   [Radeon firmware](https://archlinux.org/packages/core/any/linux-firmware-amdgpu/)
   and [Mesa](https://archlinux.org/packages/extra/x86_64/mesa/).
   [Vulkan Radeon](https://archlinux.org/packages/extra/x86_64/vulkan-radeon/)
   is a separate option for Vulkan workloads. Verify the actual GPU driver,
   Wi-Fi chipset and sound devices. Leave the Samsung's Intel microcode and
   Intel media driver choices out of the generic package list.
3. Confirm console login, network, DNS and a fresh SSH connection if using
   the two-machine workflow. From the normal account, use a full clone in a
   new directory. The inventory works over SSH before Hyprland starts.

```sh
git clone https://github.com/PedroAugustoOK/myarchlinux.git
cd myarchlinux
git status --short --branch
git log -1 --oneline
python -B tools/check-portability.py
```

Read [the active round](current-task.md), verify Git identity and push access
privately, and record the observed gaps. The check queries the local package
database and reads selected kernel attributes and configuration file presence.
It makes no changes. No serials, account names, network names, addresses or
credential contents are requested in the report. Review it before sharing.

- `missing_from_reference` lists differences from a selected desktop baseline.
  A null result means the pacman query failed. Alternative providers and
  optional features need review. Installed packages alone cannot establish
  active drivers, firmware loading, service ownership or Qt compatibility.
  Optional groups include the ThinkPad capture tools, desktop integrations,
  package sources, full editor tools, lab fonts and Vulkan on AMD graphics.
  Review the role resolver,
  MIME handlers, per-user assets, plugin revisions, MCP environment and
  actual playback separately. The music player is a personal choice.
- `hardware` reports visible devices. No render node may reflect permissions
  or a missing driver. A PCI display can exist before graphics bind. Zero
  batteries, radios or backlights can be legitimate on a desktop. A threshold
  attribute alone grants no write capability.
- `review_existing_files` flags local overrides for review. Start with the
  automatic monitor rule and fresh power state. Choose the keyboard in the
  console, greeter and Hyprland separately. Verify punctuation on the local
  keyboard before using passwords. Keep the previous login path available.

## Recover the reviewed session for comparison

The installed bar combined a reviewed revision with selected later controls.
A full clone can reconstruct that reference without access to the Samsung.

```sh
reference=$(bash tools/stage-reviewed-session.sh)
printf '%s\n' "$reference/experiments/visual"
```

This creates a private temporary tree for comparison only. It never installs
or starts the desktop. It retains the previous power adapter. Use the current
source for the new portability fixes. The [audit](../audits/2026-12-16-notebook-portability.md)
records exact revisions, coverage and exclusions. Do not point a system
greeter at a user-writable tree. The old deployment scripts expect particular
previous installations and hashes. They cannot bootstrap a clean machine.

## Validate before adopting the desktop

- Check [typography](typography.md), Qt compatibility and the isolated
  preview. Run `python -m unittest discover -s tests -p test_straight_bar_preview.py -v`.
  Check [application roles](hyprland/applications.md), including
  `xdg-terminal-exec`, and keep a working way back to a console.
- From an existing local Hyprland session, run
  `python experiments/visual/straight-bar/run_live.py --check`. Review
  [the foreground pilot](../visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot)
  before changing autostart. Validate the terminal, launcher, output scaling,
  keyboard layout, function keys, touchpad, TrackPoint, external monitor and
  dock. Check Wi-Fi, Bluetooth, speakers, microphone and brightness.
- Check UPower, one power-profile provider, lid behavior and lock before
  sleep. Record charge thresholds read-only. Keep the Samsung helper and
  policy off the ThinkPad. Verify [login](../visual/greeter/README.md) in a
  separate trial with console recovery. Keep PAM, keyring and disk changes
  in their own rounds.
- If a trial fails, exit the foreground process, keep the original session
  and restore any changed local overrides from their private copies. The
  inventory and comparison tree require no system rollback. A previous
  installation's backup directories belong to that installation.
