# Keyring and disk encryption study

The studies inform two independent MyArch experiments. The first would test
a password login through greetd with GNOME Keyring. The second would boot a
disposable Arch installation with LUKS2 and exercise recovery. The observed
behavior supports keeping disk unlock, session authentication and application
secret storage separate in the design.

## Sources and scope

The owner supplied `Omarchy-Keyring-Codex` and `Omarchy-Criptografia-Codex`
in Downloads. Each contains a report, a Python collector, a shell laboratory
and recorded JSON results. The reports identify Omarchy 4.6.1 at
[`9cf54d3`](https://github.com/omacom/omarchy/tree/9cf54d3968224fa84cb3e8e8c326b62a0f6f4a6c).
The encryption report also identifies the ISO source at
[`8942f19`](https://github.com/omacom/omarchy-iso/tree/8942f190496a2205f2f38536d3c7feb6ca427f96).
The installed Omarchy source comparisons, boot observations and benchmarks
are attributed to the supplied studies. They describe the reference host.
This audit repeats the two synthetic labs on Arch and checks the MyArch
notebook separately against the repository baseline `bab5b7a`.

In the keyring study, sections 2.2 and 5 tie the Omarchy default collection
to its installer and measure behavior with a separate `login` collection.
Sections 5 and 10 of the encryption study distinguish verification of the
boot files from the LUKS header recovery experiment. A Unified Kernel Image
can include the kernel, initramfs and command line in a single PE file.
Firmware state and verification of the exact booted artifacts require
separate evidence. [UKI specification](https://uapi-group.org/specifications/specs/unified_kernel_image/)

## Notebook inventory

The live Wayland session reported `Service=greetd`. The configured greeter
provides the regular session and has no `initial_session` stanza. The QML
responds through the greetd protocol and launches Hyprland after greetd
accepts authentication. The relevant baseline source is
[`shell.qml` at `bab5b7a`](https://github.com/PedroAugustoOK/myarchlinux/blob/bab5b7a/experiments/visual/greeter/shell.qml#L67)
and the [greeter runtime guide](../visual/greeter/README.md#theme-and-deployment).

The read-only comparison followed the greetd PAM includes through
`system-local-login`, `system-login` and `system-auth`. It checked the
provider package and the acquired and activatable names on the graphical
user's D-Bus, with activation disabled. This notebook does not currently
provide the GNOME Keyring integration described in the studies. Application
credential backends, existing keyring items and browser data were outside
this inventory.

For storage, `findmnt` identified the filesystems behind `/`, the home
directory and `/boot`. The Btrfs sysfs device list and `lsblk` checked the
underlying topology. `/proc/swaps` and the zram `backing_dev` attribute
distinguished memory swap from persistent storage. `bootctl status` supplied
the firmware indicators. The notebook's detailed storage and boot posture
was reported to the owner in the session. The public record omits raw host
output and device identifiers. Boot artifact verification, external backups
and recovery media remain untested.

## Isolated results

Run the supplied labs as a regular user from their respective study
directories. The scripts require working Bubblewrap user namespaces. The
keyring script also expects the daemon and client on the paths it checks.

```sh
bash criptografia-laboratorio.sh
bash keyring-laboratorio.sh
```

Both supplied shell labs passed `bash -n`. The LUKS2 lab ran as supplied with
cryptsetup 2.8.9 and Bubblewrap 0.13.1. Its private `/dev` was checked for
block devices and its tests targeted a scratch file and two copies. No
device mapping or filesystem mount was part of the experiment.

| Synthetic LUKS2 image | Slots | A accepted | B accepted |
| --- | --- | --- | --- |
| Initial | 1 | Yes | No |
| B enrolled | 2 | Yes | Yes |
| A removed | 1 | No | Yes |
| Old header restored to a copy | 1 | Yes | No |
| Current header restored to a copy | 1 | No | Yes |

The results match section 10.1 and the supplied JSON. Restoring the prior
header restored the prior authorization on the copy. Treat header backups
as sensitive recovery material and track them when retiring a credential.
The test confirms unlock authorization for the synthetic header. Data
restoration and real boot require different tests. [cryptsetup manual](https://man.archlinux.org/man/cryptsetup-luksHeaderBackup.8.en)

The keyring lab initially stopped because the daemon was unavailable on the
host. GNOME Keyring `1:51.1-1` and GCR `3.41.2-2` were fetched from the
configured Arch mirror. Detached signatures were checked with `gpgv` and
the Arch package keyring, and the signer fingerprints were checked against
the distributed revocation list. A temporary copy of the script bound the
extracted daemon and its two GCR libraries read-only into the sandbox and
used an empty D-Bus config directory where the host directory was absent.
The host package database was untouched. Each scenario retained its own
private D-Bus, temporary home and temporary runtime directory. The test
used the host libsecret `0.21.8.2-1` client inside the sandbox.

| Synthetic keyring case | Default after the run | Observation |
| --- | --- | --- |
| Omarchy text collection | `Default_keyring` | Marker appeared in the file and was recovered after restart without a password. |
| Password initialized Login | `login` | No literal marker was found. The marker was recovered after restart and unlock. |
| Both collections | `Default_keyring` | Creating Login left the old default in place. The marker was recovered while Login had been reported locked. |
| Default changed | `login` | The switch survived restart. The old marker stayed in the old file and the new marker was recovered after unlocking Login. |

All fields matched the supplied JSON for all four scenarios. The text
collection also reported `Locked=true` immediately after restart, before
the first lookup opened it without a password. `Locked` is a runtime state.
The API does not require every collection to use a master password. A
change to the `default` alias selects the collection for writes that use
that alias. Existing items remain in their original collection.
[Secret Service specification](https://specifications.freedesktop.org/secret-service/latest-single/)

## Proposed follow-up and acceptance

1. Run the next keyring pilot with greetd and GNOME Keyring in a disposable
   Arch login. The daemon laboratory exercised `--unlock` directly and
   leaves PAM untested. Confirm the password login can open a protected
   `login` collection, check that `default` resolves to it, and round trip
   a synthetic item across logout and a fresh login. Verify that a wrong
   login password fails, and a missing or failed optional keyring module
   still allows a valid desktop login and console recovery. Test the actual
   Helium and Flatpak credential flows with disposable profiles before
   changing either application. NetworkManager agent behavior needs its
   own saved-profile and reconnect tests. [GNOME Keyring PAM](https://wiki.gnome.org/Projects/GnomeKeyring/Pam)
2. Prototype fresh LUKS2 installation on an empty virtual disk in a UEFI VM.
   Confirm daily and offline recovery credentials independently, verify a
   protected backup restore to a separate disk, and exercise both current
   and previous boot artifacts. If testing signed UKIs, verify that a
   modified artifact is rejected and a failed publication preserves a
   working boot entry. Leave any notebook migration pending an independently
   booted rescue medium and verified backup restore.
3. If a shell surface is needed, start with metadata fixtures for service
   availability, the default collection's lock state and independently
   verified storage facts. Keep credential prompting with greetd, the
   provider or the early boot environment as appropriate. Keep unknown
   states visible. Test service loss and recovery before adding an indicator
   to the bar.

This is an audit and test plan. It does not select a permanent provider,
create a migration or change the notebook installation. The current
[reinstall and recovery guide](../project/arch-reinstall.md) remains the
reference for restoring the project.
