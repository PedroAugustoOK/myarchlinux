# ThinkPad keyring and storage readiness

Baseline `ce535e4`, local plan `5f91f46`. The owner supplied two ZIPs under
Downloads/Cripto. Both passed ZIP integrity checks. Each includes one
report, one Python collector, one shell lab and one JSON evidence file.
These are reference studies. No recovery media, disk image or backup was
part of either archive. The [initial comparison](2026-12-15-keyring-and-encryption-study.md)
and [disposable Arch pilot](2026-12-15-disposable-login-and-luks.md) remain
the earlier evidence. No collector ran on the ThinkPad.

## Reproduction

Reviewed the two scripts and ran Bash syntax checks before isolated
execution. Both used an unprivileged account, private Bubblewrap namespaces,
temporary storage and generated credentials. Compared parsed output with
each archive's `laboratorio` records.

- The stock cryptography lab matched all five records with cryptsetup
  2.8.9. It created a temporary 48 MiB file and two copies with no host
  block devices, mounts or mappings. Only A worked initially, then both
  credentials, then only B. Restoring the earlier header to a copy
  reauthorized A. Restoring the later one to another copy authorized B.
  This tests header recovery only.
- Fetched Arch GNOME Keyring 51.1 and GCR 3.41.2 into private staging.
  Verified detached signatures with gpgv against the distributed Arch
  keyring and checked signer fingerprints against its revocation list.
  For this test only, exposed the extracted daemon and its GCK and GCR
  libraries read-only under a private path. Adjusted the host executable
  precheck, private search paths and absent D-Bus configuration directory.
  Kept the four scenarios, private buses and assertions unchanged.
  All four records matched. The text collection retained a literal test
  marker. The protected Login collection did not. A pre-existing text
  default still received new writes after Login creation. Switching the
  alias changed the destination of later writes and left old items in
  place. This lab exercises the daemon directly, outside PAM.

## Login preflight and rollback

The active greetd 0.10.3 service reads `/etc/greetd/myarch.toml` on tty3.
The stock PAM chain includes system-local-login, system-login and
system-auth. The inspected stack lacks GNOME Keyring hooks. libsecret
was present. The provider package was absent. The session bus listed no
owned or activatable Secret Service and the standard user keyring
directories were absent. No credential contents were read. The independent
tty1 getty was active and enabled. A physical console login remains untested.

A private candidate used the [guest PAM rules](../../experiments/integration/security/greetd-keyring.pam)
in a separate `myarch-keyring` service. The candidate sets
`general.service` to that service and pins `default_session.service` to
`greetd` for the greeter. Parsed TOML equality after removing these two
settings verified the original session command, account, terminal and
all remaining settings. Retained the host's profile behavior. The stock
PAM services stay unchanged. The two optional hooks use the existing
login password and start the daemon through PAM.
[GNOME Keyring PAM integration](https://wiki.gnome.org/Projects/GnomeKeyring/Pam)

Before deployment, recheck the host and provider state, preserve the
greetd configuration and service selection, and verify the package
transaction. The Arch package's install hook globally enables a user
socket. This affects future sessions. Record the previous socket state.
Install the PAM service first and switch the greetd configuration last.
Avoid restarting the active graphical session. After the next fresh
greetd start and password login, confirm the default alias is Login
and already unlocked without a second prompt. Use a disposable item
across sessions. Check browser, Flatpak and NetworkManager separately.
The proposed hooks do not change the password-change stack. A password
change after enrollment needs a separate keyring synchronization check.

For rollback from tty1, restore the saved original TOML before retiring
the added PAM service. Use a planned fresh start after saving work.
Review user socket state and package consumers before any removal.
Preserve user collections. Do not create a passwordless default.

## Authorized ThinkPad deployment

After review at `08d222b`, the owner approved login integration and
storage planning only. Local deployment plan `7cf8e16`. The package
transaction installed gnome-keyring 1:51.1-1 and gcr 3.41.2-2. The
previously absent user socket is globally enabled by the Arch package.
The running session had no active socket or daemon at inspection.
Secret Service became activatable. No collection was created for the
logged-in account and no session was interrupted.

- The original `myarch.toml` and `greetd.pam` are in the root-only
  `/root/myarch-keyring.*/` backup created for this deployment. Confirm
  the saved files against the deployment before rollback. The saved
  stock PAM service still matched `/etc/pam.d/greetd`.
- Wrote the reviewed rules to `/etc/pam.d/myarch-keyring` first and
  atomically replaced `/etc/greetd/myarch.toml` last. Both are root-owned
  mode 0644. Compared the installed bytes to the private candidates.
  The original tty and greeter command remain unchanged. Rollback only
  needs the matching original TOML to select stock login again. Preserve
  the working console until a subsequent boot and login succeed.
- Detailed pacman checks for greetd, GCR and GNOME Keyring reported no
  altered files. The package database check passed. The installed daemon
  and PAM module matched the checked archives. Repeated all four scenarios
  with installed binaries in Bubblewrap, retaining only the empty private
  D-Bus directory adjustment. All four matched.
- A temporary libpam probe called pam_start and pam_end without attempting
  authentication. The GNOME module was loaded for myarch-keyring and absent
  for greetd and login. Both isolated cases in `tests/test_greeter.py`
  passed offscreen and again with Cage. These verify the view and simulated
  IPC. They do not establish a real password login or unlock.
- The existing greetd process predates this change. After a planned reboot,
  use a normal password login. Check for an acquired Secret Service name
  with activation disabled, then use ReadAlias for default and inspect
  only the Login collection's Locked property. Expect Login and false.
  Stop for review if another collection is the default. Confirm a synthetic
  item's persistence across a second sign-in separately. Keep browser,
  network credentials and password-change policy outside this check.

## First physical login

Following the owner's reboot at `b545af6`, `loginctl show-session self`
reported an active Wayland session on tty3 using `myarch-keyring`.
The PAM file matched the reviewed rules and the current boot journal
explicitly reported that PAM unlocked the login keyring. The independent
tty1 getty remained active. The socket and daemon were active with zero
daemon restarts. The keyring directory and Login file had modes 0700
and 0600 respectively.

An acquired-name query identified GNOME Keyring as the existing Secret
Service owner. With `busctl --user --auto-start=no`, ReadAlias for
`default` returned the Login collection. Its Locked property and the
same property through the default alias were both false. No item
enumeration, reads, writes, manual unlock or service restart occurred.
Application-specific storage and a synthetic item across two physical
logins remain separate checks. The LUKS2 plan is unchanged.

The running bar inherited both Flatpak export paths. The live preflight
passed, Quickshell owned notifications, Hyprland reported no configuration
errors and both systemd managers listed no failed units.

## Storage boundary

The root and home Btrfs subvolumes resolve directly to the same internal
partition. The EFI mount is FAT. The active swap device is zram. The
booted manager is systemd-boot. Firmware reported Secure Boot disabled.
No independent backup or rescue medium was verified. The earlier VM used
ext4 and its test credentials and KDF costs apply only to that lab.

1. Preserve local commits, uncommitted work, user data, the keyring,
   required system configuration and boot files in a protected external
   backup. Verify a restore on separate storage and compare checksums.
2. Independently boot a rescue medium on this ThinkPad and verify keyboard,
   storage visibility, Btrfs and LUKS2 support, and access to the backup.
3. Rehearse the actual Btrfs layout, early unlock, systemd-boot entries and
   fallback in disposable media. Check independent daily and recovery
   unlocks, a rejected credential, cold boots and a protected header
   restore on a copy. Rehearse a failed boot update and rollback.
4. Decide the physical migration method and obtain explicit approval for
   its data-loss risks only after these checks. Do not reuse a password
   exposed in conversation. Protect earlier header copies as sensitive
   authorization material. [cryptsetup precautions](https://man.archlinux.org/man/cryptsetup-reencrypt.8.en)
