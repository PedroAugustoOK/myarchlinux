# Disposable Arch login and encrypted root

This round integrates GNOME Keyring through greetd's PAM service and tests
an encrypted Arch root and offline recovery on separate virtual media. The
repository contains the [guest fixtures](../../experiments/integration/security)
and the [study they implement](2026-12-15-keyring-and-encryption-study.md).
The comparison base is `3f46fe6`.

## Login policy

The candidate PAM service `myarch-keyring` includes Arch's existing
`greetd` authentication, account and session rules. It adds the optional
GNOME Keyring auth hook and the optional `auto_start` session hook after
the stock rules. The [PAM file](../../experiments/integration/security/greetd-keyring.pam)
is a separate service. The fixture's `[general]` section chooses it for
user login and keeps the greeter on the stock service. This keeps the
change scoped to logins that opt into it. Password change, fingerprint
login and automatic login each need their own validation before adoption.
[greetd IPC protocol](https://man.archlinux.org/man/greetd-ipc.7.en),
[GNOME Keyring PAM documentation](https://wiki.gnome.org/Projects/GnomeKeyring/Pam)

The probe uses the same greetd IPC as the MyArch greeter. It sends a wrong
password before the first successful login. The user session queries the
default alias and `Locked` property before its first item request. It writes
and later reads a generated value through libsecret and checks that a fresh
greetd login gets a different D-Bus provider process. The final phase
temporarily removes the keyring PAM module in the guest and checks that a
valid password can still start the session.

## Replay in a disposable guest

The pilot used QEMU with KVM, OVMF, an Arch `linux` kernel and the matching
local kernel modules. Use a kernel with the VirtIO block, device mapper,
dm-crypt and ext4 modules included in the
[initramfs configuration](../../experiments/integration/security/mkinitcpio.conf).
The host launcher needs Python. It boots using OVMF and QEMU's direct kernel
loading, with a fresh copy of the firmware variable store on each run. It
disables guest networking and attaches only regular image files from the
supplied directory. The guest scripts expect specific `virtio-myarch-*`
device IDs.

Prepare a scratch Arch root populated with signed packages. The exercised
guest used `filesystem`, `systemd`, `systemd-sysvcompat`, `dbus`,
`dbus-broker-units`, `greetd`, `gnome-keyring`, `libsecret`, `python`,
`shadow`, `e2fsprogs`, `util-linux`, `cryptsetup`, `bash` and the base
command utilities with their dependencies. The build used Arch package
archives with detached signatures verified against Arch's keyring. Extract
under `fakeroot` or build a guest through the Arch package manager in an
isolated destination. Preserve package modes and owners. Use an empty,
root-owned `/etc/machine-id` with mode `0644` so the boot can populate it
and unprivileged D-Bus processes can read it.

In the scratch root, add `guest.sh` and `keyring.py` under
`/opt/myarch-security`, `greetd.toml` as `/etc/greetd/config.toml`, and
`greetd-keyring.pam` as `/etc/pam.d/myarch-keyring`. Enable
`myarch-fixture.service` in the guest's `multi-user.target.wants` and place
the supplied service in `/etc/systemd/system`. The lab used a logind
drop-in with `NAutoVTs=0`, `ReserveVT=0` and `UserStopDelaySec=0`. The last
setting lets the fixture observe distinct providers immediately after logout.

Build `plain.raw` from that root with `mkfs.ext4 -d` on a new sparse file
of at least 1550 MiB, under the same `fakeroot` metadata used for package
extraction. Allocate a larger sparse `root.raw` and a 64 MiB `backup.raw`.
Generate four distinct random ASCII fixture values with no trailing newline
in a private directory as `daily`, `recovery`, `wrong` and `backup`. Create
`keys.raw` as an ext4 image containing those four files at its root. The
key image is attached read-only during provisioning and the offline recovery
phase. During a cold boot, the host harness types the relevant test value
into the guest's serial prompt. The fixture keys are separate from the
kernel, initramfs and encrypted root image.

Run [vm.py](../../experiments/integration/security/vm.py) with paths to
QEMU, its data directory, OVMF code and variable templates, the kernel,
initramfs, images and generated keys. Use `--help` for the exact flags. Run
`provision` first. Copy the resulting `root.raw` to a separate `restore.raw`
before running `restore`. Then run `login` and `recovery` as separate cold
boots. Start each replay with fresh destination images. Completion requires
each phase's `MYARCH-SECURITY ...: pass` marker and a clean QEMU exit.

The provisioning phase writes a checksummed sample and an encrypted backup
of both the sample and the LUKS header. In `restore`, the runner erases slots
only on the separately identified virtual copy, verifies that opening it
fails, restores the header and confirms the sample checksum. It removes
the sample from that copy, restores the file independently from the backup,
and checks the checksum again. The Argon2id costs in the guest script are
for this disposable test. Set storage and boot policies separately for an
actual installation.

## What the pilot covers

The reference environment used QEMU 11.1.4, OVMF 202611, Linux
`7.3.8-arch1-1`, systemd 262.2, D-Bus Broker 37, greetd 0.10.3,
GNOME Keyring 51.1, libsecret 0.21.8.2 and cryptsetup 2.8.9. The final
run completed all four phases and all QEMU processes exited cleanly.

| Phase | Verified result |
| --- | --- |
| Provision | Both generated credentials opened the LUKS2 volume. The wrong credential was rejected. The volume held the guest root and the independent backup volume held its header backup and the sample file. |
| Daily cold boot and login | The early prompt rejected the wrong disk credential and accepted the daily one. The guest mounted the mapped root and read the sample checksum. greetd rejected the wrong account password. Two valid logins used separate Secret Service processes, reported Login as the default and already unlocked, and recovered the same generated item. The valid login also succeeded with the optional PAM module absent. |
| Recovery cold boot | The independent disk credential mounted the same encrypted root and the sample checksum matched. |
| Offline restore | Erasing all slots made the virtual copy inaccessible. The header restored access, and the sample restored from the backup matched its original checksum. |

The test uses ext4 inside the encrypted volume. The notebook's filesystem,
boot manager, and physical recovery media require separate acceptance. The
OVMF boots used the unsigned lab configuration. Signed UKI publication,
Secure Boot and TPM onboarding remain outside this result.

For a later notebook keyring pilot, preserve the existing greetd
configuration and keep the stock PAM service available. Restore the
original service selection from a working console to roll back. Recheck
the existing collection and application policies before enabling automatic
unlock. Changing the service selection cannot migrate items between
collections. A physical Hyprland login, Helium, Flatpak and NetworkManager
credentials remain separate acceptance checks.
