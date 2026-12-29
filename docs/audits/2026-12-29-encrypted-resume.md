# Protected hibernation on the ThinkPad

The owner asked to implement LUKS together after the
[hibernation delivery](../project/notebook-power.md#hibernation).
Treat a plain swap file as out of scope. No disk key belongs in chat,
Git, a boot entry or an unprotected initramfs.

## Storage on the running machine

At `3097232`, the only internal disk contained a 1 GiB EFI partition
and a 953 GiB Btrfs partition shared by root, home, logs and the package
cache. The remaining space outside partitions was under 1 MiB. The
roughly 932 GiB free reported by df is inside Btrfs. The internal disk
had no LUKS layer, and zram was the only active swap. No independent
rescue or backup device was visible during inspection. This does not
establish what the owner has offline.

The current launcher is systemd-boot. Secure Boot was disabled. The
booted kernel matched the installed image. The udev mkinitcpio preset
had neither encrypt nor resume. The console keymap was br-abnt. A TPM
was visible. This round uses a passphrase and an independent recovery
credential. It does not enroll a TPM or change firmware trust.

## Reproduce the disposable test

The [lab](../../experiments/integration/security/resume/lab.py) runs as
an ordinary user with KVM access. It creates private temporary files
under /tmp, including a separate FAT EFI disk, a sparse 4 GiB LUKS2 disk
and a copy for header recovery. The harness accepts no block device
arguments. It does not attach a network or the host filesystems.
The [guest hook](../../experiments/integration/security/resume/guest.sh)
is for that initramfs only. Never install it in a host image.

Use Arch with an installed kernel matching the running release, mkinitcpio,
cryptsetup, btrfs-progs, util-linux, systemd-boot EFI binaries, mtools,
QEMU x86 and OVMF. The guest uses 2560 MiB RAM. The host needs additional
memory for temporary files and cryptsetup. From the repository root run

```sh
python experiments/integration/security/resume/lab.py
```

For the observed run, QEMU 11.2.0, OVMF 202611, mtools and dependencies
were extracted to a temporary location after comparing package hashes to
the local pacman database and checking detached signatures against Arch's
packaged public keys. Point PATH and LD_LIBRARY_PATH at the extracted
bin and lib directories and pass `--firmware` and `--qemu-data` to select
the supplied edk2/x64 and qemu data directories. The test uses Linux
7.3.11-arch1-2, systemd 263, mkinitcpio 42.2 and cryptsetup 2.8.9.
The image builder warned about optional qat_6xxx firmware.

1. Boot through OVMF and systemd-boot. Reject a wrong generated credential,
   accept the daily one and create the Btrfs subvolumes @, @home, @log,
   @pkg and @swap. Obtain the actual page offset of a 2 GiB Btrfs swap file.
2. Erase key slots on the **copy only**, observe rejection, restore its
   saved header, check the daily credential, then cold boot the copy with
   the independent recovery credential and read the Btrfs fixture.
   The message about no usable key slot is expected during this check.
3. Boot the original virtual disk with the mapped device and offset in
   the loader entry. Verify both against sysfs and the current mapping.
   Activate swap and request kernel hibernation in the guest. Require
   QEMU to exit before the resumed marker.
4. Start a new QEMU process with the same virtual media and firmware
   state. Unlock LUKS before the resume hook. Check continuation after
   the kernel sleep call, the same boot ID, swap deactivation and clean
   unmount. A marker on disk rejects a second cold run of the saving step.

The final replay completed all four boots and printed
`Encrypted resume passed`. An early serial input race was resolved by
waiting for the guest prompt to settle. The first saved session did resume
but failed cleanup because a test symlink ran swapon during teardown.
Packaging the real swapoff binary fixed the fresh replay. The final hook
also runs its checks in a separate fail-fast subshell.

A second uninstalled build used a temporary copy of the notebook preset
with encrypt and resume inserted between block and Plymouth. Inspection
found NVMe, dm-crypt, cryptsetup, the keymap and the systemd resume binary.
The runtime order included keymap, encrypt, resume and then Plymouth. It
has not booted on the physical machine. Check the early text prompt on
the actual display before relying on that order.

The guest runs in early userspace. It exercises kernel disk sleep and
the actual boot hooks. It does not simulate the ThinkPad's firmware,
NVMe controller, Plymouth, desktop, PAM or logind. The isolated Wayland
checks covered the desktop request separately. The earlier
[login and recovery lab](2026-12-15-disposable-login-and-luks.md)
covered a full ext4 guest.

## Proposed physical migration

Prefer a single LUKS2 data partition with the existing Btrfs subvolume
layout and a separate @swap inside the same mapping. Keep the EFI
partition separate. Encryption protects stored data. The unsigned boot
path still needs separate protection against tampering. If only swap
encryption is chosen, a dedicated persistent encrypted partition
requires space planning and separate unlock configuration. Do not
place an early-resume image inside a loop file requiring root to be
mounted first. [Kernel resume order](https://docs.kernel.org/power/swsusp.html)

1. Connect power and identify separate backup and rescue media by device,
   capacity and transport. Inventory all subvolumes, boot files, metadata,
   local changes, home, keyring, credentials and system configuration.
   Create an encrypted external backup. Restore to separate storage and
   verify contents, permissions, ACLs, extended attributes and checksums.
   Boot rescue media on this machine, verify the keyboard, unlock and
   read the backup. A snapshot on the internal SSD cannot cover disk loss.
2. Review the exact targets with the owner before an irreversible write.
   Prefer restoring onto a fresh encrypted layout after a verified restore.
   Rehearse the migration and boot-entry rollback on the backup copy first.
   The current partition spans almost the entire SSD. In-place encryption
   also needs a reliable backup and space for metadata.
   [cryptsetup precautions](https://man.archlinux.org/man/cryptsetup-reencrypt.8.en)
3. Enter new credentials directly at the local console, test both unlock
   paths and keep the recovery credential separate from the encrypted
   external header backup. A saved header may still accept a previously
   removed credential. [Header backup](https://man.archlinux.org/man/cryptsetup-luksHeaderBackup.8.en)
4. Restore the subvolumes and EFI files. Update fstab with the new
   filesystem identities. Create a 32 GiB swap file inside @swap and
   prefer zram for normal use. Derive the resume offset from this file
   on this machine. Use the unlocked mapper for root and resume. Retain
   early keyboard and keymap support, then unlock before resume and
   resume before mounting root. Verify the generated image and a
   separately bootable encrypted recovery entry. The former unencrypted
   boot entry alone cannot recover a reformatted disk.
   [Btrfs swap](https://btrfs.readthedocs.io/en/latest/Swapfile.html)
5. Check cold boot, recovery unlock, data, desktop login and application
   state before enabling the [idle opt-in](../project/notebook-power.md#hibernation).
   Test manual hibernation before the locked timeout. Resume with the
   matching kernel. Never boot a different OS against a saved session.
   If cold boot fails without a saved image, use the tested rescue medium
   and protected backup to restore the verified layout and boot files.
