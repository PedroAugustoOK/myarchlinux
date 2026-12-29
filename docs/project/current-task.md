# Current task — LUKS2 and protected hibernation

- **Round** `protected-resume`
- **Comparison base** `3097232` on `main`.
- **Plan** `4cec98c`. **Lab delivery** `a3bf017`.
- **Status** Encrypted guest resume verified. Host migration awaits the
  coverage and independent media decision. No unencrypted swap.
- **Next action** Confirm whether the owner wants the whole data
  partition or only swap protected and which media are available.
  Identify any connected media read-only with the owner. Test a protected
  external restore and rescue boot before scheduling any migration.

## Owner instruction

> vamos implementar a criptografia luks juntos

This supersedes the unencrypted option below. The hibernation controls
remain installed and gated. Do not use credentials from the conversation.

## Plan

1. Recheck the [ThinkPad storage boundary](../audits/2026-12-16-thinkpad-security-readiness.md#storage-boundary).
   Confirm preferred coverage and available independent media with the owner.
2. Rehearse LUKS2 with Btrfs, early unlock, recovery and a mapped
   resume target on disposable storage. Keep host boot and user data
   unchanged. Verify the actual limits of the laboratory.
3. Document the migration, backup and rollback path for this notebook.
   Verify external restore and rescue boot with the owner before a
   physical cutover. Obtain specific consent for any irreversible step.

## Physical preparation checkpoint

> vamos começar

Continuing from `e119de1`. Check power, storage and existing media.
Stage an official Arch rescue ISO in Downloads, verify its published hash,
signature and required tools. Inventory backup sizes without copying
personal data. Confirm the scope and the physical targets with the owner.
Preparing the ISO does not authorize erasing a drive or restarting the
running session.

### Physical preparation result

Plan `a4661a9`. The read-only GPT verification passed. Corrected the
previous free-gap estimate from the GPT sector count. The mounted
inventory was about 24 GiB in apparent size before backup overhead.
The [rescue ISO](../audits/2026-12-29-encrypted-resume.md#rescue-iso)
passed both published digests and the release signature check.
Checked the EFI loader, kernel, package manifest and recovery paths in
the actual SquashFS. No package installation or boot changes were needed.

The machine was discharging. Only zram and the internal NVMe appeared
in lsblk. No external media were written. The ISO and its signature
are the only staged downloads. Removing those two files reverses the
staging step. The next step requires physical media and the owner's
choice of coverage. Verify the intended backup and rescue targets before
any write. No repository runtime code changed in this checkpoint.

## Result and review

Reviewed `3097232..a3bf017` against the plan. The
[rehearsal and physical migration guide](../audits/2026-12-29-encrypted-resume.md)
records the layout, dependencies, first failures, fixes and recovery.
The ordinary-user lab generated private test files and attached only
virtual drives. No passphrase, image or serial log was published.

- The final `experiments/integration/security/resume/lab.py` run passed
  with QEMU/KVM, OVMF and the Arch kernel. It tested wrong-key rejection,
  header restoration on a copy, daily and recovery unlocks, a real
  hibernation and the same guest boot ID after a second QEMU launch.
  Clean swap and mount teardown passed. Ruff, BusyBox ash syntax and
  `git diff --check` passed.
- A temporary build with the notebook hooks passed inspection. Removed
  all test images and temporary credentials. No host partition, fstab,
  initramfs, boot entry, key enrollment or active swap was changed.
  The shell still reports hibernation unavailable as expected.
- No external backup or rescue medium was connected at the final
  inspection. Physical recovery, failed boot rollback, migration and
  owner acceptance on the notebook remain open. Keep manual and timed
  hibernation gated until the encrypted target is ready.

## Previous round — Hibernation

- **Round** `hibernation`
- **Comparison base** `f89586f` on `main`.
- **Plan** `ed9c7ee`. **Shell delivery** `1ea5f9e`.
- **Status** Shell installed. Owner selected LUKS for the storage follow-up.

## Owner instructions

> agora trabalhe no hibernar.

> e também na tela de bloqueio se ficar muito tempo inativo.

## Plan

1. Recheck the current notebook against the previous power evidence.
   Inspect boot, swap, initramfs and logind. Keep the current session running.
2. Reuse both manual routes. Require a usable resume target and confirmed lock.
   Add a separate persistent locked-idle duration in Energy (30 minutes
   proposed, with Never), respecting input, stay awake and inhibitors.
3. Verify policy, UI and isolated Wayland dispatch with a substitute for
   system sleep. Review and deploy the shell with backups. Keep host
   activation separate. Record the unencrypted disk decision before
   reserving persistent swap or changing boot configuration.
4. For approved host activation, retain the original boot files and a recovery
   entry, verify the swap mapping and early resume hook, and require a
   normal boot into the prepared entry before offering hibernation.
   Document rollback and outstanding physical acceptance.

## Result and review

Reviewed `f89586f..1ea5f9e`. Both session routes share the capability
gate. The helper repeats the check and verifies the compositor lock
before requesting hibernation. A fresh Wayland timer starts while
locked. The separate persistent setting accepts Never. Manual use
remains possible with automatic stages paused on capable machines.
[Energy panel fixture](../visual/straight-bar/power/locked-idle.png)

- `python -m unittest discover -s tests` completed with 231 passes and
  three skips. The straight-bar preview and matrix reported 151 and 26
  passes respectively. `git diff --check` passed.
- All 15 notebook power tests and eight focused offscreen Qt checks
  passed, including wide Sharp and compact Rounded navigation.
- In disposable Labwc and Hyprland sessions with real swaylock, a
  synthetic power adapter and intercepted systemctl calls, checked
  keyboard adjustment, no request on an unlocked desktop, stay awake,
  simulated inhibition, input reset, one request per idle episode
  and manual dispatch with the automatic setting at zero. A separate
  2/4/6 second saver, lock and DPMS cycle requested hibernation 4.26
  seconds after lock with a four-second locked interval. Wake input
  left the session locked. No host sleep command was sent.
- Host inspection found a single-device Btrfs root without encryption,
  systemd-boot, a matching installed Arch kernel, 4 GiB zram only,
  resume device 0:0 and logind CanHibernate returning na. A private
  mkinitcpio build for the running kernel passed. lsinitcpio showed
  resume before Plymouth and included systemd-hibernate-resume.
  Removed the temporary build. Boot entries, fstab, swap and the
  installed initramfs are unchanged. No physical resume was tested.
- Compared all three live files with the baseline. After deployment
  the original and installed checksum manifests verified. Restarted
  just the bar through the installed launcher. Energy opened and
  closed, notifications reported ready and power IPC reported monitoring
  active, stay awake retained, the 1800-second setting disarmed and
  the expected unavailable reason. The physical session stayed unlocked.

### Shell recovery

Keep later changes. Compare `after.sha256` with the files under
`/usr/local/share/myarchlinux/experiments/visual/`. The backup at
`/var/backups/myarch-polish/hibernation-b1v1tfoj/` has the originals
and `before.sha256`. Restore the three relative straight-bar files
(power.py, IdleSettings.qml and PowerService.qml) with atomic renames,
verify and restart the installed bar with run_live.py. Recheck power
and notification readiness.

## Previous round — Screen saver, themed lock and idle controls

- **Round** `screen-protection`
- **Comparison base** `d360b98` on `main`.
- **Status** Installed and verified. Physical unlock and sleep remain open.
- **Plan** `f1bda0a`.
- **Delivery** `dd80b8a`.
- **Next action** Resume from published `main` for the next requested round. The owner can review the clock through Energy and test authentication from the physical seat.

## Owner instruction and authorization

> agora vamos trabalhar na nossa proteção de tela (código, funcionamento e design).
> Como vamos fazer?

> implemente tudo, leve o tempo que for

This approves all three parts of the proposed design, including deployment.
Preserve the current stay-awake choice. Keep disruptive tests off the live seat.

## Plan

1. Extract a responsive saver for each output. Use a dark theme-derived
   background, large clock, accent colon, local day and date, optional
   battery and restrained periodic movement. Respect motion preferences,
   stop wallpaper video and suppress banners while covering the desktop.
2. Keep authentication in swaylock. Share palette and launch behavior
   across idle, manual, sleep and logind entry points. Hold the saver
   through lock acquisition. Check failure handling and input dismissal.
3. Add persistent saver, lock and monitor-off deadlines (150, 300 and
   600 seconds), motion and battery controls plus preview to Energy.
   Honor inhibitors and manual actions. Verify display wake and lock
   ordering, adapter persistence, compact keyboard navigation and themes.
4. Run isolated Qt, Python and Wayland checks, including a real private
   locker. Review and publish. Compare and back up the installed files,
   deploy, verify session readiness and record recovery and remaining
   physical checks.

## Result and verification

The new [screen protection](../visual/straight-bar/power/README.md#screen-protection)
uses an independent clock surface on each output and a themed native
swaylock. The [energy settings](notebook-power.md#screen-saver-and-idle-settings)
persist three ordered deadlines and both visual choices. The saver stays
up during lock acquisition. Automatic display power checks the lock
when enabled. Wake input is also enabled in the Hyprland defaults.

- `python -m unittest discover -s tests` completed with 228 passes and
  three skips. An earlier run was interrupted. The completed run included
  151 straight-bar Qt passes and 26 matrix passes. The final focused rerun
  passed all eight Qt checks after exercising actual style selection and
  arrow navigation. Twelve notebook power tests passed.
- A private Labwc and Hyprland session used Quickshell, a synthetic power
  provider, wtype, a focused Wayland idle inhibitor and real swaylock.
  The test changed settings via the keyboard, previewed while stay awake
  was on and dismissed via Return. A second output exposed a lost focus
  issue on unplug. A single exclusive keyboard owner fixed Escape on the
  remaining display. A Qt-incompatible string method in the sleep guard
  command was replaced.
- Live timeout changes initially delivered Wayland idle events without
  the expected shell action. The new monitors are keyed by deadline.
  With a focused application holding the inhibitor there was no saver or
  lock through the test lock deadline. After release the 2, 4 and 6 second
  stages ran in order. Hyprland reported locked before cover teardown,
  then DPMS off. Keyboard wake restored power with the session still locked.
  No host password entry or physical sleep was tested.

### Review and deployment

Reviewed `d360b98..dd80b8a` against the plan and repeated the private
Wayland test with the final files. The keyboard adjustments, unplug,
inhibitor release, saver, native lock, DPMS off and locked wake passed.
This used a focused test client, not a specific browser or media player.
The first layer-surface inhibitor experiment was inconclusive and
Wayland traces showed idle events during that experiment. The focused
application fixture verified suppression and release.
`git diff --check` passed.

The five existing runtime files matched the baseline, and both new
paths were absent. All seven installed files matched the delivery after
atomic per-file replacement. Hot reload reported `Deadline is not a type`
and retained the old shell. A preflight and a bar-only restart via
Hyprland and the installed `run_live.py` loaded the delivery cleanly.
The session stayed unlocked. Energy opened and closed. Power reported
monitoring active, stay awake still on, 150/300/600 and both visual
preferences enabled. The swayidle process used the shared lock helper,
notifications were ready, the active theme reported no error, both
compositor wake settings were enabled and the output kept its scale.
Physical suspend, authentication and dock wake remain owner checks.

### Screen protection recovery

The backup at `/var/backups/myarch-polish/screen-protection-1lvmy03g/`
contains five originals and relative checksum manifests. Work from
`/usr/local/share/myarchlinux/experiments/visual/` and compare the live
files with `after.sha256` first. Preserve subsequent edits. Restore
`straight-bar/power.py`, `PowerService.qml`, `PowerPanel.qml`, `shell.qml`
in that directory and `hyprland/defaults/layers.lua` from the corresponding
backup paths. Move the new `straight-bar/ScreenSaver.qml` and
`straight-bar/IdleSettings.qml` aside once unreferenced. Keep personal
`idle.json` and power state. Verify `before.sha256`, Hyprland configuration,
the swayidle process, notification service and power IPC. Keep manual
locking available during a bar restart. No startup services or PAM
configuration were changed.

## Previous round — Update from the central menu

- **Round** `central-update`
- **Comparison base** `8b7b3f4` on `main`.
- **Status** Installed and verified.
- **Plan** `b832900`.
- **Delivery** `1c6555b`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> agora vamos adicionar a opção de atualizar, ele deve atualizar os pacotes, aur, temas, flatpaks, mise tools etc.
> Não precisa de uma janela no quickshell, apenas uma opção no menu central.

The owner authorizes implementing and deploying the update action. Test
transactions in isolation and leave the notebook upgrade to the owner.

## Plan

Enable the existing central menu entry in the desktop session. Hand off
directly to the output-aware package terminal and reuse the operation lock,
authentication, progress, default application preservation and result flow.
Run a full Arch upgrade, include AUR with yay, update user and system
Flatpaks and global mise tools when available. Report skips and failures.
Refresh the six owner theme palettes from their documented sources as
validated data while keeping personal wallpapers and theme selection.

Verify menu navigation, command scope, failure handling and palette
recovery with fixtures. Check live source compatibility read-only. Review
the published diff, deploy matching files with a backup and document
runtime verification, rollback and the next action.

## Result and verification

[Atualizar](../visual/straight-bar/installer-menu/README.md#update-the-system)
opens the package terminal directly. The same per-session lock excludes
other package operations. The update uses yay for a full upgrade, falls
back to pacman without yay, and runs Flatpak, global mise and owner palette
updates with separate error reporting. The active palette stays visible
until the new one has been applied successfully.

- `PYTHONPATH=tests python -m unittest test_package_installer test_directory_themes`
  passed 32 tests. The menu suite initially expected the disabled Update
  row. Its corrected wide and compact navigation checks passed alongside
  the new direct handoff check. `test_straight_bar_preview.py` reported
  149 Qt preview and 26 matrix passes.
- A disposable Wayland session exercised search, Return, focused floating
  Foot, exit and reopen twice. Authentication and mutations were stubbed.
  Changed palette data reached a test adapter through the theme refresh
  IPC while preserving the selection. The six upstream palettes currently
  match the bundled files.
- A private Flatpak store upgraded a real test runtime with closed stdin.
  The Arch mise binary ran the global upgrade command with an empty
  disposable home. An isolated yay invocation reached its pacman refresh
  through a deliberately failing sudo stub after correcting a test mount
  that had hidden the stub. The notebook was never upgraded.

### Review and deployment

Reviewed `8b7b3f4..1c6555b` and checked the command targets, lock,
noninteractive arguments and fallback paths. In a repeated private
Wayland check a failed theme adapter left the previous colors available.
A retry with the same new data reached the adapter and succeeded.
An unchanged refresh caused no extra application.

The four runtime files matched the comparison base before deployment
and `1c6555b` afterward. Quickshell reloaded in place. Its new theme
refresh IPC accepted a request and reported the same active selection
without an error. The live central menu opened and closed. No package
transaction was requested in the live session. The desktop has yay and
Flatpak. The mise stage will be skipped here until mise is installed.

An offline namespace also ran the installed terminal helper on a PTY
with stubbed sudo and yay, native Flatpak on empty stores and an extracted
mise binary. It attempted both Flatpak scopes and global tools, reported
the expected unavailable palette host, waited for a key and exited with
status 1. The extracted Arch package files were checked against the local
sync database hashes.

The full `python -m unittest discover -s tests` run completed with 225
passes and three skips out of 228 cases. `git diff --check` passed.

### Update recovery

The previous files and both SHA-256 manifests are in
`/var/backups/myarch-polish/central-update-q9xmjr7g/`. From
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`, check
`after.sha256` against the live files before restoring. If they match,
restore the saved `theme_catalog.py`, `package_installer.py`, `ArchMenu.qml`
and `shell.qml` with their saved permissions. Verify `before.sha256` and
the Quickshell reload. This restores the menu implementation. A future
package upgrade has its own transaction history. For color recovery see
[palette updates](../visual/straight-bar/themes/paired-owner-themes.md#palette-updates).

## Previous round — Confirm package removal in the review window

- **Round** `package-removal-confirmation`
- **Comparison base** `a2be619` on `main`.
- **Status** Installed and verified.
- **Plan** `d9ec82f`.
- **Delivery** `030a5ec`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> vamos corrigir algumas coisas:
> 1- ao aparecer a janela para confirmar faça a opção já pré-confirmada ser a de remover, e não a de voltar
> 2- faça não precisar confirmar nada na desinstalação (terminal), assim como é na instalação.

This authorizes changing the default action in the review and making the
terminal execute the confirmed transaction after normal authorization.
Tests use disposable package stores. The account switcher's remaining live
renewal stays recorded in its previous round.

## Plan

Focus Remove when the review is actionable. Keep Escape as the way back
and ignore repeated Enter events. Recheck the Arch review through native
resolution before and after authentication. Pass the reviewed package names
to pacman with its noninteractive option and its usual dependency checks.
Keep the Flatpak review guard and the existing terminal result and exit flow.

Check the keyboard interaction, the exact transaction arguments and a real
disposable pacman removal. Deploy the two runtime changes, verify the live
review without executing a host package removal, and update recovery.

## Result and verification

Both removal reviews focus **Remover** when actionable. Enter confirms
from that focus and Escape returns to the search. A blocked review focuses
**Voltar**. The terminal still authenticates when required. After the two
Arch plan checks, pacman runs with `-R --noconfirm` against the exact list
in the review, including its eligible dependencies. Its native dependency
checks and `.pacsave` handling still apply. Flatpak keeps its exact-ref
review guard. [Package removal guide](../visual/straight-bar/installer-menu/README.md#remove-installed-packages) ·
[pacman manual](https://man.archlinux.org/man/pacman.8.en#REMOVE_OPTIONS_(APPLY_TO_-R))

- Seventeen Python package tests and six focused Qt checks passed. The
  Qt removal test exercised both routes, Escape, the blocked state and
  keyboard confirmation from the default focus.
- Private Wayland confirmed focus after an asynchronous native dry-run
  review. In a disposable pacman root, the reviewed packages were removed
  with closed stdin. A dependency that became eligible after the final
  review survived. Native dependency refusal and `.pacsave` were checked.
- Both runtime files match `030a5ec`, and the installed Quickshell process
  opened both package removal panels after reload. The notebook check
  opened the catalogs only. `git diff --check` passed.

### Removal confirmation recovery

The previous `straight-bar/PackagePanel.qml` and
`straight-bar/package_installer.py` are saved in
`/var/backups/myarch-polish/removal-confirmation-hq5wf3pg/` with both checksum
manifests. Compare `after.sha256` against the installed files before restoring
the saved paths under `/usr/local/share/myarchlinux/experiments/visual/`.
Restore the Python helper before the QML panel. Verify `before.sha256` and
that Quickshell successfully reloads.

## Previous round — Preserve Codex credentials across account switches

- **Round** `cx-switch-repair`
- **Comparison base** `9a1f567` on `main`.
- **Status** Installed and verified with disposable profiles. Live renewal awaits the owner.
- **Plan** `f77bde2`.
- **Delivery** The commit containing this result.
- **Next action** After closing the current Codex session, run `cx-switch 2`
  to save the newer active credentials. If another profile needs a new login,
  run `cx-add --renew 1` or `cx-add --renew 3` and complete device authorization.

## Owner instruction and authorization

> como podemos arrumar?

This follows the request to diagnose the broken switcher and authorizes a
bounded repair of the existing commands. Device login requires the owner's
browser. Live credentials are outside implementation and deployment checks.

## Plan

Keep `cx-switch N` and the shared Codex home. Identify the outgoing login by
account and workspace, save its newer credentials before switching, and keep
the newer credential when selecting the same account. An active marker can
be stale and must never decide where credentials are written. Add
`cx-add --renew N` to refresh an existing numbered profile through isolated
device login. Check the new login against the saved identity before writing.

Verify the two commands together with synthetic profiles, including a stale
marker, a concurrent switch, failed renewal and old labeled filenames.
Verify the installed command with a disposable Codex home. Publish the
repair and record the owner's remaining sign-in steps.

The active marker disagreed with the identity in the live file during the
read-only inspection. The existing workspace identifier alone was shared
among the profiles. The existing `cx-add` comparison uses both the ChatGPT
subject and the workspace identifier.

## Result and verification

`cx-switch N` preserves the shared Codex home and existing numbered filenames.
It saves newer outgoing credentials to the verified profile and keeps an
already active credential when the saved version is older. It serializes
profile updates and holds a lock for the Codex session it launches. A Codex
process started directly, or by an IDE, must still be closed before switching
accounts. `cx-add --renew N` runs device login in a private staging directory,
checks the identity and updates the existing profile atomically. The active
file is updated when the renewed profile is selected.

The nine tests in `python -m unittest discover -s tests -p test_cx_add.py -v`
passed. They covered the stale marker, distinct subjects sharing a workspace
identifier, an unknown active identity, concurrent switches, incorrect login
identity and successful renewal of a labeled filename. Actual installed
executables selected `2`, `1`, and `2` in a disposable `CODEX_HOME` and each
launched Codex 0.180.0 with `--version`. The first selection retained the
existing active file, and the saved profile persisted the newer credentials
with mode `600`. No device login, network refresh, or switch of a real profile
was performed. `git diff --check` passed.

The deployed scripts match this checkout. The prior executables are in
`~/.local/state/myarchlinux/cx-switch-before-9a1f567/`. If a rollback is needed,
restore both executables from that directory with mode `755`. Use `codex`
directly while resolving profile credentials because the prior selector can
restore stale snapshots. [Account tools guide](arch-reinstall.md#restore-the-codex-account-switcher)

## Previous round — Diagnose the Codex account switcher

- **Round** `cx-switch-diagnosis`
- **Comparison base** `ad99a81` on `main`.
- **Status** Cause verified. Profile recovery requires the owner to sign in.
- **Next action** Use the current login directly. If the owner requests recovery,
  renew the other logins through the official sign-in flow in separate Codex homes.

## Owner instruction and authorization

> verifique por que o cx-switch parou de funcionar

This authorizes diagnosis of the installed switcher. The checks inspected
local metadata and authentication errors without switching live accounts.

## Plan, result and review

Compare the installed switcher with the repository, verify CLI compatibility
in a disposable Codex home, and compare profile expiry with local failure logs.

The installed script matched `tools/cx-switch` at `ad99a81`. The installed Codex
CLI 0.180.0 accepted `--no-daemon`. In a disposable `CODEX_HOME`, all three
profile selections copied their fixture and wrote the correct active marker.
Those runs exercised selection and launch with `--version`.

Read-only checks found all three numbered copies had expired access tokens.
The local Codex log recorded `token_expired` and `refresh_token_reused` on
December 28. The active authentication file had a newer, unexpired access
token. The [switcher](../../tools/cx-switch#L34) restores a numbered copy on
every launch, while Codex refreshes the active file during use. The copies
therefore fall behind the active login. The log establishes a rejected
refresh, and the checks did not test the server-side status of each saved
profile individually. The active login and the saved profiles were preserved.
[Codex authentication guide](https://learn.chatgpt.com/docs/auth#login-caching)

## Previous round — Add package removal to the central menu

- **Round** `package-removal`
- **Comparison base** `58ee913` on `main`.
- **Status** Installed and verified.
- **Plan** `993923a`.
- **Delivery** `61e0290`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> agora vamos adicionar a opção de remover pacotes.
> Pesquise como o omarchy faz e implemente.
> Deve incluir os pacotes do packages e aur. E outra opção para flatpaks.
> Deve ter o mesmo design e lógica do instalador.
> Deixei uma pasta com todos os arquivos de estudos em downloads, veja se algo pode ajudar.

This authorizes Omarchy research, reading the supplied studies, implementing
and deploying the removal feature, and testing against disposable package
stores. The notebook's installed applications are outside the test targets.

## Plan

Open **Remover → Pacotes** and **Remover → Flatpaks** through the existing
installer panel. List installed packages, keep search and multi-selection,
show the exact removal review and use the centered transaction terminal.
Use pacman's installed database for both repository and foreign packages.
Review its recursive removal closure, keep native dependency checks and
preserve package configuration backups. Use the installed Flatpak refs and
native transaction review for user and system installations.

Recheck the reviewed transaction before changes. Preserve Flatpak app data
and use explicit confirmation. Verify cancel, dependency failures, changed
plans, both package sources and Flatpak in private tests. Verify menu
navigation and the installer design in private Wayland before deployment.

## Result and verification

The central menu exposes **Remover → Pacotes (Arch e AUR)** and
**Remover → Flatpaks**. Both reuse the installer layout, search, details,
multi-select, review and centered terminal. The removal review focuses
**Voltar** first. Pacman shows its final confirmation in Foot. Flatpak
validates the exact installed refs and commits before applying the review.
Flatpak selections share one installation per transaction. Arch's recursive
removal retains eligible `.pacsave` backups, and Flatpak leaves app data and
unused runtimes in place. [Package menu and removal guide](../visual/straight-bar/installer-menu/README.md)

The owner's Omarchy 4.6.1 installation and recovery study documented the
package picker, dependency closure and launcher Flatpak path. Omarchy
4.6.3 source at `470ba00c2fc246eaa5903863d9a81c48225687e1` confirmed
the explicitly installed package list and native `pacman -Rns` transaction.
MyArch displays the installed package database and keeps native confirmation.
It distinguishes packages in configured repositories from foreign ones.

- The standalone Qt suite passed 148 cases and the themed surface matrix
  passed 26. The focused Python suite passed 17 tests, including rejecting
  an invalidated review after sudo and retaining the native confirmation.
- A disposable pacman root verified dependency refusal, the resolved
  recursive list, cancellation, successful removal and `.pacsave` retention.
  A real system-scope Flatpak removal in a disposable installation left the
  user copy, runtime and fixture data intact. The Python suite also verified
  user-scope Flatpak removal in a disposable store.
- Private Wayland mapped both removal panels, reviewed repository and
  foreign packages together, and handed off to a fitted floating Foot
  terminal with a simulated mutation. The installed Quickshell process
  opened both live pickers after reload. The installed runtime matched the
  six published files. Notebook checks used read-only queries and no
  installed package or application was removed. `git diff --check` passed.

### Package removal recovery

The previous six runtime files and `before.sha256` and `after.sha256` are
in `/var/backups/myarch-polish/package-removal-vq8_cg61/`. Verify the
installed files against `after.sha256` before restoring the corresponding
paths under `/usr/local/share/myarchlinux/experiments/visual/`. Restore the
helpers and components before `straight-bar/shell.qml`, verify
`before.sha256`, and check that the running Quickshell reloads.

## Previous round — Hide standard window title buttons

- **Round** `window-title-buttons`
- **Comparison base** `decc2ad` on `main`.
- **Status** Applied to the user session and verified.
- **Plan** `5ea4d72`.
- **Delivery** `3915e65`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> agora pesquise como o omarchy faz para remover o botão X. (aqueles botoes de expandir, minizar e fechar).
> Veja tudo certinho e implemente no sistema.

The owner authorizes research and a reversible deployment that hides the
standard close, maximize and minimize buttons on MyArch. Existing
compositor shortcuts continue to operate on focused windows.

## Plan

Review the released Omarchy implementation and identify which code owns
GTK buttons, Chromium frames and compositor titlebars. Verify the system
preference in private Hyprland with GTK applications, Chromium variants,
the installed editor and a file dialog. Use each app's supported native
setting only where the shared mechanism needs help.

Initialize the shared default in the MyArch session. Preserve explicit user
preferences and keep theme changes independent of window controls. Apply
the approved change to the current user with recovery recorded. Verify the
installed configuration, app behavior and existing close shortcut.

## Result and verification

Omarchy v4.6.3 at `470ba00c2fc246eaa5903863d9a81c48225687e1` sets the
GNOME desktop `button-layout` preference to `:`. Its floating titlebar
plugin and Chromium profile initialization are separate. MyArch uses the
desktop setting. The versioned login hook saves the empty layout for an
unconfigured user on the stock default and respects explicit choices.
[Source references and MyArch behavior](hyprland/windows.md#title-bar-buttons)

In private Hyprland 0.57.2, an open Nautilus window lost all three buttons
when the preference changed. Chromium and Helium displayed the three
buttons with an explicit test layout and opened without them after
relaunching under the empty layout, with their default browser framing.
The installed Zed build displayed no title buttons in the tested tiled and
floating states under the empty layout and accepted a compositor close
request. The native GTK Save portal still showed Save and Cancel and
returned the cancellation response. The installed Super+W binding was read
from Hyprland and still dispatches a normal window close.

A private session started the versioned MyArch hook and persisted the
empty layout. The test kept explicit stock and custom choices. Sixteen
Hyprland tests passed. On the notebook, the delivered helper applied the
user's persistent GSettings value, and the live GSettings and desktop
portal both returned `:`. Open Chromium-family windows may read the
setting only after the browser process is reopened. `git diff --check` passed.

### Title button recovery

The earlier effective value was `appmenu:close` with no explicit user value.
A record is saved under
`~/.local/state/myarchlinux/backups/window-buttons-95t7a4uk/`.
Use the [window guide's restore command](hyprland/windows.md#title-bar-buttons)
to set the visible layout explicitly and keep it across later logins. To
restore the unset value, opt out of the initialization at login before
running `gsettings reset org.gnome.desktop.wm.preferences button-layout`.

## Previous round — Give Fastfetch theme-colored sections

- **Round** `fastfetch-section-frames`
- **Comparison base** `c07b6d2` on `main`.
- **Status** Installed and verified.
- **Plan** `1c35dcb`.
- **Delivery** `b1e6073`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> vamos remover as % da ram e ssd.
> Observe nesse exemplo a posição das linhas e cores, vamos tentar fazer algo parecido, mas com a nossa cara.

The owner supplied a terminal screenshot with titled boxes and colored groups.
The request authorizes a MyArch layout inspired by the borders and colors,
and removal of the visible percentages for RAM and the root disk.
Standing authorization covers private tests and reversible deployment.

## Plan

Use titled frames around the label groups with a common divider and room
for readings to extend. Use the terminal palette for the borders and a
distinct color for each group's title and labels. Keep the Arch graphic
and tune its vertical placement to the new section height. Retain
Fastfetch's usage colors on the used sizes while suppressing the RAM and
root disk percentages.

Verify the group alignment, usage colors, unstyled output, and the usual
Fastfetch options. Render a light and dark palette with varying widths and
usage states. Compare installed files with the reviewed baseline, back them
up, deploy and check the ordinary `fastfetch` command.

## Result and verification

The Sistema, Sessão and Hardware frames share a vertical divider. The
right edge stays open so readings can use the available width. Each
section's title, icons and labels share a terminal palette color. Neutral
rules surround the labels and extend above and below the readings. The
Arch image sits lower alongside the taller sections, and its medium size
reserves 14 columns. [Fastfetch layout guide](terminal.md#fastfetch)

RAM and the root disk show used and total sizes. Native usage thresholds
still color the used size. Battery shows its charge percentage. With
process-local fixtures at 0%, 70%, 71%, 90%, 91% and 100%, Fastfetch 2.73.1
applied the expected green, amber and red to each used amount. No RAM or
disk percentage appeared in styled or plain output.

Eleven Fastfetch tests and sixteen theme tests passed. Private Foot showed
the layout in Veredas Light at 100 columns, Oráculo Dark at 65 columns and
Lula Dark at 48 columns. Those previews used simulated usage readings.
The installed command was checked with real readings at the same widths,
through redirection and with native JSON output. `git diff --check` passed.

### Fastfetch section frame recovery

The installed configuration and launcher matched `c07b6d2` before deployment.
The previous files and their checksum manifest are saved at
`~/.local/state/myarchlinux/backups/fastfetch-frames-mw3h21yp/`.
Compare the installed files with `b1e6073` for later personal edits before
restoring `config.jsonc` to `~/.config/fastfetch/config.jsonc` and `fastfetch`
to `~/.local/bin/fastfetch` with their saved permissions. The next invocation
uses the restored files.

## Previous round — Align Fastfetch dividers and usage readings

- **Round** `fastfetch-usage-readings`
- **Comparison base** `042261d` on `main`.
- **Status** Installed and verified.
- **Plan** `94eda1a`.
- **Delivery** `2db4879`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> creio que dá pra melhorar.
>
> Vamos melhorar as linhas, além disso o número da ram e ssd pode ter diferentes cores para diferentes estados. (e depois colocar a % em um lugar melhor).

The screenshot shows the installed layout on the notebook. The owner
authorizes improving its dividers and the RAM and root disk readings.
Standing authorization covers reversible deployment of the reviewed user
configuration.

## Plan

Align the start and end of the horizontal section rules and use column
spacing for labels and values. Put the RAM and root disk percentages in a
shared column before the used and total sizes. Use the same terminal palette
color for the percentage and the used amount, with green, amber and red
states. Keep Fastfetch's native readings and check the resource states without
allocating memory or filling the disk.

Verify styled and plain output, percentage alignment, threshold boundaries,
and the layout in private Foot with light and dark palettes. Check the installed
baseline, save the prior configuration and verify the ordinary `fastfetch` command.

## Result and verification

The three horizontal rules now share a start and length. A fixed gutter
separates the labels and readings. RAM, root disk and battery percentages
share a column. The RAM and disk used sizes repeat the percentage color
through Fastfetch's Lua formatter. Fastfetch provides both measurements and
selects green through 70%, amber above 70% through 90%, and red above 90%.
The total size uses the normal foreground. The terminal guide records the
column and color conventions. [Fastfetch layout guide](terminal.md#fastfetch)

Eleven Fastfetch tests and sixteen theme tests passed. Process-local
fixtures gave native Fastfetch 2.73.1 readings of 0%, 70%, 71%, 90%, 91%
and 100% for both resources. Each percentage and used size shared the
expected color, and redirected output contained no escape codes. The
checked usage colors had at least 4.61:1 contrast against the declared
Foot background in all six bundled palettes.

Private Foot showed the new layout in Veredas Light at 100 columns,
Oráculo Dark at 68 columns and Lula Dark at 48 columns, using simulated
usage to inspect green, amber and red. The installed `fastfetch` command
was checked at the same widths with actual readings and with redirected
output. `git diff --check` passed.

### Fastfetch usage layout recovery

The installed configuration matched `042261d` before deployment. Restore
`config.jsonc` from `~/.local/state/myarchlinux/backups/fastfetch-usage-s0q5mccv/`
to `~/.config/fastfetch/config.jsonc` with its saved mode after checking for
personal edits against `2db4879`. The directory includes a checksum manifest.
The next invocation reads the restored configuration.

## Previous round — Refine the themed Fastfetch layout

- **Round** `fastfetch-visual-hierarchy`
- **Comparison base** `8ae3f0d` on `main`.
- **Status** Installed and verified.
- **Plan** `f6e688a`.
- **Delivery** `95febe2`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> Como podemos melhorar o fastfetch?
> Pensei em colocar umas cores nos textos, linhas bonitinhas para melhor separação etc.
>
> O que você faria? Trabalhe nisso agora.

The owner supplied a terminal capture and requested an implemented visual
refinement. Standing authorization covers private rendering and reversible
installation of the reviewed user configuration.

## Plan

Build a compact visual hierarchy with labeled section rules, aligned keys and
selective color for the readings that benefit from it. Keep the active MyArch
palette and transparent Arch image from the installed workflow.

Use native Fastfetch output and width-aware image placement. Check light
and dark themes, wide and narrow terminals, plain output and caller options.
Compare the installed files with the reviewed baseline, save a recovery
copy, deploy and verify the normal `fastfetch` command.

## Result and verification

The [Fastfetch configuration](../../config/fastfetch/config.jsonc) adds
Sistema, Sessão and Hardware headings with rules, aligned readings and
color for processor topology and usage percentages. Section and detail
colors come from the terminal palette. The host name, labels and Arch
image retain the current MyArch accent. The automatic image reserves
24 columns in wide terminals, 16 in medium terminals and drops out below
65 columns. The [terminal guide](terminal.md#fastfetch) records the conventions
for adding readings.

Native Fastfetch 2.73.1 accepted the configuration. Ten focused tests
checked plain and colored output, image transparency and caching, the six
theme accents and caller options. Private Foot on Wayland showed Veredas
Light at 100 columns, Oráculo Dark at 68 columns and Lula Dark at 48 columns.
The columns aligned, the logo fit at both tested image sizes and the
48-column layout fit without the image on the test hardware. The active
palette was also confirmed using the installed command in pseudo-terminals
at the same three widths. Redirected output contained no escape codes.
Across the six declared Foot palettes, the checked ANSI colors and accent
had at least 4.59:1 contrast against the declared frame color.
The Python suite covered all 216 discovered cases across two runs. It passed
213 and skipped three optional reference-source checks. `git diff --check` passed.

### Fastfetch layout recovery

Before deployment, both user files matched `8ae3f0d`. The previous launcher,
configuration and a checksum manifest are saved at
`~/.local/state/myarchlinux/backups/fastfetch-layout-kazynag5/`.
Compare the installed files with `95febe2` for later edits before restoring
`fastfetch` to `~/.local/bin/fastfetch` and `config.jsonc` to
`~/.config/fastfetch/config.jsonc` with their saved permissions. The next
invocation reads the restored files.

## Previous round — Fit system windows to their output

- **Round** `responsive-system-windows`
- **Comparison base** `352db7d` on `main`.
- **Status** Installed and verified.
- **Plan** `4383a1e`.
- **Delivery** `9c7f5cd`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> perfeito, aplique a mesma lógica a outras janelas do sistema. Revise tudo e depois arrume.

The preceding request established sizing a window when it opens from its
output's logical dimensions, scale, rotation and available area. The owner
authorized a review and application of that behavior to the MyArch session.
Standing authorization covers private tests and reversible deployment.

## Plan

Audit the MyArch panels, launcher, transient notices, native file picker,
btop, viewer and pinned-window shortcut. Check that the full-screen
surfaces and normal application entry points use the compositor or toolkit
layout policy appropriate to them.

Fit project windows inside their output's usable logical area. Keep useful
limits for each type of content and preserve the alignment of menus
attached to the bar. Allow a larger content panel to scroll on compact
outputs. Clamp pinned windows on entry and when moved to a smaller output.

Measure wide, short and rotated outputs at integer and fractional scale.
Exercise real windows and shell panels, including keyboard focus, panel
handoff and changes to reserved edges. Record measured results and deploy
the verified changes with recovery instructions.

## Result and verification

The bar's panels, launcher, tooltips, level display, notification banners
and recording notices share the output's usable logical rectangle.
Large centered panels adapt to a smaller work area and compact overview
content in the resource monitor scrolls with Page Up and Page Down.
Panels anchored to the bar keep their alignment while they fit. The
wallpaper, lock and login surfaces were reviewed as full-output surfaces.
Regular tiled application windows follow Hyprland's workspace layout.
[Shell geometry guide](../design/shell.md)

Btop, the GTK file chooser, Omaview and hyprland-run fit the work area
on opening. The package terminal shares the output calculation with
Super+O. A tagged floating window fits the destination when it changes
outputs. Existing smaller sizes are retained. The GTK dialog uses a
scrollable body and a compact filename field because its native header
could negotiate a width larger than the available area.
[Window rules](hyprland/windows.md) · [Open and Save dialogs](hyprland/file-chooser.md)

- On a private 640 × 360 logical output at 200% with asymmetric reservations,
  the package panel changed from 624 × 344 to 363 × 174. The Super+O window
  changed from 1300 × 900 outside the display to 363 × 139 inside it.
- On a rotated 540 × 960 logical output at 200% with a reserved work area
  measuring 458 × 849, twenty panel layers fitted within all four edges.
  A pinned window moved from 1216 × 720 on a wide output to 458 × 720 in
  the portrait work area. Btop fitted at 458 × 500.
- A private baseline-to-final Quickshell hot reload succeeded. An open
  menu reacted to a third-party layer adding and removing 36 logical px.
  The release geometry probe covered 18 panels and the launcher at 100%,
  125%, 150% and 200%, tested keyboard focus and dismissal, and checked
  a live top and side reservation, output removal, notifications and lock.
- Two calls to the real GTK portal backend through isolated D-Bus
  opened the updated Open and Save dialogs at 458 × 560 and returned
  cancellation normally. The Save dialog's former header minimum of
  726 logical px was reproduced on the same output before the fix.
  The GTK module was compiled with warnings treated as errors.
- The installed files matched the reviewed release. The notebook's
  running Quickshell reloaded, Hyprland reported no configuration errors,
  and the reloaded GTK portal mapped the new module. A disposable window
  confirmed the notebook's btop rule at 880 × 500 at 125%. The desktop
  and MIME settings matched their previous checksums.
- The offscreen Qt preview passed 147 cases, including keyboard scrolling
  in the short resource overview. The 26-case surface matrix, the private
  Hyprland configuration probe, shell and Lua syntax checks, targeted Ruff
  and `git diff --check` passed. The full
  `python -m unittest discover -s tests -v` run passed 212 of 215 cases
  with the three optional Minflair cases skipped.

## Recovery

The previous runtime and both checksum manifests are in
`/var/backups/myarch-polish/output-work-area-meemcapv/`. Verify
`after.sha256` before restoring the saved relative paths under
`/usr/local/share/myarchlinux/experiments/visual/`. Restore
`straight-bar/shell.qml` after its QML components and remove the added
`straight-bar/output_geometry.py` once its callers have been restored.
Verify `before.sha256`. Reload Hyprland, check Quickshell's reload, and
restart only `xdg-desktop-portal-gtk.service` with file dialogs closed.

## Previous round — Streamline curated app installation

- **Round** `curated-install-terminal`
- **Comparison base** `5b800a5` on `main`.
- **Status** Installed and verified.
- **Plan** `09b6f52`.
- **Delivery** `d7e9497`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> agora vamos rever algumas coisas no menu de instalação especificos.
>
> 1- Ao selecinar um aplcativo para baixar (browser, editores de texto etc), não precisa abrir a janela de instalação(quickshell), e sim a janela de senha do terminal (instalação).
> 2- Instalei o chromium pelo menu e ele já foi definido como navegador padrão, isso não deve acontecer com os softwares, o usuário que deve escolher.
> 3- Vamos dimiuuir o tamanho da janela de instalação (terminal) para ficar mais coeso com o tamanho da tela do usuário. Para isso o sistema precisa saber a tela e definir o tamanho da janela

The owner authorized changes to curated installation, default handling
and terminal sizing. Standing authorization covers isolated tests and
reversible deployment.

## Plan

Route an exact curated selection straight into the existing installation
terminal. Show the package there and keep resolution, conflict checks and
authentication in that terminal. Preserve GUI review for package searches
and provide feedback for already installed packages and launch failures.

Check how package registration affects inferred defaults. Keep the
effective browser and other MyArch role handlers that existed before the
transaction when desktop registration would displace them. Preserve
concurrent explicit choices and leave the existing desktop associations
available for the owner to choose from.

Size the centered terminal from the target output's logical dimensions
and reserved area. Verify the curated Arch and AUR entry points, the
generic package review, installed packages, default preservation and
geometry at multiple scales and rotations in isolation. Deploy the
verified runtime and record recovery.

## Result and verification

Curated browser and editor shortcuts dismiss the menu and open Foot directly
with the exact selected package. The terminal checks existing versions,
validates the source and conflicts, and uses the usual sudo flow when a new
installation is ready. Package searches still use their package details
and transaction review. The terminal fits its output using Hyprland's
physical mode, scale, rotation and reserved edges.
[Installer guide](../visual/straight-bar/installer-menu/README.md)

The installed Arch desktop-cache hook updates the available MIME
associations. Inspection found the Chromium installation and cache update
in the pacman log. Current user configuration explicitly selects Helium
for HTTP, HTTPS and HTML. No historical copy of the preference file was
available to establish the mechanism of the reported switch on the notebook.
The private XDG fixture reproduced the fallback displacement and verified
preservation. After an install, MyArch restores previously effective
handlers displaced by fallback for link, HTML, plain text, directory and
MP3 associations. Current explicit choices and associations with no previous
handler are left to the desktop. The terminal selection has its own XDG
configuration.
[Default application specification](https://specifications.freedesktop.org/mime-apps/latest/default.html)

- Private nested Hyprland hot-reloaded the implementation over the baseline
  in the running Quickshell process. Chromium already installed showed
  its status without authentication. Firefox and VSCodium went directly
  to the Foot pseudo-terminal, with native and AUR resolution exercised
  against local test data. A simulated authorization prompt received
  keyboard input and was cancelled. The generic official route opened its
  existing GUI. No host package transactions were performed during testing.
- The measured terminal was 806 × 428 logical px at 125% on a 1920 × 1200
  test output and 520 × 428 logical px at 200% on a rotated 1920 × 1080
  test output. The live installed Chromium route mapped a centered
  806 × 428 terminal at 125%. Quickshell logged a successful reload in
  the existing process.
- The private XDG check reproduced a newly registered browser taking over
  implicit HTTP and HTTPS defaults. The guard restored the previous
  browser and honored a previously saved HTML choice once its app became
  available. A later explicit browser choice remained effective.
  The notebook's MIME and desktop preference files matched their original
  checksums after deployment and the live check.
- The full `python -m unittest discover -s tests -v` run passed 211 of
  214 cases with three optional Minflair cases skipped. The 146-case Qt
  preview and 26-case surface matrix passed. All 11 default application
  tests also passed with the final isolated XDG configuration. The diff
  passed `git diff --check`.

## Recovery

The five installed files matched `d7e9497` under
`/usr/local/share/myarchlinux/experiments/visual/`. The previous
`hyprland/default_apps.py` and four `straight-bar` files are in
`/var/backups/myarch-polish/curated-installer-7cxbasq6/`. Verify
`after.sha256`, restore the original files using their relative paths
with `straight-bar/shell.qml` last, then verify `before.sha256` and
Quickshell's successful reload. Keep the user's current application choices.

## Previous round — Refine the straight bar frame and workspace updates

- **Round** `straight-bar-frame-and-workspaces`
- **Comparison base** `034aa95` on `main`.
- **Status** Installed and verified.
- **Plan** `73f24c3`.
- **Delivery** `9785f58`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> faça o mesmo com a bar agora.
> Antes de tudo gostaria de apontar duas melhorias já de cara:
> 1- a linha de baixo parece mais fina e as vezes pisca por algum motivo
> 2- ao passar de uma workspace para outra tem um atualização geral bem sútil que mostra a workspace 1 piscando, bem rápido.

The owner requested a review of the bar, starting with the uneven lower
edge and the workspace 1 flash. Standing authorization covers isolated
tests and reversible deployment.

## Plan

Trace the bar frame, output geometry, workspace state, clock and status
layout, input and tooltip paths. Prioritize confirmed frame and workspace
defects. Measure the outline on the fractional-scale output and capture
the intermediate workspace highlight during live compositor events. Keep
the existing visual design and interaction paths while improving the
updates, and address other bounded findings from the review.

Validate rendered edges in Sharp and Rounded modes, integer and fractional
scales, workspace navigation and rapid switches, plus compact layout and
panel handoff. Deploy only the verified bar changes and record checks and
recovery instructions.

## Result and verification

The bar frame uses an inset fill with the theme's configured stroke width
aligned to the output pixel scale. It compensates for the trailing edge
clipping at fractional sizes. The live layout is still 34 logical px high
with 10 px margins and a 44 px reserved top area. The outline continues to
follow the palette and the selected corner style.
[Frame and workspace implementation](../../experiments/visual/straight-bar/TopBar.qml)

The workspace strip follows the monitor hosting the bar. It keeps the
last valid selection through missing workspace events and updates the
workspace list by ID. The selection marker stays in the view while rows
are added or removed. It still slides for 180 ms when animations are enabled.
[Output binding](../../experiments/visual/straight-bar/shell.qml)

- Native `grim` captures on the notebook's eDP-1 at 125% measured solid RGB
  pixels in the theme accent across straight segments of each edge.
  The top, bottom, left and right counts went from 3/2/3/3 to 3/3/3/3.
- Private Hyprland captured the same four edges in Sharp and Rounded. At
  100%, 125%, 150%, 175% and 200% the counts on each side were 2, 3, 3, 4
  and 4 respectively, with the same two-logical-pixel theme border.
  Fourteen captures during rapid workspace switching at 125% measured
  three solid pixels at both horizontal edges in every sample.
- In the private two-output test, the original bar highlighted workspace 1
  when it was active on the other monitor. The updated bar kept its own
  workspace 2 selected and still highlighted 1 when selected on its output.
  The baseline replaced the workspace model six times in 81 sampled frames.
  The delivered model, the workspace 2 delegate and the marker stayed
  stable in all 82 sampled frames of the same sequence.
- The private geometry probe exercised compact and wide layouts, all 18
  panels, keyboard launcher activation, panel handoff, output removal
  and rotation. The private configuration probe checked workspace
  underlines with real windows, theme colors, and configuration reload.
  The offscreen preview passed 146 cases, including keyboard and wheel
  input, compact reflow, theme colors and marker identity.
- The full `python -m unittest discover -s tests -v` run passed 208 of
  211 cases, with the three optional Minflair cases skipped. The 26-case
  surface matrix passed. `git diff --check` passed. Ruff reported the
  same existing diagnostics in the configuration probe as the baseline.
- A private baseline-to-final hot reload succeeded in the original
  Quickshell process. The notebook then logged a successful reload in
  its running process and its saved desktop settings matched the previous
  bytes. The owner can review the intermittent visual report in daily use.

## Recovery

The installed runtime matched the two files from `9785f58`. Their previous
versions and checksum manifests are in
`/var/backups/myarch-polish/straight-bar-frame-suutl3hb/`. Check
`after.sha256` there before restoring `TopBar.qml` and `shell.qml` from
the `straight-bar` snapshot into
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`. Restore
`shell.qml` last, check `before.sha256`, and verify that Quickshell logs
`Configuration Loaded`.

## Previous round — Refine wallpaper browsing and playback

- **Round** `wallpaper-reliability-and-gallery`
- **Comparison base** `22b2d3f` on `main`.
- **Status** Installed and verified.
- **Plan** `504a3c7`.
- **Delivery** `3a07d0a`.
- **Reload compatibility fix** `c19960e`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> sinto que precisamos polir mais o sistema de wallpapers.
> Reveja o código por completo e implemente melhorias, leve o tempo que for.

The owner requested a complete review and refinements to the MyArch wallpaper
system. Standing authorization covers local tests and reversible deployment.

## Plan

Review the active theme collections, gallery, thumbnail producer, validation,
desktop layers, companions, fullscreen suspension and per-theme preferences.
Keep the minimal artwork gallery and original media. Improve navigation and
video previews. Wait for a successfully presented wallpaper before storing a
new choice. Preserve the previous image or video if a candidate fails and
keep stale responses from changing newer choices.

Use real video frames to gate transitions and companion visibility. Verify
failed and stalled media, rapid requests, suspended playback and independent
outputs. Exercise keyboard and pointer selection, cache invalidation, restart
and saved choices in isolated tests. Deploy the reviewed runtime and document
recovery and the measured scope of the changes.

## Result and verification

The gallery keeps its artwork layout, reveals the applied tile on open
and supports Home and End. It caches a still preview for each supported
video and gives visible results priority. When the user selects a tile,
the desktop stages the original and confirms presentation on the primary
output before saving it. A failed or cancelled choice keeps the previous
wallpaper. The per-theme settings and original assets are retained.
[Wallpaper integration](../visual/straight-bar/themes/theme-system.md#per-theme-wallpaper-collections)

Direct videos use the first decoded frame to begin the transition. Covered
outputs can prepare a frame and pause independently. A still's intro plays
once on each output, then gives way to its loop or static image. On battery
the still stays visible and the companion loop stops. The visibility check preserves the
last observed fullscreen state if querying Hyprland fails.

- Private nested Hyprland exercised an 11-item gallery with a cached video
  poster, corrupt original, cancelled choice and superseding requests. A
  rejected image kept both the previous wallpaper and its saved setting.
  The valid choice was saved when it appeared and the picker closed.
- With two outputs, the same video could be selected while one output was
  covered. The covered output prepared a frame and paused. The other output
  played independently. An intro could finish on the visible output before
  the previously covered output resumed and completed its own intro. Switching
  between AC and battery stopped and resumed the companion loops.
- A fresh Quickshell process and theme switching each restored the selected
  video. The poster test checked a bounded 480 × 270 image and reuse of the
  cached file. The Qt Multimedia fixture covered silent audio-only input,
  first-frame loading, suspension and a one-shot clip.
- The initial live reload rejected the new inline gallery collection type.
  The standalone collection component and shared media predicate passed
  a private baseline-to-final hot reload and the same two-output probe.
  The live Quickshell logged a successful reload afterward. The wallpaper
  gallery opened, and `desktop.ini` matched its pre-deployment bytes.
- The full suite ran 211 cases before the reload fix, with no failures and
  three optional Minflair skips. The final focused reruns passed all six
  wallpaper cases, the 146-case straight-bar preview and the 26-case surface
  matrix. Targeted Ruff and `git diff --check` passed.

## Recovery

The original runtime is in `/var/backups/myarch-polish/wallpaper-gallery-5qxqd63h/`.
The final eleven-file checksum manifest is `after.sha256` in
`/var/backups/myarch-polish/wallpaper-reload-002c3wgy/`. Verify it before
restoring the nine `straight-bar` files from the original snapshot under
`/usr/local/share/myarchlinux/experiments/visual/`. Check `before.sha256`
from the original snapshot, then remove the added `WallpaperCollection.qml`
and `WallpaperMedia.js` if their final checksums still match. Verify that
Quickshell reloads and the wallpaper picker opens. Keep the original media
and user wallpaper choices. Generated previews can be regenerated from
the originals.

## Previous round — Restore desktop choices at startup

- **Round** `desktop-session-memory`
- **Comparison base** `f3c556d` on `main`.
- **Status** Installed and verified.
- **Plan** `e53ed2f`.
- **Delivery** `853b812`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> vamos trabalhar na memória do "sistema" agora.
>
> Ao iniciar o sistema a escala sempre volta para 150%, o sistema deve lembrar configurações do sistema como temas, situação do blueooth e wifi.

The owner requested recovery of display scale, theme, Wi-Fi state and
Bluetooth state at startup. Standing authorization covers isolated tests
and reversible deployment. Retain the observed notebook scale and radio
choices when initializing the new preferences.

## Plan

Persist confirmed monitor scales per connector and load them in Hyprland
at startup and reload, before personal overrides. Keep the confirmed live
scale workflow and report a persistence error in the monitor panel.
Save Bluetooth power choices made through MyArch for the corresponding
adapter and restore them when that adapter becomes available at login.
Use the saved Appearance theme and NetworkManager's native Wi-Fi state.

Verify monitor apply, restart, reload and independent outputs with private
Wayland. Verify Bluetooth off and on, unavailable adapters, rejected power
requests and Wi-Fi state in an isolated service environment. Confirm the
theme after a new shell process. Deploy with a rollback snapshot and verify
the live configuration without a forced reboot or network disconnect.

## Result and verification

The monitor panel saves each confirmed scale per connector. Hyprland
reads the saved data at startup and reload, and personal rules keep their
existing precedence. The Bluetooth panel remembers confirmed power
selections by adapter and restores them when the adapter is ready. The
theme stays in `desktop.ini` and NetworkManager owns its Wi-Fi radio state.
[Monitor configuration](hyprland/monitors.md) ·
[Wireless preferences](../visual/straight-bar/wireless/README.md#radio-preferences-at-startup)

- Private Labwc and Hyprland used two virtual outputs and the real Monitor
  panel apply path. The outputs kept 125% and 150% independently, including
  a rotated output, after reload and a fresh Hyprland process. The personal
  override kept priority and the saved scale stayed available.
- A fresh Quickshell process restored Veredas Light. Its Bluetooth backend
  used a private BlueZ D-Bus fixture to restore off after startup and on
  after an adapter with the same address reappeared. The installed runtime
  also restored the saved choice when the blocked adapter was unblocked.
- NetworkManager 1.58.1 used a disposable state directory, private bus and
  isolated network namespace. The existing Wi-Fi adapter wrote both radio
  choices. Fresh NetworkManager processes read and reported each choice.
- The live notebook preferences were seeded from the observed 125% scale
  and Bluetooth off. Quickshell reloaded and a Hyprland reload reported
  125% on `eDP-1` with no configuration errors. Oráculo Dark and Wi-Fi on
  remained active, and the NetworkManager state file recorded Wi-Fi on.
  The live checks exercised a reload. Cold startup was exercised in isolation.
- `python -m unittest discover -s tests -v` ran 210 cases without failures
  and skipped three optional Minflair checks. Both targeted preference cases
  passed after the final parser update.

## Recovery

The original runtime files and checksum manifests are in
`/var/backups/myarch-polish/session-memory-e8x081g0/`. Verify installed
paths with `after.sha256` and restore the saved `hyprland/defaults/monitors.lua`,
`straight-bar/shell.qml`, `straight-bar/BluezBluetooth.qml` and
`straight-bar/wireless_request.py` under `/usr/local/share/myarchlinux/experiments/visual/`.
After `before.sha256` matches, remove `straight-bar/desktop_preferences.py`
if it still matches the deployed checksum. Verify Quickshell reload and
run `hyprctl reload`. The user can edit the applicable saved monitor row or
remove the Bluetooth preference file to return to the backend defaults.

## Previous round — Apply the MyArch palette to more editors

- **Round** `editor-palette-adapters`
- **Comparison base** `94854f5` on `main`.
- **Status** Installed and verified.
- **Plan** `e1b43cc`.
- **Delivery** `b2a6878`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> podemos colocar para o vscode,vscodium,oss,zed etc seguirem os temas? Se sim, implemente.

The owner requested palette integration for VS Code, VSCodium, Code - OSS,
Zed and the remaining unsupported editor in the installation menu, Helix.
Standing authorization covers reversible delivery and isolated validation.

## Plan

Adapt the selected Appearance palette to native themes for the three VS Code
builds, Zed and Helix. Reuse the existing theme publisher and its portable
paths. Make the generated themes selectable without altering existing editor
preferences. Verify which applications refresh an open window and document
the supported reload path for any that require one.

Test light and dark modes, syntax and selection colors, repeated writes,
failed theme changes and personal configuration preservation. Validate with
actual editor loaders in disposable profiles where available. Publish and
deploy the runtime with a recovery snapshot, then verify the active palette.

## Result and verification

Appearance publishes a local theme extension for VS Code, Code - OSS and
VSCodium, a Zed JSON theme and a Helix TOML theme using the active palette.
The generated extension supplies a default theme and registers through the
editor's CLI if its default profile has already created an extension registry.
Each editor can keep a different theme selection. The publisher initializes
Zed and Helix settings only when the settings file is absent. Individual
editor write failures leave the desktop theme usable. [Editor palette guide](../visual/straight-bar/themes/editor-integration.md)

- Private Labwc and Hyprland used disposable homes and a network namespace.
  VS Code 1.151.1, Code - OSS 1.138.0, VSCodium 1.143.17232 and Zed 1.34.0
  rendered Veredas Dark, Oráculo Light and Lula Dark in the same window.
  The three Code builds accepted the generated offline VSIX when their
  profile registry already existed. The probes ran extracted packages and
  portable builds.
- Helix 25.07.1 loaded its generated config and Veredas Dark at startup in
  an isolated true-color terminal. The same process rendered Oráculo Light
  after `:config-reload` and Lula Dark after `:theme myarch`.
- The notebook retained Oráculo Dark when Appearance reapplied the theme.
  The installed runtime published its editor background to both extension
  directories and the Zed and Helix themes. The absent Zed and Helix settings
  files were initialized with the MyArch choice.
- The six bundled palettes produced at least 4.5:1 for the sampled syntax
  and diagnostic inks on the normal, tile and selected backgrounds.
- `python -m unittest discover -s tests -v` ran 208 cases, with three
  optional Minflair skips and one Qt preview timeout at 55 seconds.
  The isolated retry passed all 146 Qt cases in 54.6 seconds. The three
  targeted editor cases passed, covering all six palettes, settings
  preservation, conflicts, failed theme changes and opt-out.

## Recovery

The original publisher and checksum manifests are under
`/var/backups/myarch-polish/editor-palette-jz71ytte/`. Verify installed files
with `after.sha256`. Restore the saved `straight-bar/apply_theme.py` under
`/usr/local/share/myarchlinux/experiments/visual/`, keeping its original mode.
When it matches `before.sha256`, remove `straight-bar/editor_theme.py` if it
still matches its deployed checksum. To stop publication without a runtime
rollback, use the `editors` opt-out in the editor guide. Before removing
generated editor themes, select another theme and uninstall the Code extension
through the editor. Clear the initialized Zed or Helix choice only if the
user wants it removed, preserving later settings edits.

## Previous round — Improve file chooser contrast

- **Round** `portal-file-chooser-contrast`
- **Comparison base** `ea7f84c` on `main`.
- **Status** Installed and verified.
- **Plan** `23b4025`.
- **Delivery** `d02a22a`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> reiniciei o SO e assim ficou[Image #1], como podemos melhorar?

The owner showed the deployed GTK Save dialog after reboot. Its palette
and geometry survived, while several folder icons were hard to read.
Refine the chooser in place. Standing authorization covers reversible
deployment and verification.

## Plan

Reproduce the list with the installed Colloid theme. Give the chooser's
small regular folder icons the palette's readable foreground using the
existing local icon overlay workflow. Distinguish the current breadcrumb,
selected sidebar row and column headers using shared colors. Keep the
native chooser and its existing opening size.

Check before and after pixels on the GTK portal with local Colloid in
private Wayland. Verify light and dark themes, live refresh, and a fresh
portal process with the previously published theme. Check the existing
folder palette and icon fallback. Publish the verified runtime and profile
the change with a rollback snapshot and a short guide update.

## Result and verification

The regular small Colloid folders use a fixed dark outline. The existing
folder generator now publishes a chooser-only overlay using the palette
foreground for that outline. The GTK style uses an accent underline on
the current breadcrumb, an accent mark on the selected sidebar row and
the sidebar surface color on column headers. The overlay inherits the
active folder theme and falls back to the GTK default if compatible
Colloid artwork is unavailable. [Open and save dialogs](hyprland/file-chooser.md)

- Private Labwc and Hyprland at 125% reproduced the dark folder outlines
  with the installed Colloid source. Pixel sampling of the regular folder
  outlines and file list background measured 1.43:1 before the change,
  13.45:1 in Veredas Dark and 13.39:1 in Oráculo Light. The same open
  Save dialog followed both palettes, and a fresh portal process read the
  published CSS. The installed files passed the same probe.
- Reapplying Veredas Dark in the live session published a chooser overlay
  with 379 small icon entries. The GTK portal stayed active in the same
  process, and the desktop icon theme retained its existing folder overlay.
- `python -m unittest discover -s tests -v` ran 205 cases with no failures
  and three optional Minflair skips. The seven focused folder icon checks
  and 16 theme checks passed, including inherited artwork, atomic publication
  and rollback of the chooser CSS after a failed theme application.

## Recovery

The original files and both checksum manifests are in
`/var/backups/myarch-polish/chooser-contrast-vtk9hlw7/`. Verify the installed
paths with `after.sha256`, then restore `straight-bar/apply_theme.py`
followed by `straight-bar/folder_icons.py` under
`/usr/local/share/myarchlinux/experiments/visual/`. Preserve the saved modes
and verify `before.sha256`. Reapply the selected theme through the Appearance
menu to republish its chooser CSS. The running GTK portal picks up the
restored stylesheet.

## Previous round — Center and theme the GTK file chooser

- **Round** `portal-file-chooser-appearance`
- **Comparison base** `a9def63` on `main`.
- **Status** Installed and verified.
- **Plan** `229fa65`.
- **Delivery** `3faecdf`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> Ao tentar salvar no navegador ou em outro software essa janela do FileManager aparece, como podemos melhorar ela? Pensei em centralizar o tamanho na tela, seguir temas (cores e claro e escuro)

The owner requested a centered, smaller file dialog with MyArch colors
and light and dark modes. Standing authorization covers reversible
deployment and verification of the GTK file chooser used by the session.

## Plan

Use the existing GTK portal and native file chooser. Identify its open and
save dialogs with a dedicated Wayland application ID so Hyprland can float,
size and center them on the opening output. Use a GTK module scoped to the
portal and publish the chooser CSS with the existing theme transaction.
Support live light and dark colors while preserving normal file operations
and user GTK CSS priority.

Compare real portal dialogs in private Wayland, including open, save,
cancellation, theme changes and opening size. Keep the portal routing intact,
verify the installed baseline and avoid interrupting an active chooser.
Deploy with rollback data, verify service and compositor recovery, and
document the scope and controls.

## Result and verification

The GTK FileChooser portal retains its native Open and Save dialogs.
A portal-scoped GTK module identifies them for Hyprland and uses the active
MyArch palette for the file list, sidebar, inputs, selections and primary
button. The native light or dark variant covers the other controls. The
dialog opens centered and floating with an 800 × 560 logical px cap.
[Open and save dialogs](hyprland/file-chooser.md)

- In private Labwc and Hyprland at 125%, a direct portal Save dialog changed
  from 982 × 534 to 800 × 472 logical px. The updated window centered exactly.
  Pixel checks confirmed Veredas Dark and Oráculo Light in the same
  window. A new Open dialog also matched the light palette.
- Private Helium used the public FileChooser portal with the installed
  module. The same Save window repainted across all six theme variants.
  The Save button and Enter wrote a disposable local HTML file in separate
  probes. Cancel and Escape closed the Open dialog. The original file was
  kept.
- `python -m unittest discover -s tests -v` ran 204 cases with no failures
  and three optional Minflair skips. The 16 focused theme cases passed,
  including generated chooser CSS and rollback after a write failure.
- The initial deployment inherited restrictive permissions on the two
  added directories. After correcting them to 0755, the user manager
  loaded the drop-in. The GTK, Hyprland and frontend portals were active.
  A live Save probe rendered Veredas Dark at 800 × 560 logical px, floating
  at the monitor center. Its test window was closed without saving.

## Recovery

The previous theme publisher and window module and both checksum manifests
are under `/var/backups/myarch-polish/file-chooser-q59oustx/`.
Verify the absolute installed paths in `after.sha256`. Close any open file
dialogs, remove the checksum-matching
`/etc/systemd/user/xdg-desktop-portal-gtk.service.d/60-myarch-file-chooser.conf`,
reload the user units and restart `xdg-desktop-portal-gtk.service`. Restore
the saved `straight-bar/apply_theme.py` and `hyprland/defaults/windows.lua`
under `/usr/local/share/myarchlinux/experiments/visual/`. The added
`straight-bar/file-chooser/libmyarch-file-chooser.so` may then be removed
if it matches the deployed checksum. Run `hyprctl reload` and verify the
portal and an Open or Save dialog. Keep personal GTK and file chooser data.

## Previous round — Do Not Disturb activity indicator

- **Round** `notification-quiet-indicator`
- **Comparison base** `c68b665` on `main`.
- **Status** Installed and verified.
- **Plan** `bf65ea8`.
- **Delivery** `1691cce`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> adicione um contexto visual para as notificações silenciadas assim como o manter acordado.
> A bind para ativar é super super ctrl alt virgula.

The owner authorized a visual state like the stay-awake cup. The installed
binding already toggles Do Not Disturb with **Super+Ctrl+Alt+Comma**. Reuse it
and the notification service's quiet state. Standing authorization covers
deployment and verification.

## Plan

Show the muted bell in the clock's activity row while Do Not Disturb is
active. Use the shared slot, gap and indicator color, with a hover label.
Keep the notification center and its existing control. Verify state changes
from the existing shortcut and the notification panel, placement alongside
the stay-awake cup and recording dot, and theme contrast in the preview.
Check the real shortcut in private Wayland. Compare the installed baseline,
deploy with a rollback snapshot, and verify the active shell and guide.

## Result and verification

The muted bell appears in the activity row to the left of the clock
while **Não perturbe** is on. It uses the same slot dimensions and ink as
the stay-awake and recording indicators. Hover shows the active state.
The notification panel and **Super+Ctrl+Alt+Comma** share the existing
quiet preference. [Activity indicators](../visual/straight-bar/status-icons.md#activity-confirmations)

- The focused Qt run reported seven passes. The preview checked the
  notification panel toggle, both bar widths, tooltip appearance and
  dismissal, all three indicators together and contrast in the six
  bundled theme variants.
- `python -m unittest discover -s tests -v` ran 204 cases with no failures
  and three optional Minflair skips. The straight-bar Qt preview and surface
  matrix reported 146 and 26 passes.
- Private Labwc and Hyprland at 125% accepted the registered shortcut through
  the Wayland virtual keyboard. The bell appeared in a 27 px slot with the
  clock centered and disappeared on the second keypress. A notice sent
  while quiet skipped the banner and appeared in history. Both the
  checkout and installed files passed the keyboard probe. A rendered
  pixel check with installed files verified the bell in both palette
  modes and its disappearance.
- The live Quickshell log confirmed reload. The installed file matched the
  published bytes, the notification service reported ready, and Hyprland
  registered the existing shortcut once.

## Recovery

The previous installed `TopBar.qml` and checksum manifests are in
`/var/backups/myarch-polish/quiet-indicator-liui0z79/`. Verify
`after.sha256` from
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`, restore
the previous file with its original mode, and confirm the live Quickshell
reload and notification status.

## Previous round — Type-to-search in the central menu

- **Round** `central-menu-search`
- **Comparison base** `d7171d3` on `main`.
- **Status** Installed and verified.
- **Plan** `88ebba9`.
- **Delivery** `946a273`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> agora vamos fazer o menu central ter uma pesquisa, ela deve começar aparecer somente se começar a digitar.
> Irá aparecer no lugar do texto "ir" atualmente.

The owner authorized type-to-search in the central menu and requested
that the field replace the existing title while typing. The installed
menu source labels the root heading MyArch and submenus with their names.
Use that heading position. Standing authorization covers deployment
and verification.

## Plan

Keep the current heading when the menu opens. Printable input reveals
and focuses the search field at that position. Match central-menu entries
across submenus by title and path, ignoring case and accent marks. Support
arrows and Enter, mouse selection, and Escape or clearing the query to
return to the current menu. Preserve normal navigation, package review,
session confirmation and the separate capture menu.

Verify regular and compact geometry, typing, result dispatch and focus
restoration in Qt and private Wayland. Compare installed files to the
baseline, deploy with a rollback snapshot, and verify that the installed
shell reloads. Update the central menu guide and record the result.

## Result and verification

The heading remains visible on open and gives its space to the focused
search field on the first printable input. Search matches titles,
breadcrumb words and package identifiers, ignoring case and accents.
Results display their parent path. Arrows choose a result, Enter or a click
uses the regular menu route, and Escape or an empty query restores the
earlier menu and selection. Search keeps the window size steady.
[Central menu guide](../visual/straight-bar/central-menu.md)

- The focused Qt cases covered wide Sharp and compact Rounded, the first
  key, the heading position, two-line result height, arrow navigation,
  no results, Escape, clearing with Backspace, exact Firefox package
  handoff and loading defaults when opening a role directly from search.
- `python -m unittest discover -s tests -v` ran 204 cases with no
  failures and three optional Minflair skips. The straight-bar Qt preview
  and surface matrix reported 146 and 26 passes.
- Private Labwc and Hyprland at 125% used Wayland keyboard input to find
  **Área de transferência** with `area`, restore the previous selection
  and submenu, open **Editores de texto** using both words of its path, and
  hand off the keyboard to the clipboard panel. The probe passed with
  the checkout and installed menu files.
- The installed QML matched the published revision. Quickshell's watcher
  reloaded the shell. The live central menu was mapped, and the notification
  service and storage reported ready.

## Recovery

The previous installed `ArchMenu.qml` and checksum manifests are saved
under `/var/backups/myarch-polish/central-menu-search-_ebol4fd/`. Verify
`after.sha256` from
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`, restore
the saved file with its original mode, and verify the Quickshell reload
and central menu navigation.

## Previous round — Expand notification stacks on hover

- **Round** `notification-stack-hover`
- **Comparison base** `54d1106` on `main`.
- **Status** Installed and verified.
- **Plan** `6a253a7`.
- **Delivery** `50749a9`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> faça o botão direito dispensar a notificação. Além disso quando as notificações agruparem (chegar mais de uma) e passar o mouse em cima podia expandir e mostrar ambas

The owner authorized changing the banner's right-click action and
expanding its existing same-source group on hover. Standing authorization
covers deployment and verification.

## Plan

Dismiss the specific banner card under the right button. When the pointer
enters a same-source stack, show separate cards and pause the visible
group's timers. Bound the expanded list to the output and make overflow
scrollable. Collapse on pointer exit. Keep native left-click actions,
the existing group dismiss control on the first card and the history
rules. Keep other senders out of the expanded list.

Verify single and grouped banners, both pointer buttons, hover boundaries,
new arrivals and the waiting notice, timer behavior, compact output
and both corner styles. Exercise real pointer input and D-Bus delivery
in private Wayland, compare installed files against the baseline, and
deploy with a rollback snapshot. Update the notification guide and record
the installed verification.

## Result and verification

Right-click dismisses the selected card. Hover shows the other notifications
from the same app or website beneath the current banner. The display and
expiration timers pause for the hovered stack. The list scrolls when it
reaches the output's height limit. Left-click invokes that card's available
native action. The top card's **×** still dismisses the source group.
[Notification guide](../visual/straight-bar/notifications/README.md#transient-banner-refinement)

- In private Labwc and Hyprland at 125%, the two-card layer grew from 68 to
  136 logical px. With 12 notices it capped at 516 logical px, left an 8 px
  bottom margin, and accepted wheel scrolling and right-click on an older
  card. Pixel-sized layer configuration arrived ahead of the committed input
  region during a rapid pointer jump. The final probe synchronized with the
  rendered frame before entering the second card. Pointer exit collapses the
  stack after a brief delay to tolerate region updates.
- The private pointer probe held the stack for more than five seconds,
  delivered a new card from the same source, and checked that a different
  sender waited. It confirmed that each right-click archived only the
  selected card. This passed with the checkout and installed files. The
  focused Qt cases also checked Light Sharp and compact Dark Rounded, the
  left-click action, the group close button, and overflow scroll restoration.
- `python -m unittest discover -s tests -v` ran 204 cases with no failures
  and three optional Minflair skips. Both private D-Bus notification cases
  passed. Qt reported 144 straight-bar preview passes and 26 surface matrix
  passes.
- Quickshell reloaded the installed QML. Its notification service and storage
  were ready and reported the same history count and quiet preference after
  reload. No test notice was sent through the live notification service.

## Recovery

The three replaced files and checksum manifests are saved in
`/var/backups/myarch-polish/notification-stack-d9ewf7ap/`. From
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`, verify
`after.sha256` against the installed files. Restore `NotificationBanner.qml`
and `LiveNotifications.qml`, then restore `shell.qml` last to trigger a
reload. The added `NotificationBannerStack.qml` may then be removed if it
matches the deployed checksum. Verify Quickshell's configuration log and
notification status. Keep the user history.

## Previous round — Compact themed btop

- **Round** `compact-themed-btop`
- **Comparison base** `e782825` on `main`.
- **Status** Installed and verified.
- **Plan** `2fe57e4`.
- **Delivery** `5d15a29`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> faça o btop seguir os temas e deixe o tamanho dele menor na tela.

The owner authorized the btop theme integration and a smaller opening
window. Standing authorization covers deployment and verification.

## Plan

Generate a native btop theme from the active semantic palette and select it
for **Super+Shift+T** through a dedicated profile. Keep the normal btop
profile available. Use btop's native hot reload for the shortcut instance
and preserve the theme transaction's rollback behavior. Reduce the opening
window's width and height, keep it centered, and check that the standard
panels fit at fractional scale.

Verify both palette modes and safe process targeting in isolation, then
verify the installed shortcut, geometry and active theme after a reversible
deployment. Update the resource and theme guides with the behavior and
recovery.

## Result and verification

The shortcut loads a dedicated native btop theme from the active MyArch
palette. The theme publisher rolls back generated files if Hyprland rejects
the palette. It reloads only an open btop instance whose command matches the
shortcut profile and whose process handles the reload signal. A manually
chosen btop theme remains a profile preference. The ordinary profile is
independent. [Resource monitor guide](../visual/straight-bar/resources/README.md#detailed-monitor-with-btop)

- Private Labwc and Hyprland at 125% accepted **Super+Shift+T** with a
  virtual keyboard and opened a centered 798 × 432 logical px floating
  window. The 44 px top bar was reserved. Pixel counts matched the frame and
  foreground for Veredas, Lula and Oráculo in both modes. The same window and
  process handled all six palettes. **Q** closed the window. This passed
  with the checkout and with the installed files.
- The installed session registered one binding. Dispatching its launch
  command opened the centered 880 × 500 logical px window, down from
  1152 × 680. The live rendering matched Veredas Light. The ordinary btop
  profile was preserved. The initial reload exposed restrictive staging
  permissions. The installed file modes were corrected and the next
  Hyprland reload reported no configuration errors.
- The 16 focused theme tests and 14 Hyprland tests passed. Theme checks
  covered the generated profile and colors, rollback, and reload targeting
  with a different profile and a process with no reload handler.
  `python -m unittest discover -s tests -v` completed 203 cases with no
  failures and three optional Minflair skips. The reload-targeting case
  added after discovery passed in the focused run. Qt reported 142
  straight-bar preview passes and 26 surface matrix passes.

## Recovery

The three replaced files and checksum manifests are saved at
`/var/backups/myarch-polish/compact-btop-R1IWWTX3/`. Verify the installed
files against `after.sha256` from the installed visual directory. Restore
the three backed-up files under
`/usr/local/share/myarchlinux/experiments/visual/` with their original
modes, restore the bindings before removing the newly installed
`straight-bar/btop_theme.py`, and reload Hyprland. Reapply the active
theme through Quickshell and verify its status and the previous shortcut.
The dedicated user profile may be kept for recovery.

## Previous round — Default applications menu

- **Round** `default-applications-menu`
- **Comparison base** `7a9a166` on `main`.
- **Status** Installed and verified.
- **Plan** `dcc4c75`.
- **Delivery** `2b4cca9`.
- **Next action** Resume from published `main` on the next requested round.

## Owner instruction and authorization

> Depois que terminar implemente o menu de apps padrão (browser, edtior de texto etc.)

## Plan

Add **Configuração → Aplicativos padrão** with browser, text editor, file
manager, music player and terminal. Show the installed compatible desktop
entries and mark the effective choice. Reuse the existing role launcher,
keyboard navigation and persistent role settings. Synchronize HTTP, HTTPS
and HTML for browsers, and the configured file or terminal default where
the selected app can handle it. Support role-only choices for apps such as
streaming players. Preserve unrelated preferences and confirm writes before
showing an applied choice.

Verify discovery, changes and failure handling with disposable XDG data.
Check keyboard and pointer behavior and both corner styles, deploy with a
rollback snapshot, and inspect the live menu without selecting a new app
for the owner.

## Result and verification

**Configuração → Aplicativos padrão** lists installed choices for browser,
text editor, file manager, music player and terminal. Each role opens with
the effective choice checked. The submenu uses the shared keyboard and
pointer navigation. A new browser updates HTTP, HTTPS and HTML together.
Registered editors, file managers and audio players can set their role's
file association. Streaming-only players use the MyArch shortcut preference.
The terminal selection uses the XDG terminal list. The reset action clears
an existing role override.
[Default applications guide](hyprland/applications.md)

- The ten focused Python cases passed. Disposable catalogs verified browser
  associations, a higher-priority desktop file, editor shortcut dispatch,
  streaming selection and reset, terminal selection and terminal rollback.
  Unrelated settings survived. The focused Qt run had ten passes, covering
  the new menu in Sharp and compact Rounded, including independent keyboard
  focus and the applied check.
  The full repository run completed 201 cases with zero failures and
  three optional Minflair skips. The editor and terminal rollback cases
  added after discovery passed in the final focused run. The straight-bar
  preview and surface matrix reported 142 and 26 passes.
- In private Labwc and Hyprland, a real keyboard route changed the browser
  and returned focus to the parent menu. Fresh GIO reads confirmed all three
  associations and the unrelated preference survived. The probe passed
  again using the installed runtime files.
- Quickshell reloaded the installed files and the live central menu mapped
  through IPC. The installed catalog resolved all five roles. The check
  used the live catalog in read-only mode and verified the existing role,
  MIME and terminal preference files byte for byte afterward.

## Recovery

The replaced launcher and QML files are saved under
`/var/backups/myarch-polish/default-apps-C0Z5yXTs/` with their relative paths
and checksums. Verify the live files against `after.sha256` before rollback.
Restore the three previous files under `/usr/local/share/myarchlinux/experiments/visual/`,
replace `straight-bar/shell.qml` last, and remove the introduced
`hyprland/default_apps.py` if it still matches the deployed checksum.
Verify Quickshell reload and the application shortcuts.

## Previous round — Centered btop shortcut

- **Round** `centered-btop-shortcut`
- **Comparison base** `3823203` on `main`.
- **Status** Installed and verified.
- **Plan** `ada3dde`.
- **Delivery** `14a7d1b`.
- **Next action** Proceed with the requested default applications menu.

## Owner instruction and authorization

> como o nosso monitor de sistema funciona? Podemos melhorar o funcionamento com o btop?
> Instale o btop e faça-o aparecer centralizado no meio da tela com a bind super shift t

The owner authorized installing btop and binding the requested shortcut in
the live desktop. The existing resource panel samples the kernel only while
visible. btop adds an interactive terminal view for deeper inspection.

## Plan

Install Arch Extra's `btop` with the configured package signature policy.
Bind **Super+Shift+T** to btop in Foot and scope floating, usable sizing and
centering to its dedicated window class. Check the catalog and live binding
for conflicts, then verify the shortcut and geometry in private Wayland and
the installed session. Update the guides and portable package inventory and
record the deployment and recovery.

## Result and verification

Arch installed `btop` 1.4.8-1 from Extra. **Super+Shift+T** launches it in
Foot with application ID `myarch-btop`. The scoped rule floats the window,
keeps it within the opening monitor, and places it at the monitor center.
The Quickshell resource panel continues to sample `/proc` and `/sys` on
demand. [Resource monitor guide](../visual/straight-bar/resources/README.md)

- Private Labwc and Hyprland at 125% accepted the real shortcut via a virtual
  keyboard. It opened a 922 × 490 logical px window within one pixel of the
  monitor center, and **Q** closed it. The synthetic bar reserved 44 px.
- The live compositor reloaded without errors and registered one binding
  for the combination. Dispatching its launch command mapped a centered
  1152 × 680 logical px floating window. The test closed only that window.
- The nine Hyprland module and application tests, three system metrics
  tests and six portability tests passed. `git diff --check` passed.

The previous `bindings.lua` and `windows.lua` and their checksum manifests
are in `/var/backups/myarch-polish/btop-shortcut-4OUzIFhO/`. Verify the
installed hashes before restoring both modules. Stage them beside the
destination and rename them atomically, then reload Hyprland and check its
configuration and binding list.

## Previous round — Clock and activity indicator spacing

- **Round** `clock-indicator-spacing`
- **Comparison base** `e4be781` on `main`.
- **Status** Installed and verified.
- **Plan** `f643b9c`.
- **Delivery** `b2855f1`.
- **Next action** Continue from published `main` on the next requested round.

## Owner instruction and authorization

> Observe a distância que o icon do café tem do relógio e a distância que o monitor do sistema tem.
> Se possível vamos padronizar tudo, e registrar na skill/guia para futuras adições.

The attached screenshot shows the stay-awake cup 22 physical pixels from
the weekday and Resource Monitor 29 pixels from the time with the same
dark-pixel threshold. The current code uses a 16 px activity box and a
27 px Resource Monitor box in the regular bar.

## Plan

Use the same status slot, vertical center and clock-side gap for the
stay-awake cup, recording dot and Resource Monitor. Keep the clock centered
when space permits, with room for workspaces and the right-side status group
when the layout contracts. Verify visual and slot spacing in regular and
compact layouts, including hidden and simultaneous activity indicators.
Check the rendered geometry in private Wayland, update the shell guide and
implementation skill, and deploy the reviewed bar with recovery evidence.

## Result and verification

The cup, recording dot and Resource Monitor use the same status slots.
The bar uses 27 logical px per slot and an 8 px gap in the regular layout,
and 14 px per slot and a 4 px gap in the compact layout. Activity slots
share the same gap and vertical alignment. The open tray's width budget
accounts for visible activity slots. The dot retains its 9 px diameter.
[Shell alignment rules](../design/shell.md) ·
[Implementation skill](../../.agents/skills/implement-myarch-feature/SKILL.md)

- Private Labwc and Hyprland at 125% reproduced the screenshot's visible
  gaps of 22 and 29 physical pixels before the change. With Veredas Light
  and the same dark-pixel threshold, the gaps measured **28 and 29** in
  the regular layout and **7 and 8** in the compact layout. The two activity
  indicators together and recording alone cleared both workspaces and the
  right-hand group. The probe passed again with the installed `TopBar.qml`.
- The Qt bar cases checked regular and compact slot geometry, hidden and
  simultaneous indicators, and clock stability. The compact reflow case
  confirmed that the active and focused workspace remain fully visible.
  The full repository suite ran 198 cases with zero failures and three
  optional Minflair skips. The straight-bar preview and surface matrix
  reported 140 and 26 passes. `git diff --check` passed.
- The installed file matches `b2855f1`. Quickshell reloaded and the bar
  remained mapped at 1516 × 34 logical pixels. A live capture restricted to
  the clock region reported **28 and 29** physical pixels. The owner's
  original screenshot and the live crop were excluded from the repository.

## Recovery

The previous `TopBar.qml` and its checksum manifests are in
`/var/backups/myarch-polish/clock-spacing-TZYrHXVI/`. Compare the installed
file to `after.sha256` and preserve later edits. Stage the saved file beside
its destination under `/usr/local/share/myarchlinux/experiments/visual/straight-bar/`,
replace `TopBar.qml` atomically, and touch `shell.qml` to reload Quickshell.
Verify the bar remains mapped and the clock and Resource Monitor respond.

## Previous round — Text editor installation menu

- **Round** `editor-installation-menu`
- **Comparison base** `b589bbe` on `main`.
- **Status** Installed and verified in the preview, private Wayland and the live shell.
- **Plan** `090af8f`.
- **Delivery** `4ec9db1`.
- **Next action** Resume from published `main` on the next requested round. The physical browser mail notification review remains open.

## Owner instruction and authorization

> vamos fazer o mesmo para edtior de texto (vscode, vscodium, nvim, zed etc...)

The owner authorized an editor submenu in the same installation flow as the
browser menu.

## Plan

Add **Instalar → Editores de texto** with Visual Studio Code and VSCodium from
AUR, and Neovim, Zed, Code - OSS and Helix from Arch Extra. Use the existing
source labels, exact package lookup, installed state and transaction review.
Extend the fixture to cover both categories at regular and compact sizes.
Check native package plans without installing packages, verify the Wayland
handoff, update the installer guide and deploy the reviewed menu.

## Result and verification

**Instalar → Editores de texto** lists Visual Studio Code and VSCodium from
AUR, plus Neovim, Zed, Code - OSS and Helix from Extra. The two curated
submenus derive the source label and installer route from the qualified
package target. An editor entry opens its existing package details and
installation review. Neovim displays **Já instalado** on the notebook.
[Installer guide](../visual/straight-bar/installer-menu/README.md#text-editors)

- Read-only installer queries resolved all six exact package names. The
  two AUR and three uninstalled Extra packages produced launchable reviews.
  Neovim 0.13.0-1 was already present.
- The focused Qt run reported eight passes, including both curated categories
  in wide Sharp and 320 × 220 Rounded layouts. It covered mouse and keyboard
  entry, scrolling, exact review, installed status and the general AUR shortcut.
  `python -m unittest discover -s tests -v` ran 198 cases with zero failures
  and three optional Minflair skips. The straight-bar fixture and surface
  matrix reported 140 and 26 passes. `git diff --check` passed.
- Private Labwc and Hyprland verified the five reviews, the installed Neovim
  state, keyboard focus return and the ordinary AUR route. The fixture logged
  read-only package requests and stopped at review. The same probe was run
  against the installed runtime.
- The installed `ArchMenu.qml` matches `4ec9db1`. Quickshell reloaded its
  configuration and the live central menu mapped and closed through IPC.
  The installed package database and the `text/plain` default still show
  Neovim. No package transaction was started during verification.

## Recovery

The previous `ArchMenu.qml` and checksums are in
`/var/backups/myarch-polish/editor-menu-kKk43tBG/`. Compare the installed file
to `after.sha256` and preserve later edits before restoring the saved copy
under `/usr/local/share/myarchlinux/experiments/visual/straight-bar/`.
Stage the restored file beside its destination and rename it atomically.
Touch the installed `shell.qml` so Quickshell rereads the configuration.

## Previous round — Browser installation menu

- **Round** `browser-installation-menu`
- **Comparison base** `c07de98` on `main`.
- **Status** Installed and verified in the preview, private Wayland and the live shell.
- **Plan** `f83c52e`.
- **Delivery** `a8fe6fd`.
- **Next action** Continue from the published checkpoint. A real incoming browser mail notification observation remains open from the earlier notification round.

## Owner instruction and authorization

> se achar necessário atualize os guias/skill do projeto.
>
> Agora vamos fazer o menu de browsers. Em instalação deve ter a opção de instalar alguns browsers.

The owner authorized a browser installation entry in the existing MyArch
installation menu, with the supporting guide updated where needed.

## Plan

Add **Instalar → Navegadores** with Firefox and Chromium from the official
Arch repository and Helium, Google Chrome and Brave from AUR. Show the
source before opening the installer. Preserve keyboard and pointer back
navigation through the two menu levels.

Open the selected browser as one exact source-qualified package in the
existing installer. Keep package information, AUR recipe inspection and
transaction confirmation in the existing path. Verify the menu and preview
at regular and compact sizes, exercise Wayland focus handoff and real
read-only package resolution, then publish and deploy with recovery evidence.

## Result and verification

The central menu has **Instalar → Navegadores** with Chromium and Firefox
from Extra and Brave, Google Chrome and Helium from AUR. The menu names the
source beside each browser. Back navigation restores selection in the parent
menu. Each entry loads one exact package in the existing installer. The
usual details, PKGBUILD, transaction review and confirmation paths apply.
Installed choices can be inspected and show **Já instalado**. Closing the
installer clears the preset so the ordinary package routes open in search mode.
[Installer guide](../visual/straight-bar/installer-menu/README.md#browsers)

- Read-only queries resolved all five source-qualified packages with the
  configured Arch indices and the AUR resolver. The notebook has stable
  Helium installed. Its installed package advertises the beta package name
  as a provided alias. The browser picker shows the installed version and
  disables the install action for that exact installed package.
- The Qt preview exercised all five rows in the wide Sharp and 320 × 220
  Rounded layouts, including scrolling, pointer selection, keyboard focus,
  back navigation, review cancellation and the unrestricted AUR shortcut.
  The 13 package installer tests passed. The full repository suite
  (`python -m unittest discover -s tests -v`) ran 198 cases with zero
  failures and three optional Minflair skips. The straight-bar fixture and
  surface matrix reported 138 and 26 passes. `git diff --check` passed.
- Private Labwc and Hyprland used real read-only package commands. Keyboard
  navigation opened the official Firefox review and the AUR Brave review
  with exact targets, and confirmed that Enter on installed Helium leaves
  the package details open. Escape restored focus and the next AUR entry
  opened in general search mode. The fixture stopped before installation.
- The installed files match `a8fe6fd`. The installed Quickshell reloaded its
  configuration and the live central menu mapped and closed over IPC. The
  private Wayland probe also passed when run against the installed files.

## Recovery

The four saved runtime QML files and checksum manifests are under
`/var/backups/myarch-polish/browser-menu-u2ZcSXV7/`. Verify the installed
files against `after.sha256` and preserve later changes before rollback.
Restore the four files together under
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`, staging
each beside its destination and replacing `shell.qml` last. Confirm
Quickshell reload and open the central menu to check focus and package routes.

## Previous round — Extend browser palette integration

- **Round** `browser-palette-integration`
- **Comparison base** `dccb24c` on `main`.
- **Status** Completed and installed for the verified browser routes.
- **Plan** `04474e4`.
- **Delivery** `e7399fc`.
- **Next action** Review a real incoming browser mail notification when one arrives. Use the browser guide to enroll a Firefox profile if Firefox is added to the notebook.

## Owner instruction and authorization

> vamos fazer funcionar em qualquer navegador.

The request extends MyArch palette integration beyond the current Helium
adapter. The desktop's light and dark preference is the common system
setting. Full browser chrome colors require an interface each browser supports.

## Plan

Keep the working Helium integration and extend machine-level color to native
Chromium-family builds that read a compatible theme policy. Use fixed browser
targets and protect existing policy files. Generate an opt-in browser interface
stylesheet for compatible Firefox-family profiles using the same palette roles.
Preserve existing browser profiles and settings and keep unsupported browsers
on the standard system appearance preference.

Verify a live Helium refresh and test the Chromium and Firefox paths where
an isolated build is available. Check readable light and dark variants,
existing profile and policy data, absent browsers, failure isolation and
rollback. Deploy the reviewed MyArch files and record the compatibility limits.

## Result and verification

The broad browser opt-in applies the frame color to native Helium, Chromium,
Google Chrome and Brave via their own policy directories. Helium and Chromium
share a single write. The writer only accepts a six-digit color and known
targets, checks directory ownership and file type, and preserves unrelated
policies. Session-side refreshes target recognized default-data browser
processes. The legacy Helium opt-in still works on its own.

The theme publisher also generates `firefox-chrome.css` from the frame,
foreground, field, border and accent roles. A Firefox profile can import the
file and loads changes after restarting. MyArch preserves the profile and
its existing files. Browser palette changes depend on each browser's theme
interface. Edge and other unintegrated browsers can use the system light or
dark preference where supported. [Browser integration guide](../visual/straight-bar/themes/browser-integration.md#myarch-integration)

- Private Labwc and Hyprland exposed disposable Wayland outputs. Browsers
  used temporary profiles, isolated policy directories and an offline local
  page. Helium 0.23.3.1, Chromium 159.0.8154.112, Chrome 159.0.8154.112 and
  Brave 159.1.101.68 changed toolbar color from `#e1e1e2` to `#292e2d` in
  the same window after the Veredas light-to-dark policy refresh. Chromium
  and Firefox used extracted Arch packages. Chrome and Brave used extracted
  vendor packages.
- Firefox 162.0.2 loaded the same generated stylesheet on two starts of one
  disposable profile. Its main chrome matched Veredas Light `#f6f9f0` and
  Dark `#171c18`. The address field and selected-tab samples matched the
  raised role `#dce0d6` and `#313631`. The local web page retained its own
  white background. The test exposed newer Firefox chrome variables, which
  are now included alongside the older variable names.
- `python -m unittest discover -s tests -v` ran 198 cases, with zero failures
  and three optional Minflair skips. The five browser tests passed again
  after the Firefox variable adjustment. They cover fixed paths, unrelated
  files, unsafe directories, shared writes, failure isolation, the legacy
  opt-in and preservation of custom CSS. `git diff --check` passed.
- The installed publisher, adapter and writer match `e7399fc`. `visudo`
  accepted the extended rule and the noninteractive command rejected an
  unsupported target. The existing account kept its other opt-ins, and the
  running Quickshell reapplied Veredas Light through theme IPC. It saved
  the managed seed and Firefox stylesheet with the same `#f6f9f0` frame.
  Helium was closed during the live IPC check. Chrome, Chromium, Brave and
  Firefox were tested without installing them on the notebook. No profile
  was enrolled and no policy target was created for an absent browser.

## Recovery

The snapshot is `/var/backups/myarch-polish/browser-palette-iwNKgz0l/`.
It contains the previous publisher, browser adapter, writer, sudoers rule,
user integration choices and shared Chromium policy. Check `after.sha256`
and preserve later edits before restoring affected files. Stage replacements
next to their destinations for atomic renames. Validate the restored rule
with `visudo -c`. For a partial rollback, use the browser guide to disable
the broad opt-in, remove MyArch policies created for additional browsers,
and remove any userChrome imports that were enrolled afterward. Reapply
the selected theme through Quickshell and check the adapter status.

## Previous round — Browser link focus and screenshot location

- **Round** `browser-link-focus-and-xdg-screenshots`
- **Comparison base** `ed7191d` on `main`.
- **Status** Completed and installed.
- **Plan** `50f08cd`.
- **Delivery** `440ae5f`.
- **Next action** Resume the still-open real browser mail review when a notification arrives.

## Owner instruction and authorization

> 1- Vamos fazer o foco ir para o navegador padrão quanto abrir um link que abra uma guia no navegador.
> 2- Fazer as prints serem armazenadas nas pasta de imagens padrão do sistema. Atualmente as prints vão para pictures, mas a pasta padrão do sistema é Imagens, por exemplo. Como fazer o sistema reconhecer? Indenpedente da lingua.

The owner authorized implementation and live verification of both changes.

## Plan

Trace HTTP and HTTPS handoff to the desktop default browser and verify how
Hyprland handles a request from an already-open browser on another workspace.
Use the compositor's activation path and retain desktop default resolution.
Verify that the new tab and its browser window receive focus.

Resolve the default Omasnap destination from the user's XDG Pictures
directory on each launch, keeping the `Screenshots` subdirectory and the
explicit `OMASNAP_SCREENSHOT_DIR` override. Verify localized paths, spaces,
custom directories and fallback behavior. Review both screenshot entry points.

Run the relevant repository and private Wayland checks. Back up the specific
installed files, deploy with a reversible procedure and verify the installed
behavior and remote synchronization.

## Result and verification

The Hyprland system defaults now honor application activation requests. A
browser that asks to activate its existing window can receive focus on its
current workspace. HTTP and HTTPS still use their desktop MIME handlers.
Other applications can also ask to activate. The personal module can override
this setting. [Look and feel](hyprland/looknfeel.md)

Print and the Quickshell capture menu share the Omasnap launcher. It queries
`xdg-user-dir PICTURES` on each launch and saves under `Screenshots`. The
launcher keeps the explicit destination override and falls back to
`~/Pictures/Screenshots` when there is no dedicated Pictures directory.
[Capture destinations](../visual/straight-bar/capture.md#use)

- In private Labwc and Hyprland 0.57.2, a real GTK link opened a local page
  as a tab in an existing Helium window on workspace 1. With activation
  disabled, the source kept focus on workspace 2. The installed module
  enabled activation and the next link focused the same Helium window on
  workspace 1. The installed Omasnap launcher also saved a 1280 × 720 PNG
  under a disposable XDG Images path containing spaces.
- The layered Wayland probe passed with a privately extracted `wtype`,
  including the default activation setting, the personal override and
  reload. The standalone `Hyprland --verify-config` command segfaulted.
  The private compositor and live reload independently loaded the Lua
  configuration with no reported errors.
- `python -m unittest discover -s tests -v` ran 196 cases with zero failures
  and three skips for optional Minflair fixtures. The capture tests used
  localized, non-Latin and custom absolute paths and checked the explicit
  override and fallback. `bash -n` and `git diff --check` passed.
- The two installed files match `440ae5f`. The live compositor reports
  `misc:focus_on_activate = true`, both URI schemes resolve to Helium and
  the live XDG Pictures directory resolves to `Imagens`. The Print binding
  remains registered. Review confirmed that both capture entry points invoke
  the same launcher and that application association and recording use their
  existing paths.

## Recovery

The previous files and SHA-256 manifests are in
`/var/backups/myarch-polish/link-capture-eUW1eedM/`. Verify the installed
files against `after.sha256` and check for later changes before rollback.
From the backup, restore `hyprland/defaults/looknfeel.lua` and/or
`straight-bar/screenshot.sh` under `/usr/local/share/myarchlinux/experiments/visual/`
by staging each file in its destination directory and atomically renaming
it over the installed file. Reload Hyprland after restoring the Lua file
and check `hyprctl configerrors` and the effective activation setting.

## Previous round — Notification banner layout and interactions

- **Round** `notification-banner-refinement`
- **Comparison base** `513a42c` on `main`.
- **Status** Five-second duration installed and verified. Real incoming mail remains for physical review.
- **Plan** `e7df1ae`.
- **Delivery** `16596db`.
- **Next action** Review the next real browser email and its right-click destination.

## Five-second duration follow-up

> aumente o tempo de notificação para 5 segundos

The request authorizes changing the application banner timeout to five
seconds from comparison base `b4ebd7f` on `main`. Preserve hover pause and
resume, dismissal, source grouping and notification history semantics.
Update the timing assertions and behavior guide, verify in private D-Bus
and Wayland, then back up and deploy the live timer component.

The follow-up plan is `7503c11` and the delivery is `2275826`. The single
five-second constant resets the visible time for each banner. The existing
hover, dismissal, grouping and history paths continue to use the same timer.
The 13 notification Python checks passed, including the private D-Bus
timer and hover case. The offscreen Qt preview and surface matrix reported
136 and 26 passes. The private Labwc and Hyprland fixture measured a
5.03-second timeout and confirmed hover beyond five seconds, grouping,
right-click and direct dismissal. The full repository suite
(`python -m unittest discover -s tests -v`) reported 196 cases, zero
failures and three skips for optional upstream Minflair fixtures.

The installed QML matches the delivery. The first measurement still saw
the earlier timeout after atomic replacement. Touching the existing
installed `shell.qml` triggered Quickshell's file watcher. The log
confirmed configuration reload, and the second live transient fixture
unmapped 4.97 seconds after observation with the history count unchanged.
The pre-change `LiveNotifications.qml` and its manifest are saved under
`/var/backups/myarch-polish/notification-duration-stnueswe/`. Verify the
installed delivery hash and preserve later edits before atomically
restoring that single component. Touch the installed `shell.qml` after
restoring it and verify the notification service and banner timeout.

## Original refinement

> vamos refinar as notificações.
> Atualmente precisamos de melhorias no texto e tamanho das notificações.
> [Image #1]
>
> As vezes sobram espações grandes vazios em baixo.
> Precisamos rever a posição do texto no card.
> As vezes o texto dos emails que chegam no navegador não aparecem.
> Podemos adicionar a os seguintes comportamentos.
>
> Notificação some deposi de 2.5 segundos segundos / Botão direto some com as notificações / Se o mouse ficar em cima a notificação não some / Se clicar com botão direito leva a ela (site, software, terminal etc) / Se receber notificações do mesmo software / site elas empilham
>
> Além disso tudo isso precisa ter uma animação assim como as janelas da bar.

Derive banner height from the content, including wrapped mail previews.
Extract a browser's origin prefix into a separate label and leave the
actual message visible. Use a visible dismiss button, the existing left
activation and a right-click route to the notification's default action,
its validated website origin or its installed desktop entry. Use the
notification center when the sender supplies no usable destination.

Show the most recent source as a visual stack, with other notices from
that source still individually available in the center. Give app banners
2.5 seconds of visible time. Pause while hovered, keep the displayed
notice stable under the pointer, resume the remaining time on exit and
keep the latest incoming notice ready during hover. Keep history, quiet
mode, fullscreen filtering and explicit actions. Reuse Hyprland's layer
motion and add short movement for changes inside the visible surface,
following the shared animation preference.

Verify short and multiline bodies, browser origins, grouping, dismissal,
activation, timing and motion in the Qt preview, private D-Bus and private
Wayland where applicable. Deploy the reviewed files with a rollback
snapshot and verify the installed notification service.

## Result and review

The previous banner had a fixed minimum visual size and reserved two
message lines. Chromium's Linux bridge can prepend a website and a blank
line to the notification body. The banner now sizes from its content,
aligns the title and message beside the avatar and shows up to four body
lines. The service requests a separate website hint and also handles the
older browser prefix. The notification center keeps the remaining body
when the sender provides it.
[Chromium Linux notification bridge](https://chromium.googlesource.com/chromium/src/+/main/chrome/browser/notifications/notification_platform_bridge_linux.cc)

The visible timer gives an application banner 2.5 seconds. Hover pauses
the remaining time and keeps the top notice stable. The most recent
waiting notice can appear after the hovered one closes. The latest source
groups by site or application, with up to two visible card edges and a
count. The close button dismisses that group. Right-click uses a native
opening action, a validated site origin or an installed application entry.
The center is available when the sender supplies no opening target.
Hyprland animates the layer, and replacement content moves and fades
for 105 ms inside it when animations are enabled.
[Notification behavior](../visual/straight-bar/notifications/README.md#transient-banner-refinement)

The notification lifecycle, storage, gate, fullscreen and clipboard
checks passed all 13 cases. The straight-bar preview and surface matrix
reported 136 and 26 passes. The final focused Qt case verified sizing,
wrapping, both pointer actions, dismissal, motion and the motion switch.
A private Labwc and Hyprland probe measured a 352 × 64 short banner and
352 × 113 multiline browser banner in Sharp and Rounded respectively.
It verified the timeout, hover with a virtual pointer, an exact D-Bus
opening action, direct close and website grouping. A disposable desktop
entry verified the application-launch fallback separately. The email
payloads used synthetic message bodies and browser origin formats.

## Installation and recovery

The three installed QML files match the delivery. Quickshell logged a
configuration reload and the live service advertised the new origin
capability. A live transient fixture measured 64 logical pixels high and
unmapped after 2.54 seconds. The history count stayed at 36 through that
fixture. The installed compositor and animation preference were used.

The previous `NotificationBanner.qml`, `LiveNotifications.qml`, `shell.qml`
and their SHA-256 manifest are under
`/var/backups/myarch-polish/notification-banners-cvvfye18/`. Verify the
installed delivery hashes and preserve later edits before recovery.
Stage the saved components and shell beside the installed copies under
`/usr/local/share/myarchlinux/experiments/visual/straight-bar/`. Replace
the components before the shell, then check Quickshell's reload log and
the notification service status.

# Previous round — Browser light and dark theme colors

- **Round** `browser-theme-light-dark`
- **Comparison base** `07feb57` on `main`.
- **Status** Corrected and installed. All six paired variants passed private Helium review and the active light theme was verified in the running browser.
- **Plan** `6cb2aca`.
- **Delivery** `fb374e1`.
- **Next action** Resume from any specific palette, browser or website that still reports a mismatch.

> verifiques se as cores do dos temas em navegadores estão certas.
> Parecem invertidas em tema escuro e claro.

The active desktop is Veredas Light and reports light mode to the XDG
Settings portal. The installed policy seeds Helium with the green accent.
In a private Helium profile, the installed light seed generated a dark
frame and toolbar while a local web page selected its light CSS variant.

Check the browser's window colors separately from the website preference.
Correct the existing theme seed or policy using behavior verified in Helium,
covering all three light and dark pairs. Preserve the existing policy
writer's authority, the integration opt-in, live refresh, and personal
browser data. Use offline private profiles for theme switching and
measure representative frame and toolbar pixels. Verify the current
desktop and browser policy after reversible installation, then publish
the evidence and recovery path.

## Result and review

The installed Helium 0.23.3.1 generated a dark toolbar from every light
accent, and a light toolbar from the Oráculo and Veredas dark accents.
Lula Dark already generated a dark toolbar. The theme publisher now
passes the palette's frame color to the existing Chromium color policy.
The policy writer and its authorization still take a single hexadecimal
RGB value. Helium derives the final toolbar and active-tab tones from
that value. The existing GTK and XDG Settings mode remains the source of
the preference exposed to web content.

An offline headless Labwc session used a temporary Helium profile, a
private policy mount and a disposable Settings portal. The same running
browser refreshed both seeds for each of the six installed variants.
A local HTML fixture selected the matching `prefers-color-scheme`
background in each case. The frame seed produced a correctly light or
dark toolbar for all six. For Veredas, the sampled toolbar changed from
`#35462e` to `#e1e1e2` in light and from `#f6f9f4` to `#292e2d` in dark.
Adding `BrowserColorScheme` to the test payload with the old seed produced
the same toolbar samples, so the delivered payload retains the one color key.
[Browser integration and all samples](../visual/straight-bar/themes/browser-integration.md#myarch-integration)

`python -m unittest tests.test_browser_theme tests.test_straight_bar_theme
tests.test_directory_themes -v` passed all 29 tests. These cover both mode
arguments, the browser opt-in, theme transaction ordering, the failure and
closed-browser paths and the existing writer restrictions. Python parsing
and `git diff --check` passed.

## Installation and recovery

Both installed adapter files match the reviewed commit. The current
Veredas Light session reported `prefer-light` and portal value `2`. The
adapter refreshed the running Helium session with the policy seed
`#f6f9f0`. The live browser's sampled toolbar rows showed light tones,
including `#d3e5b9` and `#ffffff`. The desktop stayed on Veredas Light.
Only Helium is installed and verified on this machine.

The prior `apply_theme.py`, `browser_theme.py`, `myarch-theme.json` and
their comparison context are in
`/var/backups/myarch-browser/frame-colors-tplw56gb/`. Compare the two
installed adapter hashes with the delivery in `manifest.json` and keep
later edits. Restore the browser adapter first and then the theme
publisher to `/usr/local/share/myarchlinux/experiments/visual/straight-bar/`.
Refresh the active theme through the restored adapter. For Veredas Light,
the previous policy snapshot records the prior seed `#537b3f`. Apply a
restored seed only through the existing [policy writer and refresh](../visual/straight-bar/themes/browser-integration.md#myarch-integration).

# Previous round — Held volume and brightness keys

- **Round** `media-key-hold-delay`
- **Comparison base** `32ab90e` on `main`.
- **Status** Implemented, installed and technically reviewed. The owner confirmed the previous tap response. Held-key feel awaits physical review of this update.
- **Plan** `579ecc0`.
- **Delivery** `e50cf67`.
- **Next action** Compare taps, holds and reversals at the physical keyboard. Resume from feedback on the initial hold delay or cadence.

> Clicando sem parar ficou bem mais reponsível mesmo, mas segurando segue um pouco lento.
> Essas mudanças são aceitaveis em qualquer hardware certo?

The owner confirmed faster taps and reported that holding still feels slow.
The active Hyprland session reports a 600 ms repeat delay and 25 repeats
per second. Hyprland 0.57.2 gives repeating compositor shortcuts the
keyboard's delay, and it exposes a nonblocking Lua timer and a query for
the compositor's pressed key state.

Tune the initial hold delay for volume and brightness. Preserve ordinary
typing, single taps and the prior level transport and device handling.
Use the compositor's pressed state to stop on release and on loss of the
keyboard. Keep native repeat as a fallback where the required Lua API is
absent. Verify injected tap, hold, release, disconnect, quick reversal and
ordinary key repeat in private Wayland. Verify the installed configuration
and record which portability claims the legacy fallback, backend fixtures
and ThinkPad evidence support.

## Result and compatibility

The four volume and display-brightness actions start repeating after
240 ms. A shorter session delay takes precedence. They use the configured
session repeat rate and stop when Hyprland clears the held key. The newest
direction takes over on reversal. Disabling session repeat leaves a single
step on press. The native shortcut path applies when the Lua key-state
and timer API is unavailable. A custom per-device repeat profile can use
native repeat through a personal binding override.
[Hyprland input options](https://wiki.hypr.land/0.57.0/configuring/core/config-options/#input) ·
[Hyprland 0.57.2 Lua implementation](https://github.com/hyprwm/Hyprland/blob/v0.57.2/src/config/lua/bindings/LuaBindingsToplevel.cpp#L385)

The bindings use the standard multimedia key symbols. Audio follows the
available PipeWire output, and brightness uses devices that expose a
controllable Linux display backlight. The hardware path can report
unavailable or write failure. These behaviors were tested on the ThinkPad
and with disposable adapters. External display brightness and firmware
key delivery vary by machine. Physical coverage is limited to the
development ThinkPad.
[OSD guide](../visual/straight-bar/osd/README.md#live-multimedia-keys)

## Verification and recovery

In private Hyprland 0.57.2 with a Labwc parent, a Wayland virtual keyboard
sent standard evdev keycodes under the default XKB resolution mode. A
disposable helper logged commands without changing sound or brightness.
From the first command to the first repeat, the baseline took 609 ms and
the updated four keys took 244–253 ms. An unrelated repeating binding took
611 ms. The missing-API control used the native route at 607 ms. Single
taps, release, disconnect, reversal, repeat disabled and a held mute all
passed. The binding inventory assertions cover the five intentional
media binding shapes. Lua syntax, Python compilation, `git diff --check`
and the 12 focused module, app-role and level-control tests passed.

The installed binding module matches the delivery. The effective
configuration loaded all four media callbacks without errors. The live
session still reports a 600 ms general repeat delay and 25 repeats per
second. An inventory comparison found the previous binding shapes outside
the four changed keys. The notebook mode and 1.25 scale were verified
after reload.

The previous binding module and its manifest are in
`/var/backups/myarch-polish/media-hold-orumn2k8/`. Compare the installed
module against the delivery hash in `sha256.txt`, preserving later edits.
Stage the saved `bindings.lua` beside the installed module under
`/usr/local/share/myarchlinux/experiments/visual/hyprland/defaults/`, then
replace it atomically and reload Hyprland. Check `hyprctl configerrors`,
the bindings and the session scale after recovery.

# Previous round — Responsive volume and brightness OSD

- **Round** `responsive-level-osd`
- **Comparison base** `070e31d` on `main`.
- **Status** Implemented, installed and technically reviewed. Physical keyboard feel awaits owner review.
- **Plan** `ae0407e`.
- **Delivery** `55fb8b2`.
- **Next action** Try a tap, a hold and a quick reversal on both multimedia controls at the physical seat. Resume from any concrete feedback.

> atualmente os OSD de volume e brilho não parecem fluídos e responsivos o suficientes.

Measure the command path separately from the Wayland frame. Reduce startup
overhead for media key requests and serialized backlight updates where
measurement justifies it. Retain the established shortcut fallback,
confirmed backlight readings, five-point adjustments, limits, and feedback
for unavailable devices. Scope transport changes to the OSD media keys.

Show the first reading directly. Let the fill and handle move together
on repeated adjustments while the number updates immediately. Retarget
short motion on reversal and follow the shared animation preference.
Keep the click-through geometry, both corner styles and current timeouts.
Exercise tap, repeat, direction changes, unavailable controls, shell
fallback and timeout in isolation. Compare available live measurements,
verify the installed shell and keep a rollback snapshot.

## Result and review

The multimedia helper sends its five actions through a per-display Unix
socket inside the private XDG runtime directory. Both IPC paths call the
same shell controls. The original CLI and hardware-tool path handles an
absent listener. A lost reply after sending a command does not trigger a
second adjustment. The backlight helper now stays ready and serializes
operations using the existing device query, write and readback. Each
reported brightness comes from the applied hardware level. Volume and
brightness steps remain five points. The mute key toggles once per press.

The first reading, a change of control and an error snap to the relevant
position. While the same numeric reading is visible, the fill and handle
move together over 64 ms while the number updates immediately. The motion
follows the shared animation preference. A new reading retargets movement
from its current position. The OSD continues to use its click-through layer.
[OSD guide](../visual/straight-bar/osd/README.md)

Six synthetic taps per control ran in the same private Labwc and Hyprland
setup before and after the change. The clock started when launching the
shortcut helper. QML logged the new value and a separate compositor poll
observed the mapped layer. The private audio state and backlight simulated
controls with a 6 ms backlight write delay.

| Control | Median to QML reading, before → after | Median to mapped layer, before → after |
| --- | --- | --- |
| Volume | 147 → 16 ms | 196 → 65 ms |
| Brightness | 146 → 22 ms | 184 → 64 ms |

At 40 ms between requests the six-step test showed `45, 50, 55, 60, 55, 50`
for both controls. The focused run used the setup and test hooks in
[the geometry probe](../../tests/wayland/straight_bar_scale_geometry.py).
It checked min and max feedback, volume unavailable, backlight reads,
queued changes, write failure and retry. Breaking the isolated backlight
worker reported unavailable, and the next request started a new worker and
applied once. A separate private PipeWire and Wayland fixture adjusted a
null sink from 40% through 45%, 50% and 55%, reversed to 50% and toggled
mute twice. Qt checked immediate first readings, interrupted motion,
disabled motion, muted and error states, and Sharp and Rounded layouts.
Python checked fallback, lost responses and stream validation.

`python -m unittest discover -s tests -v` passed the completed cases and
reported three skips for optional Minflair fixtures. The run was
interrupted during the private Wi-Fi fixture. That fixture and the last
six window tests passed in separate runs. The Qt output included 136
straight-bar cases and 26 surface-matrix cases. Lua parsing and
`git diff --check` passed.

## Installation and recovery

All six file hashes matched the reviewed delivery. Quickshell logged a
configuration reload and the installed private socket responded. Two
read-only brightness reports used the same helper process and mapped the
OSD. A cropped live capture displayed 50%, matching the independent
hardware read. Hyprland accepted the effective media bindings with no
configuration errors. Its reload selected automatic scale, so the prior
1.25 scale was reapplied and checked with the saved mode, position,
refresh rate and transform. The private timing sample ends at the
compositor and does not measure a physical key or the display's scanout.

The six previous files and the SHA-256 manifest are in
`/var/backups/myarch-polish/responsive-level-ow0nlzta/`. Compare the
installed files with the delivery hashes and keep any subsequent edits.
Restore its two `hyprland` and four `straight-bar` files to the corresponding
paths under `/usr/local/share/myarchlinux/experiments/visual/`. Stage the
replacement files on the same filesystem. Restore the helpers first,
then the QML components and shell, and the bindings last. Reload Hyprland
and check its config, the active output scale, the Quickshell reload log
and the level controls.

# Previous round — Touchpad, launcher icons and level feedback

- **Round** `touchpad-launcher-level-feedback`
- **Comparison base** `63c4043` on `main`.
- **Status** Implemented, installed and technically reviewed. Physical touchpad feel and multimedia key feedback await owner review.
- **Plan** `8707a82`.
- **Delivery** `cb7112e`.
- **Next action** Compare short and long two-finger scrolls in the browser and file manager, and try tapping and holding the volume and brightness keys on the notebook. Resume from any concrete feedback.

> Você tem permissão total para fazer tudo, senha sudo se necessário: [redacted].
> Vamos implementar algumas melhorias para o sistema.
>
> 1- Scroll do touchpad no SO em geral precisa ser mais preciso e fluído.
> 2- ícones do AppLauncher precisam aparecer junto do software instalado.
> 3- Precisamos refinar a velocidade do OSD de volume e brilho.

Tune Hyprland's touchpad scroll factor to make small two-finger movements
easier to control. Retain the personal and per-device override paths. Verify
the effective value, touchpad capability and mouse-wheel setting, and leave
physical cross-application feel for owner confirmation.

Trace launcher rows from the desktop catalog through the image provider.
Fix resolution for installed applications and ensure catalog updates can
display their icons. Exercise named and absolute icons, missing assets,
an installation arriving while the launcher catalog is running and a real
installed catalog. Preserve keyboard selection, activation and fallback
for entries without a usable icon.

Measure the first visible OSD frame and how long it stays visible. Tune the
volume and brightness feedback together without changing the adjustment
increments. Verify rapid updates, readable errors and the click-through
layer in the actual compositor. Check the affected layouts in Sharp and
Rounded. Deploy only reviewed files with a rollback snapshot and verify the
installed session. Record the commands, observations and remaining physical
checks in this round.

## Result and review

- **Touchpad.** Hyprland scales touchpad scroll deltas by `0.75`, down from
  `1.0`. The mouse wheel uses its separate factor at `1.0`. A private
  Hyprland session verified the new default, a `0.60` personal override and
  the default again after reload. The active ThinkPad session reported
  `0.75`, identified an ELAN touchpad with no device-specific factor, and
  reported no configuration errors. Application toolkits still own motion
  and momentum, so the preferred feel needs physical review.
  [Input guide](hyprland/input.md)
- **AppLauncher.** A screen capture from the baseline live session already
  showed icons for several installed applications. A separate offscreen
  Quickshell probe reproduced missing named icons despite the icon files
  being present. The Gio catalog now resolves installed icon files with GTK
  4 when available and keeps theme names for Quickshell when lookup cannot
  supply a file. A probe with GTK disabled preserved the original icon name.
  The installed catalog resolved 17 of 17 visible entries,
  and Qt loaded all 17 at delegate size. The private Wayland probe rendered
  an icon for a desktop entry added while the launcher was open, removed the
  fixture entry, and activated the existing disposable entry. The working
  session's GTK 4 lookup included the inherited launcher XDG search paths.
  [Launcher guide](../visual/straight-bar/launcher/README.md)
- **Level feedback.** Volume, mute level and brightness use a 1.1-second
  display timer. Text confirmations and errors get 1.6 seconds. Hyprland's
  OSD rule maps the layer at full opacity and skips the exit fade. At the
  notebook's scale of 1.25, four synthetic IPC requests gave a median of
  87 ms to observe the fully opaque layer via `hyprctl -j layers` and
  1.16 seconds to observe it unmapped. The baseline pixel sample settled at
  a median of 167 ms and matched the settled frame for about 1.64 seconds.
  The first figure for each revision uses a different observation method.
  In private Wayland, Sharp and Rounded both replaced volume with brightness,
  restarted the timer and advertised an empty input region. The private
  shortcut helper preserved boundary feedback, queued brightness, write
  failure and retry with simulated hardware.
  [OSD guide](../visual/straight-bar/osd/README.md)

`python -m unittest discover -s tests -v` ran 193 tests successfully with
three skips for unavailable optional Minflair fixtures. The Qt output
included 135 straight-bar passes and 26 surface-matrix passes. The focused
private Wayland run used the setup and fixture hooks from
[the geometry probe](../../tests/wayland/straight_bar_scale_geometry.py),
with a private Labwc parent, Hyprland 0.57.2, disposable launcher data and no
host audio or backlight writes. Lua parsing and `git diff --check` passed.

## Installation and recovery

The five installed files matched the comparison revision before replacement
and matched the delivery afterward. The runtime logged Quickshell reload
and configuration load, and the bar and wallpaper were mapped afterward.
Hyprland reload selected its automatic 1.5 scale, so the previous runtime scale of
1.25 was reapplied to the notebook output with its existing mode and
position. The scale was verified before the OSD timing sample.

The previous files and their SHA-256 manifest are in
`/var/backups/myarch-polish/touchpad-launcher-osd-8ko9s_br/`. To recover,
compare the installed files against the delivery hashes in `manifest.json`
and preserve subsequent edits. Restore its three `straight-bar` files and
two `hyprland/defaults` files to the corresponding paths under
`/usr/local/share/myarchlinux/experiments/visual/`. Stage replacements on the
same filesystem and install both QML files after the catalog helper. Then
reload Hyprland, verify configuration errors and restore the previous
session scale if automatic scaling changed it. Check Quickshell's reload
log, the catalog, and a volume or brightness OSD before resuming.

# Previous round — MyArch implementation guide and skill

- **Round** `implementation-guide`
- **Comparison base** `80bf6b2` on local main.
- **Status** Completed and reviewed. The owner authorized publication of the local `main` backlog.
- **Plan** `a5dd08b`.
- **Delivery** `ef34e8c`.
- **Next action** Use the implementation guide to select design references and validation for the next authorized feature round.

> vamos criar mais um guia/skill de tudo isso que fizemos. Esse novo documento deve ser um guia para os agentes/humanos saberem no que precisam ter atenção para implementar qualquer coisa nova no sistema, ele deve apontar para as outras skills, deisgn etc.
>
> Deve listar comportamente, funcionar em qualquer hardware, rounded e sharp etc.
>
> leve o tempo que for.

Synthesize the accepted interaction, geometry, motion, portability,
verification and recovery practices into a guide for contributors. Use a
small, discoverable repository skill to route agents to that guide and to
the existing theme skill. Link from the contributor entry points and preserve
the existing scope and authorization workflow. Treat hardware portability as
capability-based behavior with evidence on tested environments. Validate
skill metadata, new relative links and referenced check entry points. No live
deployment is part of this documentation round.

The [implementation guide](implementation-guide.md) is the contributor
reference. The [repository skill](../../.agents/skills/implement-myarch-feature/SKILL.md)
routes agents to it and to the existing theme workflow. AGENTS.md and the
repository and design indexes link to the new material. Hardware guidance
uses observed capabilities, including read-only and absent states. The same
guide covers applied, focused and hovered options, the tray's two buttons,
both corner styles, motion and first-open geometry, and review and recovery.

Review followed the guide for a new picker, a theme port and an external
display without brightness control. New relative links and heading targets
resolved. The `skill-creator` validator passed with PyYAML in a temporary
environment. The two referenced Wayland probes exposed their documented
arguments with `--help`. The isolated command `python -m unittest discover -s
tests -p test_straight_bar_preview.py -k surface_matrix -v` passed on Qt
6.12.1, including 24 combinations across the six themes, two corner styles
and two widths. This round changed documentation and skill files. Live
runtime and physical hardware checks were outside its scope.

> os commits estão apenas locais? Envie tudo para o repo.

This instruction ends the publication hold. The delivery and the preceding
local commits are included in the fast-forward push to `origin/main` with
this handoff.

# Previous round — Menu focus and applied selection

- **Round** `menu-focus-and-selection`
- **Comparison base** `ebc8edd` on local main.
- **Status** Installed and verified under the local publication hold.
- **Next action** Continue from the installed menu styling and record any further physical feedback.

> algo que temos que rever em todos sistema é a ação de passar entre as opções de qualquer menu, a primeira é a selecionada e a segunda é a opção em foco no momento, as cores podem confundir, precisamos dar uma atenção a mais para esse detalhe.

The supplied Volume screenshot shows the current device and the navigated
option with the same selection fill. At the comparison base, the shared
picker uses the same color for `currentIndex` and `highlightedIndex`.
Use a check and the theme selection fill for the applied value, a neutral
outline for keyboard navigation and a quiet hover fill for the pointer.
Keep independent cues when both states are on one row. Apply the same
distinction to shared rows, command menus, tray menus and appearance
options. Preserve real checked states, disabled actions, and keyboard and
pointer activation. Verify the shared palette, compact geometry, keyboard
cancel and confirm, and deploy with guarded recovery.

The shared picker now paints the active value with a check and selection
fill. The keyboard cursor gets an outline in the theme's foreground color.
On Qt 6.12, the pointer can hover independently without moving that cursor.
Older versions use the combo box's native hover behavior and still keep the
applied value distinct. Escape closes the popup without applying the
highlighted choice. [Qt ComboBox reference](https://doc.qt.io/qt-6.12/qml-qtquick-controls-combobox.html)

The shared row keeps applied marks and uses the new outline for focus. The
Arch, capture, session, recording, launcher and tray command lists give
keyboard navigation an outline without implying a checked action. The
appearance and package lists distinguish applied or marked items from the
cursor. Selected days, monitors and power profiles retain their state cues
alongside the neutral focus outline.

The Qt suite passed 135 cases and the surface matrix passed 26, covering
six themes, both corner styles and two widths. The Volume regression case
moved the keyboard cursor and pointer independently, checked the applied
marker and colors, cancelled, reopened and committed the other choice.
A private Wayland probe repeated the keyboard path with synthetic audio,
and a captured frame was visually reviewed. The deployment and guarded
rollback passed on a disposable copy. All 14 live files matched the reviewed
versions. The watcher did not reload, so the shell was restarted through
Hyprland with recording idle and notifications clear. Notification history
remained available, and the live Volume and Arch menu opened and closed.
The first live Volume opening after restart resized from 103 to 337 px.
The repeated opening held 337 px. That separate sizing behavior was observed
during verification and was outside this styling round.

The previous shell is retained at
`/usr/local/share/myarchlinux/menu-focus-backups/shortcut-window-zgwl7ei7`.
After checking for later changes, restore it with
`sudo python tools/deploy-menu-focus.py --rollback /usr/local/share/myarchlinux/menu-focus-backups/shortcut-window-zgwl7ei7`.
Verify the shell reload and state separately.

# Previous round — Monitor, calendar and battery refinements

- **Round** `monitor-opening-size`
- **Comparison base** `3da8519` on local main.
- **Status** Installed, reloaded and verified in the active session.
- **Next action** Continue from the installed revision and record further physical feedback when available.

> verifique por que a janela de monitores dá um pequeno flick ao abrir.

Two live openings at scale 1.25 held the same width and top position but
changed height from 490 to 482 and through several intermediate values
before returning to 490. A private Quickshell trace showed the backing window
reporting zero width while hidden, a temporary 500 px while opening and then
the intended 320 px. The popup takes its width from that temporary window
geometry, so the compact breakpoint changes its padding and preferred height.
The existing 180 ms height animation prolongs the correction. The live
trace also reproduced on a repeated opening, and private external-output
tests reproduced without a backlight refresh.

Give the live Monitor popup the layer's requested width and height so its
layout can settle before Wayland assigns the backing window size. Retain
responsive fitting and the existing animation for genuine height changes.
Check cold and repeated opens, fitting at compact sizes and real monitor
controls in isolation, then install the reviewed file with guarded recovery.
Keep commits local under the publication hold.

> O fundo que indica a seleção do calendário precisar de uma atenção, além disso ainda há resquicios de sharp no calendário aberto.

The supplied screenshot shows the clock's active fill touching its lettering
and a square focus outline on the selected day. Give the active clock a
balanced horizontal inset and readable foreground, and follow the chosen
corner style on calendar day backgrounds and focus outlines. Verify the
calendar's date navigation and focus in both styles.

> Verifique por que tem um grande espaço vazio na janela de bateria, tem sentido estar ali? Se não, arrume.

The battery panel reserves a fixed 326 px when a battery is present, even
though battery health and history are in the separate options menu. Fit the
main panel to its visible controls and feedback while allowing the body to
scroll on a short display. Hide the inactive charge-limit rail when there is
no slider or applied threshold. Verify battery, desktop and constrained
layouts along with the other changes.

## Result and review

The live Monitor panel now uses the layer's requested geometry. Its normal
height uses the known diagram rows, settings and selected output's brightness
row so a stale hidden layout cannot affect its first frame. A private
Wayland probe recorded a consistent 320 × 490 for the internal display
and 320 × 433 for the external display from the first sampled frame, with
the compositor animations enabled. On the installed session at scale 1.25,
both sampled openings remained 320 × 490 from the first frame. The scale
draft, discard, output rotation and brightness test fixture still worked.

The clock's active fill now leaves space around the text, with quieter
foreground text and a single highlight. The calendar's selected day uses
the themed fill, its focus outline follows the corner style, and today's
underline stays available when another date is selected.

The battery panel sizes itself to its visible content and uses a scrollable
body on constrained screens. The live battery panel in the reported state
went from 326 to 236 logical px high. Its inactive preset rail was removed
from that state and the limit toggle remains accessible.

The isolated Qt suite passed 135 tests and the surface matrix passed 26.
The private Wayland scale diagnostic covered 1, 1.25, 1.5 and 2 and a
rotated output. It used the documented bounded launcher-height assertion
in a temporary copy. The guarded deployment and rollback passed on a
disposable installation. All six installed files match their reviewed
versions. The live shell logged a successful reload and all three updated
panels opened and closed.

The previous shell is retained at
`/usr/local/share/myarchlinux/panel-refinements-backups/shortcut-window-p88q2je8`.
Restore it after checking for subsequent changes with
`sudo python tools/deploy-panel-refinements.py --rollback /usr/local/share/myarchlinux/panel-refinements-backups/shortcut-window-p88q2je8`.
Verify the live shell reload and panel behavior separately.

# Previous round — Rounded corner consistency

- **Round** `rounded-corner-consistency`
- **Comparison base** `7a2a1ac` on local main.
- **Status** Bar corner and control fixes installed and reloaded.
- **Next action** Continue from the installed Rounded baseline and record any further physical feedback.

> Precisamos refinar as bordas rounded no sistema de forma geral. Faça uma pesquisa geral do que precisa atualizar/melhorar e implemente.

> Verifique que na bar ainda tem algumas imperções na bar superior, além alguns botoões (on/off) ainda estão com o estilho sharp em algumas janelas.

The supplied Rounded screenshots show light pixels behind the outer bar corners
and a square radio switch. The live bar has an opaque layer background at
`7918dfb`, and the shared Wi-Fi and Bluetooth switch omits radius bindings.
Make the layer background transparent, align the bar's hover and selection
geometry with Rounded, and cover both parts of the radio switch and the
power menu's toggle actions. Keep Sharp geometry for those controls. Verify
the actual Wayland corner pixels and exercise both radio switches in Qt,
then deploy with guarded recovery under the local publication hold.

At the comparison base, the shell's explicit style controls panel frames and
shared controls, while the bar forces square corners and Hyprland decorations
keep their independently configured radius. Picker dropdowns place highlighted
rows only one pixel inside a rounded frame. Gallery images and focus outlines
fill square cards. The login screen is a separate full-screen experience and
toolkit-owned controls remain under their app's styles.

Keep 12 px on panels and application window decorations, 8 px on the straight
bar, and up to 6 px on controls. Inset dropdown rows and gallery artwork inside
the rounded frames. Apply existing explicit Sharp or Rounded choices to the
Hyprland radius at runtime, verify the result before saving new choices, and
restore the saved choice after configuration reloads. Preserve compositor
settings files and the inherited mode for users without a saved choice.
Use light, dark and compact Qt checks plus a private compositor to verify
switching, persistence, reloads and personal settings. Install with a guarded
backup under the existing authorization. Retain the current selection.

## Result and review

The follow-up made the live bar layer transparent. The photographed light
corners came from the host window background showing behind the bar frame.
Workspace and status highlights now follow the shared radius. The Wi-Fi
and Bluetooth switch track and thumb follow the chosen style, as do the power
menu buttons and profile controls. The radio controls retain their existing
backend, keyboard and pointer behavior.

The Qt suite passed 135 cases and the surface matrix passed 26, including
both switch radii in Sharp and Rounded across six themes and two widths.
A private Hyprland check passed the corner toggle and both reload paths.
The guarded deploy and rollback passed in a disposable installation. The
live bar reloaded in Rounded, all five installed targets matched the reviewed
files, and notification history was available. Samples from all four live
corners now matched nearby wallpaper tones. At the lower right, the sampled
corner changed from white (255 per channel) to 15 beside wallpaper at 18.

The previous shell is retained at
`/usr/local/share/myarchlinux/rounded-controls-backups/shortcut-window-cf46vchc`.
To restore that snapshot after checking for later changes, run
`sudo python tools/deploy-rounded-controls.py --rollback /usr/local/share/myarchlinux/rounded-controls-backups/shortcut-window-cf46vchc`
and verify the live shell reload.

### Initial Rounded rollout

The bar now uses an 8 px radius in Rounded. The existing 12 px panel frames
and 6 px controls are complemented by insets around dropdown rows and
gallery artwork inside their rounded frames. The existing Cantos row
synchronizes application windows with the selected style and reports a
failed update without saving it. The compositor's window-specific decoration
rules and app-owned widgets can still have their own corners. The greeter
retains its separate full-screen design. See the
[window design guide](hyprland/design.md) for the upstream geometry references
and configuration precedence.

The isolated Qt suite passed 135 cases. The surface matrix passed 26 cases
across six palettes, both corner styles and wide and compact layouts.
In private Hyprland, the shell initially followed a 4 px compositor radius,
then selected Sharp and Rounded through the menu and applied 0 and 12 px to
application-window decorations. It retained a 3 px compositor border and
rounding power of 3, and restored Rounded after compositor and shell reloads.
A private copy of the scale probe reached scales 1, 1.25, 1.5 and 2 and a
rotated output, with the previously documented launcher-height assertion
replaced by a bounded-size check in that copy. Both Hyprland module tests
passed. The guarded deploy and rollback passed in a disposable installation.
The live Quickshell logged a successful reload, all eight installed files
matched the reviewed source, the compositor reported no errors and
notification history remained available. The user's saved Sharp preference
remains active. The Rounded preset was verified in isolation.

The previous installation is retained at
`/usr/local/share/myarchlinux/rounded-corners-backups/shortcut-window-wfhr178c`.
After reviewing later changes, use:

```sh
sudo python tools/deploy-rounded-corners.py --rollback /usr/local/share/myarchlinux/rounded-corners-backups/shortcut-window-wfhr178c
hyprctl reload
```

Verify live shell reload separately. The compositor reload restores its
configured global radius when the previous shell no longer synchronizes it.

# Previous round — Menu motion and global animation preference

- **Round** `menu-motion-preference`
- **Comparison base** `9a1fd89` on local main; cached remote `b8840d2`.
- **Status** Right-click toggle installed and confirmed by the owner.
- **Next action** Continue the owner's next requested tray improvement; check item switching or the animation switch if specifically needed.

## Owner instruction and authorization

> bem melhor, agora famos fazer algumas melhorias:
>
> 1- Clicar bom o botão direito abre ou fecha o menu.

Asked whether the first right-click opens and the second closes the menu, the
owner answered **“Sim, funciona”**. This confirms the same-item physical
interaction; it does not independently establish physical item switching.

The owner confirmed the prior menu improvement. A right-click on an item with
an open or pending menu should close or cancel it; a click on a different
item should switch to that item's menu. Preserve keyboard and primary action
behavior, menu loading, animation and item removal. Verify the actual shell
handler, delayed opening and pointer routing in isolation, then deploy with a
guarded backup and verify the live session. Keep commits local under the
publication hold.

> sinto que precisamos melhorar as animações das janelas de nossa UI, a animação da lista de opções é tosca. Qual a melhor forma de fazer as novas animações?
>
> Penso que podemos colocar uma opção no para desativar as animações (quickshell e hyprland).

> pense e implemente as novas animações.

> as animações são lentas, exageradas e sem personalidades. Tem como fazer algo rápido e com cores? Não sei dizer, mas podemos deixar uma rastro bem rápido da cor do tema ativo.

> Apenas movimentos rápidos. Sem nada muito elaborado.

> Você aplicou? E as animações da janelas do system tray?

> Ainda não notei as animações do menu do system tray

The owner confirmed testing ZapFast and UpNote and still seeing the old
animation. The live namespace was `myarch-tray-app-menu`, the new rule was
enabled and compositor animations were enabled. With the owner's cooperation,
successive screenshots of the UpNote menu showed its physical height grow
from 300 to 423, 495 and 534 pixels over approximately 400 ms while its width
stayed 384 pixels. This is an observed size change, not a proven attribution
to any one app or protocol step. The surface currently maps before the
asynchronous menu entries settle. Stage entries for a short quiet interval,
with a strict maximum wait for empty or slow menus, then map once. Cancel a
pending opening if the item disappears, another panel or launcher opens, or
the app is activated. Preserve keyboard, pointer, submenu, timeout and global
animation-off behavior. Exercise delayed and changing entries, cancellation,
empty menus and a private real compositor before guarded deployment.

The current layer transition is only a short fade. Add a targeted Hyprland
layer rule for the MyArch tray drawer and app menu so they briefly scale from
94% to full size, while retaining the existing short fade and shared off
switch. Leave unrelated layer surfaces and personal overrides alone; expose a
rule handle for an override. Verify the rendered motion and off state in a
private compositor, retain a guarded system-module backup, then deploy and
verify the live session. Physical acceptance remains open. The installed
Hyprland v0.57.2 layer animation controller parses a percentage from `popin`
styles and applies it to layer geometry (source
`src/desktop/view/animationControllers/LayerSurfaceAnimationController.cpp`,
tag `v0.57.2`, inspected 2026-12-19).

The earlier change shortened the menu contents but left the compositor's
140 ms layer opening and closing fades unchanged. The owner now asks about the
tray windows themselves. Hyprland exposes animation duration per layer
animation class, not per individual namespace. Reduce the shared layer fade
to 90 ms on opening and 80 ms on closing, retaining the established fade
style and curve. This also affects other Wayland layer surfaces, including
third-party layers. Preserve personal overrides and the shared animation-off
preference; do not alter application-window or workspace timing. Verify the
effective animation table, panel lifecycle, reload and off switch in a private
compositor, then preserve and deploy the reviewed system module with guarded
recovery. Physical review remains necessary.

The installed, trail-free menu already follows this direction. On 2026-12-19,
the installed menu and shell matched the checkout and the running shell
responded to notification IPC. The physical animation-switch check remains
open; the choice of direction is not a separate physical acceptance test.

After the stronger trail was installed, the owner answered **“Sim, aparece.
Mas ficou ridiculo.”** Remove the rejected accent overlay promptly while
retaining the short list and height transitions. Check theme, input, disabled
motion, the live session and guarded recovery; discuss any further visual
direction separately rather than leaving the rejected effect installed.

After deployment, the owner answered **“Não notei diferença.”** and confirmed
the tested surface is the application icon's right-click menu. Inspect the
real surface timing and opacity in an isolated compositor before adjusting the
effect. The compositor's existing layer fade and asynchronous entry loading
could mask the shorter QML trail; these are hypotheses, not verified causes.
Preserve the shared off switch, input behavior, theme colors and personal
configuration, and verify recovery before deployment.

In a private nested compositor with a synthetic two-entry menu, the first
sample at about 55 ms already showed trail progress 0.76; the current opacity
formula had reduced the maximum 25% accent overlay to about 6% by then. The
sampled layer alpha was 1, so this observation does not establish that
compositor fading was the cause. Refine the trail to remain visibly colored
for a few frames while retaining a short total duration and restrained travel;
verify the rendered effect and the disabled state before installation.

The owner subsequently answered **“O menu ainda precisa melhorar”** when
asked about the installed app menu and animation switch. The specific visual
symptom and switch behavior have been requested. Source inspection shows that
the menu surface can open before application-provided entries arrive, then
resize; this is a hypothesis until compared with the owner's observation.
The owner clarified that speed and character are the concern, and requested a
brief trail using the active theme color. Shorten the menu's internal and
resize motion, add a restrained, non-interactive accent trail for opening and
submenu transitions, preserve immediate input and the animation-off option,
and keep the existing compositor configuration and personal overrides intact.
Check theme changes, interruption, keyboard and pointer input, disabled motion,
and recovery in isolation before deploying the reviewed follow-up. The
separate asynchronous sizing hypothesis remains unconfirmed.

The owner authorized implementation and previously authorized live
deployment. Keep commits local under the existing publication hold.

## Plan

Refine the application tray menu's opening and submenu handoff with short,
coordinated motion, preserving responsiveness, focus, menu actions and a
stable surface. Add a persisted Appearance preference that controls the
project's Quickshell animations and Hyprland's animation enable switch,
without rewriting personal compositor modules or changing unrelated effects.
Handle compositor failures and configuration reloads explicitly. Verify
animated and disabled paths, menu lifecycle, theme and compact geometry,
settings persistence and Hyprland integration in isolation. Preserve the
installed snapshot, deploy only reviewed files and verify the live bar and
recovery. Report any uncovered animation class or external-app limitation.

## Result, verification and recovery

The menu handler now closes an open menu or cancels a pending opening when
the same item is requested again. Requesting a different item still switches
to its menu. The prior menu-motion and loading behavior remains in place; the
owner described that result as “bem melhor.”

The isolated Qt suite passed 135 cases and the surface matrix passed 26. A
private Wayland compositor with two synthetic tray items and a virtual
pointer verified right-click open, same-item close, reopen, switching to the
other item and closing it through the actual bar. Direct handler checks covered
a second request while loading, a nested submenu, and switching while pending
and while visible. Guarded deployment and rollback passed in an isolated copy.
The installed shell matches the reviewed source; Quickshell logged a successful
reload and the bar and notification history remained available. The owner
confirmed opening and closing the same real app menu by right-click; physical
item switching remains unverified.

The previous shell is retained at
`/usr/local/share/myarchlinux/tray-menu-toggle-backups/shortcut-window-i_9xcsk8`.
After checking for subsequent changes, restore it with:

```sh
sudo python tools/deploy-tray-menu-toggle.py --rollback /usr/local/share/myarchlinux/tray-menu-toggle-backups/shortcut-window-i_9xcsk8
```

The guarded helper retains the displaced shell and refuses unexpected
changes. Verify live reload and service state separately.

### Earlier tray menu motion

The tray drawer and app menu now use a targeted compositor scale from 94%
to full size on opening and the reverse on close, alongside the existing
90/80 ms layer timing. The app menu also waits for its supplied entries to
remain unchanged for 60 ms before mapping, up to a 240 ms maximum for slow or
empty menus. Switching panels, opening the launcher, activating an app or
removing the item cancels a pending opening. The global animation switch still
disables the scale; the existing layer fade and personal overrides remain.

The Qt suite passed 134 cases and its surface matrix passed 26. The focused
gate tests covered delayed and continuously changing data, timeout, cancellation
and restart; the menu suite covered keyboard, pointer, themes and disabled
motion. In a private compositor, synthetic entries arriving over 200 ms were
settled before mapping, another panel cancelled a pending opening, and an empty
menu opened at the deadline. A separate private compositor capture, slowed only
for inspection, showed the scaled tray-menu frame compared with a disabled
rule, and the globally disabled state appeared at full size. Personal rule
override, the two Hyprland module tests, four controller tests, and guarded
deployment and rollback in isolated copies passed. The actual installed files
matched the reviewed source; the compositor reported the named rule enabled
and the shell reported a successful reload with notification history available.
The physical effect remains for owner review.

Previous installations are retained at
`/usr/local/share/myarchlinux/tray-layer-motion-backups/tray-layer-motion-erh9dyxq`
and
`/usr/local/share/myarchlinux/stable-tray-menu-backups/shortcut-window-k_n31j40`.
After checking for subsequent changes, the corresponding guarded recovery is:

```sh
sudo python tools/deploy-stable-tray-menu.py --rollback /usr/local/share/myarchlinux/stable-tray-menu-backups/shortcut-window-k_n31j40
sudo python tools/deploy-tray-layer-motion.py --rollback /usr/local/share/myarchlinux/tray-layer-motion-backups/tray-layer-motion-erh9dyxq
hyprctl reload
```

Check that the shell reloads and that compositor configuration errors,
notification and recording state, and the saved animation preference remain
correct. The guarded helpers retain displaced data and refuse unexpected
changes.

### Faster shared layer fades

The compositor now fades layer surfaces in over 90 ms and out over 80 ms,
instead of 140 ms for both. This includes the tray, its application menus,
Wi-Fi, Bluetooth, volume, monitor and notification panels. Because Hyprland
shares these animation classes, other layer surfaces, including third-party
ones, also receive the shorter fades; ordinary application-window and
workspace timings are unchanged. Personal animation modules retain their
normal precedence, and the existing Appearance switch still controls the
compositor animation enable flag.

A private nested compositor loaded the actual system module, checked the
effective animation table, opened and closed six status panels, exercised
the compositor off/on control, and verified a personal duration and disabled
override after reload. Four controller tests and the two Hyprland-module tests
passed. Guarded single-file deployment, restoration and unexpected-change
rejection passed in an isolated directory. The installed module matches the
reviewed source. The running compositor automatically reloaded it without
configuration errors; its animation table reported the expected 0.9/0.8
speeds, with application-window and workspace timings unchanged. The bar,
notification history and recording status remained available. Physical review
of the result and of the Appearance switch remains open.

The previous module is retained at
`/usr/local/share/myarchlinux/layer-motion-backups/layer-motion-yv8rjlq3`.
After checking for subsequent changes, restore it and reload Hyprland:

```sh
sudo python tools/deploy-layer-motion.py --rollback /usr/local/share/myarchlinux/layer-motion-backups/layer-motion-yv8rjlq3
hyprctl reload
```

The helper refuses unexpected target or backup content and retains the
snapshot. After reload, check `hyprctl configerrors`, the animation table and
the saved animation preference.

### Removed accent trail

The owner rejected the visible trail. It has been removed; the 85 ms list and
90 ms height transitions and the shared animation switch remain. The targeted
13-case menu suite passed, covering interruption, disabled motion, keyboard
and pointer actions and six themes. An isolated deployment and rollback
preserved all files. The installed file matches the reviewed source. The
exchange did not trigger the file watcher, so with no active recording or
notifications the shell was restarted through Hyprland. The bar returned,
notification history remained at 16 and recording stayed idle.

The immediately preceding snapshot is retained at
`/usr/local/share/myarchlinux/remove-menu-trail-backups/shortcut-window-6qhgaqpl`.
It contains the rejected effect. If recovery is required, review subsequent
changes and run `sudo python tools/deploy-remove-menu-trail.py --rollback`
with that snapshot path. The guarded helper preserves the displaced shell;
verify the live reload and service state separately.

### Rejected visible trail

After the owner could not see the first trail, the gradient was widened and
its intensity held for part of a 120 ms linear movement before fading. List
movement remains 85 ms and height adjustment 90 ms. A synthetic two-entry
menu in a private compositor produced a visible accent trail in a captured
frame; the targeted 13-case Qt menu suite passed, including theme changes,
direction, interruption and disabled motion. This is rendering evidence, not
physical acceptance. The installed file matches the reviewed source and an
isolated deployment and rollback preserved all files.

The second atomic exchange did not trigger the live file watcher. With no
active notification or recording, the shell was restarted through the normal
Hyprland launch path. The bar returned, notification history remained at 16,
recording remained idle and Hyprland animations remained enabled. The previous
version is retained at
`/usr/local/share/myarchlinux/visible-menu-trail-backups/shortcut-window-k9xng2yg`.
After reviewing subsequent changes, restore it with:

```sh
sudo python tools/deploy-visible-menu-trail.py --rollback /usr/local/share/myarchlinux/visible-menu-trail-backups/shortcut-window-k9xng2yg
```

The guarded rollback preserves the displaced shell; verify live reload and
services separately, restarting via the normal session path only after
checking recording and notifications.

### Initial accent follow-up

The follow-up shortens list and submenu movement to 85 ms and height changes
to 90 ms. A non-interactive translucent gradient briefly trails from the
corresponding edge using the current theme's accent; it reverses on return
and disappears immediately when animations are disabled. The existing
Hyprland layer fade is unchanged. The owner did not notice this first version.

The focused menu tests covered direction, interruption, disabled motion,
keyboard and pointer actions, and live accent changes. The complete isolated
straight-bar Qt suite passed 129 cases and its surface matrix passed 26;
four compositor-control tests and a private Hyprland preference and reload
probe also passed. Isolated deployment and guarded rollback preserved all
files. Installed target hashes match the reviewed files; Quickshell logged a
successful reload, the bar and notification history remained available, and
the compositor switch remained enabled. No physical visual acceptance is
claimed.

The preceding version is retained at
`/usr/local/share/myarchlinux/accent-menu-motion-backups/shortcut-window-g0yvch26`.
To restore it after reviewing subsequent changes:

```sh
sudo python tools/deploy-accent-menu-motion.py --rollback /usr/local/share/myarchlinux/accent-menu-motion-backups/shortcut-window-g0yvch26
```

The helper verifies the target hashes and unrelated snapshot content and
preserves the displaced shell. Verify the live reload and services separately.

### Earlier implementation

The application menu now eases its list into place and moves it in the
appropriate direction for nested menus, with a short height adjustment and
theme-aware hover feedback. Hyprland owns the layer fade. Appearance includes
an animation control for project-owned QML transitions and Hyprland's global
animation switch. An explicit choice persists and is reapplied on compositor
reload; before the first choice the shell follows the compositor. It does not
rewrite personal modules, and reports a compositor error without saving a
failed choice. Video wallpaper playback, the greeter, third-party application
animations and functional hover timing are outside this switch.

The isolated Qt suite passed 129 cases and the surface matrix passed 26;
after a small menu-loading change the focused menu suite passed 13 cases.
Four Python controller tests and the video-wallpaper fixture passed. A private nested Hyprland verified the
initial compositor state, both choices, persistence, shell reload and
reapplication after a compositor reload. No live compositor setting was
changed by those tests. The deployment and guarded rollback preserved all
files in an isolated copy. The actual installed targets matched the reviewed
hashes; Quickshell logged a successful reload, the bar remained mapped,
Hyprland animations remained enabled and notification history remained
available. A live notification appeared after the reload. The owner reported
that the menu still needs improvement; the specific symptom and physical
toggle result are pending.

The previous shell is retained at
`/usr/local/share/myarchlinux/menu-motion-backups/shortcut-window-jzbswn3e`.
To recover, compare the installation and snapshot, then run:

```sh
sudo python tools/deploy-menu-motion.py --rollback /usr/local/share/myarchlinux/menu-motion-backups/shortcut-window-jzbswn3e
```

The helper refuses unexpected target or unrelated changes and preserves the
displaced shell. Verify live reload and service state separately. A saved
animation preference in `~/.config/myarchlinux/desktop.ini` is not removed by
shell rollback; preserve other settings if changing it later. The unmodified
launcher scale-2 assertion remains a separate known test issue.

# Previous round — Tray app names and themed menus

- **Round** `tray-names-themed-menus`
- **Comparison base** `8a7cb50` on local main; cached remote `b8840d2`.
- **Status** Installed and live reload verified; owner review of the real app pending.
- **Next action** Confirm the UpNote name, theme and menu actions at the physical seat; address any observed issue.

## Owner instruction and authorization

> Melhore o texto dos íocnes, como podemos fazer o sistema escolher o melhor nome para cada?
> Além o menu de opções precisa de um toque de design do sistema.

The owner supplied screenshots of an internal-looking tray identifier and
the native white menu. Existing authorization includes live deployment.
Keep commits local under the publication hold; do not record credentials.

## Plan

Inspect StatusNotifier metadata, desktop application discovery and Quickshell
menu APIs. Choose human-readable names with deterministic matching and safe
fallbacks, without confusing similarly named apps or exposing private data.
Present app-provided menu actions in a MyArch-themed surface, preserving
enabled states, separators, toggles, submenus, lifecycle and native action
dispatch. Test fixtures, private D-Bus and Wayland, compact geometry, focus,
item removal and both light and dark palettes. Compare installed files,
preserve recovery, deploy the reviewed change and verify the live session.

## Result and review

The tooltip and tray drawer use a shared name resolver. It prefers a readable
item title; otherwise it removes known generated tray suffixes and looks for
an exact, unambiguous match in the launcher's existing XDG desktop catalog.
If that is unavailable or ambiguous, a cleaned identifier is displayed.
UpNote's observed empty title and generated ID resolve to `UpNote` from its
desktop entry. An isolated private catalog and StatusNotifier fixture produced
the same tooltip end to end. The resolver does not inspect app content or
perform fuzzy prefix matching.

The new menu uses MyArch frame, text, selection and corner roles with the
application's [QsMenuOpener](https://quickshell.org/docs/v0.3.2/types/Quickshell/QsMenuOpener/)
and [QsMenuEntry](https://quickshell.org/docs/v0.3.2/types/Quickshell/QsMenuEntry/)
data. It preserves native action dispatch, separators, enabled state,
checkboxes, radio buttons and nested submenus. The inline icon and the older
drawer both use it. The exposed entry API does not provide shortcut labels;
do not claim full native-menu feature parity.

`python -m unittest discover -s tests -v` passed 188 tests in 205.261 seconds,
with three external Minflair skips; 125 Qt cases passed. A subsequent fix to
Escape for the root menu passed the focused menu suite (12 cases), the
straight-bar preview and matrix tests, and a private Wayland keyboard test.
The full suite was not rerun after that one-line behavior fix. A private
StatusNotifier and dbusmenu fixture exercised primary activation, a clicked
menu action, two nested submenu levels, disabled, checkbox, radio and
separator entries, owner removal, drawer entry and Escape. The fixture
window was reviewed in software-rendered dark theme; six theme roles were
checked offscreen. An extended private scale diagnostic included the new
empty menu in 19 surfaces across scales 1, 1.25, 1.5 and 2 and rotated output;
it retained the previously documented relaxed launcher-height assertion.

`tools/deploy-themed-tray.py` verified six changed files and two companion
hashes, preserved a snapshot and exchanged the shell directory. Isolated
deployment, complete non-target comparison and rollback passed. The previous
shell is retained at
`/usr/local/share/myarchlinux/themed-tray-backups/shortcut-window-lccne06s`.
The actual Quickshell process reported `Reloading configuration` and
`Configuration Loaded` after exchange; all six installed hashes match the
reviewed source. The bar remained mapped, the theme and notification IPC
reported no error, five history entries remained, and two tray items were
registered. No real app menu action was invoked by the automated checks.

To recover, first compare the current installation and snapshot, then run:

```sh
sudo python tools/deploy-themed-tray.py --rollback /usr/local/share/myarchlinux/themed-tray-backups/shortcut-window-lccne06s
```

The helper refuses unexpected target or unrelated snapshot changes and keeps
the displaced shell. Verify the live reload separately; if it does not occur,
preserve notification and recording state before using the normal Hyprland
launch path documented in the preceding round.

# Previous round — Refine inline tray appearance and motion

- **Round** `inline-tray-motion-refinement`
- **Comparison base** `cb34fbd` on local main; cached remote `b8840d2`.
- **Status** Installed and running; owner review of the physical motion pending.
- **Next action** Review the physical motion and address any owner feedback; correct the separate launcher scale-test assumption in a later bounded round.

## Owner instruction and authorization

> melhore a animação e os design geral de tudo.

In the immediate tray context, refine the inline tray's overall design and
motion. Preserve the owner's accepted hover, app activation and context-menu
behavior and the existing drawer. The owner previously authorized deployment.
Keep commits local.

## Plan

Use the shell and motion guides to refine expansion, collapse, arrow, icons
and hover, focus and menu states. Keep transitions short, restrained and
responsive, retain icon identity and native menus, and respect the selected
palette and corners. Exercise timing, pointer handoff, geometry, keyboard,
menu and removal in isolation, including private Wayland as appropriate.
Compare the installed file with the reviewed base, preserve a snapshot,
deploy the minimal reviewed change and verify the live bar and recovery.

## Result, verification and recovery

The tray now expands and collapses over 180 ms with an eased width change,
fades its icon strip, rotates the disclosure arrow and uses subtle themed
hover, press and open-menu feedback. The current app icon retains its own
colors. The existing activation, context-menu and drawer paths are retained.
An isolated fixture exercised expansion reversal, menu ownership, geometry,
scrolling and pointer and keyboard interactions. A private Labwc and D-Bus
fixture received a primary activation and opened its native menu after the
change. The icon theme in that private environment lacked the fixture icon.

`python -m unittest discover -s tests -v` passed 188 tests in 198.177 seconds,
with three external Minflair skips; the straight-bar suite had 113 Qt passes.
The private scale probe checked 18 panels and the launcher at scales 1, 1.25
and 1.5, but its scale-2 launcher fixed-height assertion failed. An isolated
`2e23a1d` baseline produced the identical failure: at 960×540 the launcher
was 512×472. A diagnostic copy relaxing only that equality to permit a
shorter, bounded launcher completed scales 1, 1.25, 1.5 and 2 and the
rotated-output check. It does not turn the original test into a pass.

The installed `InlineTray.qml` matches the reviewed SHA-256. The old shell
snapshot is `/usr/local/share/myarchlinux/inline-tray-motion-backups/shortcut-window-ksfohn4l`.
The atomic exchange did not trigger a confirmed second Quickshell reload;
touching and rewriting the same byte on the watched snapshot did not change
that. A SIGUSR1 experiment terminated a disposable Quickshell process, so it
was not sent to the live instance. With zero active notifications and five
stored history entries, the old shell was stopped. A detached direct launch
did not persist, so a transient user service restored the bar; that service
was stopped and the normal Hyprland Lua `hl.exec_cmd` launch restored the
usual compositor parent. A legacy dispatch attempt failed before the Lua
launch. The final shell started successfully, the 1516×34 bar and existing
tray item were present, theme IPC had no error and all five history entries
were restored. Physical appearance and interaction need owner review.

The deployment helper is `tools/deploy-tray-motion.py`. To restore, compare
the current installation and snapshot, then run:

```sh
sudo python tools/deploy-tray-motion.py --rollback /usr/local/share/myarchlinux/inline-tray-motion-backups/shortcut-window-ksfohn4l
```

It rejects changed target or other snapshot files and retains the displaced
shell. Automatic reload after an exchange must be verified separately; use
the normal compositor launch path and preserve notification state if restart
is required. Deployment and rollback safeguards passed with disposable files.

# Previous round — Install inline system tray

- **Round** `inline-system-tray-integration`
- **Comparison base** `0077456` on local main; cached remote `b8840d2`.
- **Status** Installed; owner confirmed hover and both mouse buttons with a real tray application.
- **Next action** Resume other outstanding physical device checks or the owner's next requested task.

## Owner instruction and authorization

> implemente no sistema, não precisamos de prévia.

> Melhore o máximo que puder.

The owner authorized administrator access; the credential is deliberately not
recorded in the repository.

When asked whether hover and the left and right mouse buttons worked on a real
tray application, the owner replied:

> sim

The previous round records the agreed hover, activation and context-menu
behavior. Keep commits local under the existing publication hold.

## Plan

Connect the inline tray to the existing StatusNotifier model and native menu
anchor, preserve application-provided actions and handle missing, replaced and
duplicate items. Bound the expanded area against neighboring bar content and
retain a usable keyboard path. Test fixture interaction, native menu handoff,
geometry and shell startup in isolation. Compare installed files before
deployment, preserve originals, install only reviewed files, reload and verify
the active bar; record recovery and physical checks. If root authentication is
unavailable, preserve the completed changes and exact deployment procedure.

## Result and verification

The live shell source now connects the inline component to the existing
StatusNotifier inventory. Left activation invokes the item's primary action;
right-click or a menu-only item uses an anchored native menu. The arrow also
retains the existing click-to-open drawer, which supplies keyboard access
because the live bar itself does not take keyboard focus. The expanded width
is bounded against neighboring controls. Removed menu owners close their menu.

The isolated Qt fixture checks compact and regular bar geometry, pointer
handoff, primary and context actions, scrolling, selection and empty states.
The full `python -m unittest discover -s tests -v` run passed 188 tests in
202.503 seconds, with three external Minflair skips; the straight-bar Qt suite
reported 112 passes. A private nested Hyprland output-retirement test passed.
On a private D-Bus and headless Labwc 0.20.3, a generated StatusNotifier item
received one `Activate` for left click and its dbusmenu received `AboutToShow`,
`GetLayout` and `opened` for right click. A separate menu-only fixture opened
its menu on left click without an `Activate`. The fixture icon was unavailable
in the isolated icon theme; real application icons and physical interaction
remain to be checked. No live application action was invoked for this test.

The installed `TopBar.qml` and `shell.qml` initially matched the `0077456`
baseline; `InlineTray.qml` was absent. An isolated deployment and rollback
verified snapshot exchange, unchanged unrelated files and rejection of
installed-file drift. The owner later authorized administrator access.
The reviewed files were already installed when the deployment was retried;
the repeat correctly rejected the changed baseline without modifying it.
The installed hashes match the reviewed source. The prior shell is preserved
at `/usr/local/share/myarchlinux/inline-tray-backups/shortcut-window-rjv2hsx9/straight-bar`;
its original files were hash-verified and it has no `InlineTray.qml`.
The running Quickshell log reports a successful configuration reload. The
bar remained mapped, theme IPC responded without an error and the existing
StatusNotifier watcher reported a registered application. These observations
were followed by the owner's confirmation that hover and both mouse buttons
work with a real tray application. Other applications and multi-output usage
remain outside that confirmation.

Another private D-Bus and headless Wayland run removed the synthetic owner
while its menu was open; an inspected screen capture showed the menu and item
gone and the bar still mapped, with no QML errors in the captured shell log.

The reviewed deployment command was:

```sh
sudo python tools/deploy-inline-tray.py
```

The command checks reviewed SHA-256 values, snapshots the installed shell,
atomically exchanges directories and reports the backup directory. It
refuses unexpected installed or source content. For recovery, compare any
later changes first, then run `sudo python tools/rollback-inline-tray.py
BACKUP_DIRECTORY` with the exact path printed by the deployment. The guarded
rollback checks both snapshots, swaps them and retains the replaced version.
Never record credentials in the repository.

# Previous round — Inline system tray design

- **Round** `inline-system-tray-design`
- **Comparison base** `28333ba` on local main; cached remote `b8840d2`.
- **Status** Superseded by the owner's request for direct system integration.
- **Next action** Continue from the integration round above.

## Owner instruction and authorization

> ache no repositório o "guia" de criação do design e temas do sistema, com eles vamos refazer o design do system tray para apps em segundo plano.
>
> Mas antes vamos definie como que vai funcionar.

> vamos fazer assim:
> Reformule a seta da bar atual, ao passar o mouse em cima ela expande e mostra is ícones.
> botão direito abre o menu do aplicativo, e botão esquerdo leva ao aplicativo.

> Concordo

The owner agreed that an item providing only a menu opens that menu on left
activation. Preserve the existing publication hold: keep commits local.

## Plan

Apply the design guide and tray evidence to a bounded inline tray preview.
Show fixture icons on hover and keyboard focus, retain the expanded area over
the icons and an open menu, and preserve identity as items update. Primary
activation requests the app action or the menu for menu-only items; context
activation requests the app's own menu. Account for empty and unavailable
states, keyboard access and constrained bar width. Verify fixture interactions,
geometry and the existing tray interfaces with isolated Qt tests. Record
behavior and limits before any live deployment; do not publish remotely.

## Result and review

The [inline tray candidate](../visual/straight-bar/status-icons.md#inline-tray-design-candidate)
is a separate Qt preview with inert app actions and a simulated menu. It
expands to the left while retaining the arrow's position, supports pointer,
keyboard and bounded-width scrolling, and switches between six theme
variants. The test checks pointer handoff, primary and context actions,
menu-only items, menu retention, empty state, keyboard traversal and selection
after reordered fixtures. An offscreen dark-theme capture was inspected.

`python -m unittest discover -s tests -v` passed 188 tests in 202.426 seconds,
with three external Minflair skips. Its isolated straight-bar Qt suite reported
110 passes and no failures. The preview also opened in an offscreen smoke
test. The candidate is not wired into the real bar or native tray; no live
deployment or claim of real-application compatibility. Real menu anchoring,
compositor pointer handoff, collision-free narrow-bar placement and physical
review require a later integration round. The owner can run the command in
the linked guide and review the proposed appearance and interactions.

# Previous round — ThinkPad wallpaper and brightness repair

- **Round** `thinkpad-wallpaper-brightness`
- **Comparison base** `de4890b` on local main; cached remote `b8840d2`.
- **Status** Owner confirmed wallpapers appear and brightness works with Fn after Fn Lock.
- **Plan checkpoint** `57362c9`; keep delivery local.
- **Next action** Resume the remaining physical device checks, including audio and capture.

## Owner instruction and authorization

> as binds funcionam, mas os temas estão incompletos e o as binds de brilho da tela não funcionam.

> faltam os wallpapers dos temas.

> arrume o que puder, se não tiver os repositórios dos temas originais pesquise.

> a tecla sozinha muda o brilho, mas prefiro com fn pressionado.

> agora aparecem os wallpapers

> está funcionando.

> Manter os commits locais por enquanto

## Plan

Inspect the existing installed theme catalog, pinned upstream assets, artwork
rights and wallpaper enumeration before restoring missing files. Preserve
personal files and retain the local-only boundary for separately qualified
artwork. Diagnose the physical brightness bindings, helper and permissions;
use reversible changes and retain recovery. Validate the affected paths and
report what still requires physical acceptance. Record the owner's shortcut
feedback. Keep the plan and delivery local under the existing publication hold.

## Findings and review

The owner reported that the previously requested shortcut checks work, but
the screen brightness keys do not and theme wallpapers are missing. All six
documented upstream theme repositories were cloned into temporary storage.
Their HEADs matched the pinned commits. Each contained three backgrounds,
and all 18 installed images matched their respective upstream SHA-256 hashes.
The installed catalog resolves each background directory, including the two
local-only collections. This does not establish what the owner sees in the
live picker or exclude missing desired personal artwork. An isolated Qt
check exercises the three Veredas light directory entries and clearing the
directory; no wallpaper was imported or removed. The owner later reported
that wallpapers now appear. The reason for the earlier report remains unknown.

Hyprland reports both display-brightness bindings. The installed helper and
shell IPC changed the requested `amdgpu_bl1` brightness in the active
session; the original raw value 32768 was restored. A root-only sysfs mode
did not prevent `brightnessctl` from writing through its available backend.
These checks do not verify physical key events or perceived screen output.
The owner subsequently confirmed that the brightness key alone changes the
screen brightness, preferred the action with Fn held, and confirmed it works
after testing Fn+Esc. Fn Lock also changes the other function-row keys. No
binding or service configuration was changed.

## Validation

`python -m unittest discover -s tests -v` ran 188 tests, with three skips
and one failure: the straight-bar preview exceeded its 30-second deadline.
The new directory-wallpaper check passed before the timeout. A separate
isolated run with the same environment and a 75-second limit completed all
105 Qt cases in 38.965 seconds with no failures. The preview runner deadline
is increased to 55 seconds for this measured environment; the matrix still
uses the same limit. After that change,
`python -m unittest discover -s tests -p test_straight_bar_preview.py -v`
passed both preview and matrix tests in 43.683 seconds. The prior full-suite
result is not retroactively a pass. `git diff --check` passed.

# Previous round — ThinkPad keyring and storage readiness

- **Round** `thinkpad-security-readiness`
- **Comparison base** Local main `ce535e4`. Remote main `b8840d2`.
- **Status** Fresh login and automatic unlock verified on the ThinkPad.
- **Local plan** `5f91f46`. Publication remains on hold.
- **Delivery** Readiness `08d222b`, deployment plan `7cf8e16`, installation `b545af6` and the local commit recording the reboot.
- **Next action** Resume physical device checks with Super+Shift+F and Super+Shift+M. Keep the cross-session synthetic item test and storage recovery rehearsal separate.

## Owner instruction and scope

> a criptografia e keyring já estão implementados?

> deixei em downloads o qye será necessário

> Configurar o GNOME Keyring no login e preparar o plano do LUKS2 sem modificar o disco

> reiniciei.

> Manter os commits locais por enquanto

## Plan

Check both archives and review the supplied lab code. Use only disposable
test data and compare results with the supplied JSON. Check the actual
provider, login policy, recovery console, storage and boot prerequisites.
Validate the candidate greetd configuration against the installed settings
in staging. Record recovery and the separate LUKS2 requirements. Confirm
the intended login scope with the owner before changing PAM. No access to
stored credentials, real disk operations, service restart or publication.

## Authorized deployment

Follow the [preflight and rollback](../audits/2026-12-16-thinkpad-security-readiness.md#login-preflight-and-rollback).
Install the reviewed Arch provider and GCR, then the separate optional
PAM service and the tested service selection. Keep the greeter and
console on their stock paths. Validate files, inclusion order, socket
and rescue path. Avoid restarting the active session or creating a
collection outside a fresh password login. Leave disk encryption at the
planning stage and keep all commits local.

## Result and review

The [ThinkPad readiness report](../audits/2026-12-16-thinkpad-security-readiness.md)
records both ZIP reviews, the five LUKS2 and four keyring matches and
the staged TOML comparison. The initial review was read-only on the host.
The console service is available. Physical backup recovery
still needs validation. The prior VM results do not validate
this Btrfs installation. Remote main was read at `b8840d2`. No push.

The [authorized deployment](../audits/2026-12-16-thinkpad-security-readiness.md#authorized-thinkpad-deployment)
installed GNOME Keyring and GCR, the optional PAM service and its greetd
selection after preserving the original files. The installed daemon passed
the four isolated cases. The libpam load check confirmed scope, the two
greeter cases passed both offscreen and with Cage, and package checks
passed. The running session was preserved. The new login policy takes
effect on a fresh greetd start. Disk encryption remains a plan only.

At `b545af6` the [post-reboot check](../audits/2026-12-16-thinkpad-security-readiness.md#first-physical-login)
confirmed the dedicated PAM session, the successful login unlock event,
GNOME Keyring ownership and the unlocked Login default with activation
disabled for the queries. No stored items were read or written. The
live bar passed preflight and both service managers reported no failures.

# Previous round — Complete the ThinkPad migration repairs

- **Round** `thinkpad-migration-repairs`
- **Comparison base** `b3e7da0`. Remote main remains at `b8840d2`.
- **Local plan** `c08beb0` under the publication hold.
- **Status** Host repairs verified locally. Physical acceptance remains open.
- **Delivery** Inventory `bb7c49b` and the local commit recording this review.
- **Next action** Confirm the physical Super+Shift+F and Super+Shift+M shortcuts with the owner, then check pointer input, audio and capture in the installed session.

## Owner instruction and authorization

> arrume tudo, você tem permissão para fazer tudo.

For Super+Shift+M the owner selected

> Spotifast (aur)

> Manter os commits locais por enquanto

## Plan

Repair the [migration audit](../audits/2026-12-16-thinkpad-migration-audit.md)
findings. Review and install the missing desktop, capture, playback and
Flatpak requirements. Recover Omasnap, Omaview, Colloid and per-user
artwork from reviewed sources with their license boundaries. Restore
terminal, browser and file manager integration, repository Git identity,
the pinned Quickshell MCP and project LazyVim setup. Resolve the music
role with the owner or use a reversible local player default. Investigate
and fix the isolated Island regressions without changing the active bar.

Preserve originals and working configuration before changes. Avoid
unrelated upgrades, live screen recording, credential changes, session
interruption and remote publication. Validate package files, role and
helper resolution, isolated launches, themes, development tools and the
test suite. Record remaining physical checks and recovery. Restore only
changed configuration from its private backup if a trial fails. Review
package consumers before any rollback. Keep the previous login path.

The audit reproduced gaps despite an empty package difference report.
Add separate optional groups for the repaired capture, desktop, package
management, editor and lab dependencies. Keep alternative providers and
role selection under manual review. Test partial and complete inventories
without touching the live desktop.

## Result, review and recovery

The [repair record](../audits/2026-12-16-thinkpad-migration-repairs.md)
covers the local packages, user configuration, consent boundaries and
rollback. The owner selected Spotifast in the follow-up recorded in
`d0c5926`. Explicit Nautilus launches corrected an activation that could
exit successfully without opening a window. The private session verified
two windows, the music and image roles, color selection and PNG capture.
The Radeon Vulkan driver cleared an encoder probe error. The live bar
passed preflight and reported nine applied theme adapters.

The complete private run had 185 passes and three external Minflair skips.
All four Qt suites passed. The package checker now detects optional gaps
with a synthetic test. Reviewed its output against the host and checked
role resolution separately. The full editor and MCP probes passed. Keep
Spotify account consent with the owner and recheck Flatpak export paths
on next login. Review the viewer's locale-sensitive assertions separately.
Remote main was read at `b8840d2`. No push was attempted.

# Previous round — ThinkPad migration audit

- **Round** `thinkpad-migration-audit`
- **Comparison base** `7c7be2c` on local main. Remote main `b8840d2`.
- **Local plan** `924f5ba` under the owner's publication hold.
- **Status** Read-only audit complete. Repairs proposed.
- **Delivery** The local commit recording this audit.
- **Next action** Prepare a bounded repair for the files shortcut, playback keys and capture prerequisites. Review Omasnap separately and retain the physical acceptance queue.

## Owner instruction and authorization

> verifique o mais pode estar quebrado

> Manter os commits locais por enquanto

## Plan

Audit the migrated notebook read-only. Check the installed session against
Git, services, packages, effective shortcut targets, integration dependencies
and development tools. Exercise repository tests with private state.
Distinguish reproduced failures, missing prerequisites, optional differences
and physical checks. Record evidence and prioritized next steps. Do not
install, change settings, trigger hardware actions or publish.

## Result and review

The [audit](../audits/2026-12-16-thinkpad-migration-audit.md) records
the observed failures, commands, missing tools and remaining uncertainties.
Review against `7c7be2c` found no installed visual file drift. The inventory
alone missed several integration gaps. A restricted boot path produced
a false missing-file indication, resolved by a targeted package check.
The private test run had 175 passes, 10 skips and two Island failures.
Six underlying QML assertions failed again on isolated retest. The current
straight-bar suites passed. Only project documentation changed. No system
rollback is required. Remote main was still `b8840d2` and the local history
remains unpublished by request.

# Previous round — Restore yay on the ThinkPad

- **Round** `thinkpad-yay`
- **Comparison base** `0ace799` on local main. Remote main remains at `b8840d2`.
- **Local plan** `8722cef`. Publication remains on hold by owner request.
- **Status** Installed, configured and verified on the ThinkPad.
- **Delivery** The local commit recording this review.
- **Next action** Resume the physical shortcut, TrackPoint, touchpad and audio checks in the installed session.

## Owner instruction and authorization

> yay está configurado?

> você tem permissões para fazer isso, arrume isso.

> Manter os commits locais por enquanto

## Plan

Restore the [documented yay setup](arch-reinstall.md#install-and-configure-yay).
Review the AUR recipe, license and build inputs, install missing build
requirements and build as the normal user. Review the package before
installing with pacman. Save combined upgrades and the diff menu for
the normal account, preserving any prior settings. Verify the installed
version, package files, persisted and effective options and an AUR query.
Record recovery and resume physical device checks. No unrelated upgrades
or remote publication.

## Result, review and recovery

The local checkout lacked yay, Go and a yay configuration. Git and
base-devel were present. Reviewed the AUR PKGBUILD and .SRCINFO at
`a856562dc26bb1ea060e167983cd22ca6bcac9ec` and the verified upstream
Makefile. The recipe declares GPL-3.0-or-later, pacman greater than 6.1
and Git, with Go 1.26 or later for the build. Pacman installed Go
2:1.27.5-1 as a build dependency. The normal account ran
`makepkg --verifysource` and `makepkg -C` in a private build directory.
The source SHA-256 matched. Reviewed the package contents and confirmed
there was no install script. Tested both preferences with private XDG
directories before installing only the main yay 13.1.0-1 package.

The [documented save command](arch-reinstall.md#install-and-configure-yay)
set both flags in the new user configuration. Both default to true in
this version. A fresh `yay -Pg` and the saved JSON independently reported
true for each. Interactive Bash found /usr/bin/yay. The version check
reported libalpm 16.0.1, `pacman -Qk yay go` reported zero missing files,
and `yay -Si --aur yay` returned 13.1.0-1. No upgrade was run.

Review against `0ace799` found no need for shell or PATH changes. To
return to package defaults, preserve later changes before moving the
new config.json aside. This version retains both options by default.
Check installed consumers and the package log before any future removal.
Keep the unpublished local history.

# Previous round — Persistent ThinkPad graphical login

- **Round** `thinkpad-graphical-login`
- **Comparison base** `cceaee8` on local main. Last remote main `b8840d2`.
- **Local plans** `281c446` and `bea4511`. The publication hold remains in effect.
- **Status** Graphical login confirmed after reboot. Wayland session and portal startup verified.
- **Delivery** `7fa0351` and the local post-reboot review commit.
- **Next action** Check physical shortcuts, TrackPoint, touchpad and audio in the installed session. Keep the separate keyring pilot deferred.

## Owner instruction and authorization

> reiniciei e caí de novo no tty, o que falta configurar?

> termine de configurar tudo que falta parra podermos continuar o desenvolvimento do sistema.

> Manter os commits locais por enquanto

## Plan

Complete the missing graphical login and development session after the
console trial. Install greetd and Cage, review the actual systemd and
PAM defaults, address the Quickshell build warning using the previous
Arch rebuild procedure where possible and check portal startup. Stage
the tested session revision and greeter as root-owned files. Preserve
tty1, select tty3 and the Brazilian layout, use the local account preset
with password authentication, and connect the existing palette adapter.
Verify isolated greeter, configuration, permissions, runtime and package
checks. Test the real greeter separately from tty1, then enable graphical
startup if verified. Do not reboot, submit credentials to the greeter,
change keyring, firmware, disk or network policy, or publish.
Record recovery, acceptance limits and the exact next check.

Keep the packaged configuration and snapshots before replacing defaults.
If the greeter fails before a desktop login, return to tty1, disable and
stop greetd, restore the saved config and service overrides, reload
systemd and use the existing `~/m` fallback. Do not stop an authenticated
desktop or remove packages as a rollback shortcut.

## Development session detail

Inspection found no Neovim and only the Hyprland backend for the installed
hyprland/gtk portal preference. Restore the GTK fallback, project Foot
settings, font selection and editor shortcut. Install Arch Neovim and
use the repository palette with the installed QML server for a minimal
development profile. Keep the separate network plugin bootstrap out of
this login deployment. Preserve existing user files before changes.
Verify the terminal, editor and QML tools in addition to the greeter.

## Result and review

The [deployment report](../audits/2026-12-16-thinkpad-graphical-login.md)
records the package and service changes, installed runtime hashes, console
recovery, tests and limitations. The bundled unit would conflict with tty1.
The local override uses tty3. The active display manager is enabled, tty1
is available and the Wayland login through greetd reached the installed
bar. No reboot or PAM change was performed. The subsequent reboot check is recorded below.

Review against `cceaee8` verified the root-owned session, package files,
unit conflict, palette read and update, terminal config and QML server.
The focused suite passed 65 cases plus five offscreen greeter view cases.
The first nested compositor probe failed. Temporary Labwc provided a
compatible private parent. The real portal needed one user-service restart
after starting before the desktop. Settings now responds. The private
test retained an application-ID warning. No screen sharing was tested.
The remote was still at `b8840d2`. Preserve the unpublished local history.

## Owner confirmation and post-reboot review

> o reboot passou e caí na tela de login

At `7fa0351`, the [post-reboot checks](../audits/2026-12-16-thinkpad-graphical-login.md#post-reboot-verification)
confirmed the active Wayland login and both portal backends without manual
intervention. No configuration change was needed. This closes the graphical
startup check. Keep the remaining physical checks separate.

# Previous round — ThinkPad clean Arch inventory

- **Round** `thinkpad-first-boot`
- **Comparison base** `b8840d2` on `main`
- **Local plan** `8841c96`
- **Status** Live console trial running at review. Physical acceptance pending.
- **Delivery** Local commit recording this review. Publication deferred by owner request.
- **Next action** Verify the physical keyboard, TrackPoint, touchpad, display scale and sound with the owner. Review the Qt build mismatch and portal warning before graphical login. Use `~/m` from a local console after exiting.

## Owner instruction and authorization

> estamos no thinkpad t14 gen5 amd, com arch linux instalado do zero. Vamos continuar a imigração.

## Plan

Resume the [clean Arch handoff](machine-handoff.md) at the inventory step.
Check Git history and publication, DNS and network reachability, console
and recovery evidence, visible hardware, drivers, packages and services
without changing the system. Compare with the selected baseline and
separate observed gaps from untested physical behavior. Verify the
comparison tree and focused checks where available. Record a staged
first setup proposal with recovery and explicit blockers. Leave package
transactions, service changes, login, keyring and boot outside this check.

## Desktop continuation plan

> estamos no tty e eu não consigo copiar e rodar comando com facilidade, faça tudo você.

The owner authorized the proposed desktop transaction and delegated the
console steps. Keep credentials out of project records. Use the local
commit workflow. Review the package resolution and run the full upgrade
with the first graphical trial targets. Stop on unexpected replacements
or removals. Check installed versions, runtime compatibility, Qt suites
and greeter fixtures. Prepare a short, reversible console launcher using
automatic output selection, the Brazilian keyboard trial and a terminal
fallback. Keep tty1 available. Test privately where possible. Do not
change login services, DNS, boot policy, keyring or charge thresholds.
Record results, limitations and recovery before physical acceptance.

### Live dependency follow-up

The session opened, but the desktop theme failed, both wl-paste watchers
failed to start and Qt reported the host portal unavailable. Complete the
desktop transaction with GSettings desktop schemas, the Hyprland portal
and the remaining handoff integrations for clipboard, notification and
capture. Verify the live adapters and add regression coverage for the
previously unlisted schemas and portal. Keep publication local.

### Clipboard test follow-up

The isolated tests exposed a missing cliphist dependency and, after
installation, mode 0644 for a synthetic history database under umask 0022.
Enforce the existing 0600 test contract on creation with a child-only
umask, exercise it under a permissive parent mask and rerun focused checks.
No live database existed at inspection. Do not inspect clipboard contents.

## Publication instruction

> Manter os commits locais por enquanto

The initial push failed because HTTPS credentials were unavailable.
Remote `main` was last confirmed at `b8840d2`. The checkout lacked a Git
identity, so these commits use the comparison commit's public noreply
identity for each invocation only. Preserve this checkout. When publication
resumes, verify identity and authentication and reconcile with remote main
before pushing without force.

## Initial inventory result

The [first boot report](../audits/2026-12-16-thinkpad-first-boot.md)
records the device and service inventory, package resolution, checks and
console recovery. The comparison tree matched the source audit counts.
Local Wi-Fi, name resolution and Git reads worked. A tty1 login was visible.
A second login, SSH recovery and physical input remain unverified. Keep the
working resolver in place during the trial. No system settings changed.

Thirty focused tests passed. Two greeter and two preview tests skipped
because Quickshell and the Qt runner were unavailable. Local pacman
metadata resolved the proposed packages. Sudo requires an interactive
password. The agent did not install packages or launch a compositor.
Review against `b8840d2` found that the default session starts the bar
automatically and uses a US layout. The proposed temporary override keeps
startup manual and allows a Brazilian keyboard check without copying the
old machine's files. The graphical procedure has not run on this host.

## Desktop result and review

Local plans `1464e43`, `b974899` and `6e0c943` followed the inventory at
`55750d5`. The [trial and recovery record](../audits/2026-12-16-thinkpad-first-boot.md#live-trial)
covers 170 installed packages, initial failures and the running session.
The normal account started Hyprland from tty1 with temporary Brazilian
input and automatic scale, the checkout bar and Foot. The terminal role
also opened Foot. No compositor configuration errors were reported.
Quickshell still warns about Qt build compatibility and portal registration.
Only the optional greeter packages were missing from the revised inventory.

Review against `55750d5` found the clean account's 0022 mask left a
synthetic history file at 0644 in a private directory. The cliphist
subprocess now uses 0077. The test explicitly supplies 0022 to its parent.
After this fix, all 62 selected unittest cases passed without skips,
including Qt totals of 104 and 26. Reproduce with the inventory report's
three commands plus `PYTHONPATH=tests python -B -m unittest test_straight_bar_theme test_clipboard_history test_capture_action test_typography -v`.
Launcher syntax, duplicate launch refusal and whitespace checks passed.
The final duplicate guard was tested against the active compositor.
A fresh login with the final script and physical interaction remain open.
Local commits only. Remote main still read `b8840d2`.

# Previous round — Notebook portability and development handoff

- **Round** `notebook-portability`
- **Status** Completed for the source audit and Git recovery. Physical acceptance pending.
- **Comparison base** `6df71c4` on `main`
- **Published plan** `a6b4132`, clean-install scope `5ccd585`
- **Implementation** `ca6c68e` and `2cc39fb` on `main`
- **Delivery** The commit publishing this review and the [clean Arch handoff](machine-handoff.md).
- **Next action** After the owner boots the ThinkPad and clones `main`, Codex runs `python -B tools/check-portability.py` there, verifies console, Git and network access, and plans the first target-specific setup from the gaps. Keep the keyring pilot separate.

## Owner instruction and authorization

> temos uma tarefa de última hora para fazer.
>
> Vou trocar de notebook agora, precisaremos continuar nosso desenvolvimento em um thinkpad t14 gen 5 amd.
>
> Precisamos ver o que em nosso sistema pode estar hardcoded para o galaxybook2. Vamos precisar deixar perfeito para rodar em qualquer maquina.

The owner selected the migration method during the audit.

> Instalação limpa do Arch e recuperação pelo Git

## Plan

Prioritize the machine change ahead of the notebook keyring pilot. Inspect
versioned runtime code, relevant local defaults and deployment assumptions
read-only. Distinguish hardware capabilities, personal overrides, test data
and historical evidence. Address reproducible portability gaps in the
repository, preserve safe fallbacks and exercise representative Samsung,
AMD/ThinkPad and missing-device cases in isolation. Provide a repeatable
read-only check and recovery guidance for resuming development on another
Arch host. Review the diff, run the repository suite and record limitations.
No live deployment, boot changes, migration of personal data or hardware
writes. Verify reconstruction of the selectively deployed session from Git
for a clean Arch install. Physical target acceptance requires the new host.

## Result and review

The [portability audit](../audits/2026-12-16-notebook-portability.md)
separates the old account, keyboard and monitor overrides from reusable
defaults and the restricted Samsung charge helper. The greeter example
accepts manual accounts, private graphics probes select accessible render
nodes, and power restoration checks the controller and available profiles.
No installed configuration changed. The ThinkPad has not been inspected.

On the Galaxy Book2, the inventory ran without elevation. A fresh GitHub
clone updated to `2cc39fb` reproduced the bytes and owner execute bits of
197 selected installed files from Git alone. The first comparison exposed
three script mode differences, corrected in the staging tool. This is a
comparison tree. System installation and personal data recovery remain
separate. Review against `6df71c4` found no need to widen firmware access.

`python -m unittest discover -s tests -v` ran 184 cases in a private export
during implementation. Three Minflair-dependent checks skipped and three
failed. The two previously recorded Island failures were
`test_notification_child_focus_on_resize` and `test_bounds_and_text_limits`.
The AMD fixture had retained an Intel package label. Replacing that label
with Tdie made the Tctl preference test pass. Both straight-bar suites
passed (104 and 26 Qt cases). The full run preceded the additional unbound
PCI test and final fixture correction. A fresh-clone rerun at `2cc39fb`
passed all 23 focused tests in test_portability, test_greeter,
test_notebook_power, test_system_metrics and test_straight_bar_backlight.
Shell syntax, eight graphics command help checks and whitespace checks
passed. No live Wayland or firmware operations were exercised.

# Previous round — Disposable login and encrypted storage integration

- **Round** `disposable-login-and-encrypted-storage`
- **Status** Login and LUKS2 recovery validated in a disposable Arch VM.
- **Comparison base** `3f46fe6` on `main`
- **Published plan** `700a331` on `main`
- **Delivery** The commit publishing the fixtures and result on `main`.
- **Next action** Prepare a reversible notebook keyring pilot by checking the existing collection, the effective greetd policy and console recovery.

## Owner instruction and authorization

> faça a integração e a validação

## Plan

Implement the pilot described in the study and its review. In a disposable
Arch environment, integrate GNOME Keyring through the real greetd PAM
service, use a protected Login collection as the default and check that a
synthetic item survives separate password logins. Exercise a rejected
login and a valid login when the optional keyring module is unavailable.

Validate LUKS2 independently on new virtual media. Test both unlock paths,
an invalid credential, access to the decrypted filesystem and recovery
from protected test copies. Use UEFI boot where available and distinguish
guest boot, filesystem unlock and recovery from notebook acceptance.
Keep the integration and scripts scoped to disposable data. Record the
candidate PAM policy, dependencies, evidence and remaining acceptance in
the repository. The installed notebook remains outside deployment scope.

## Result and review

The [integration audit](../audits/2026-12-15-disposable-login-and-luks.md)
records the dedicated PAM service, the guest construction and the four
completed QEMU phases. The daily UEFI boot rejected an invalid disk
credential and started Arch from the mapped root. The real greetd daemon
rejected an incorrect account password. Two valid logins unlocked the
default Login collection and recovered the same libsecret item with
different provider processes. The valid login also worked with the optional
keyring module removed in the VM. A separate boot used the recovery
credential. On a cloned image, a header and file from the independent
encrypted backup restored access and the original file checksum.

Shell syntax, Python and TOML parsing, and whitespace checks passed. The
repository suite ran 178 tests in a temporary export of `700a331`. Both
straight-bar checks passed, the two historical Island notification failures
recurred, and three tests were skipped. The integration scripts were
exercised separately in the guest. Notebook packages, PAM and storage were
outside the deployment scope.

# Previous round — Keyring and disk encryption study

- **Round** `keyring-and-encryption-study`
- **Status** Notebook inventory and both synthetic studies verified.
- **Comparison base** `bab5b7a` on `main`
- **Published plan** `089fa1b` on `main`
- **Delivery** The commit publishing the audit and results on `main`.
- **Next action** Test a password login through greetd with a protected, default Login collection in a disposable Arch environment.

## Owner instruction and authorization

> vamos continuar o trabalho, você tem permissão total para fazer tudo.

> Veja as pastas de estudo de keyring e criptografia em Downloads.

## Plan

Review both supplied Omarchy studies, their collectors and their recorded
laboratory results. Compare the keyring claims with the MyArch greeter,
effective PAM policy and passive Secret Service state. Check filesystem,
block layer, swap and firmware metadata without collecting identifiers or
credential values. Report gaps separately from confirmed observations.

Review the sandbox boundaries and repeat the synthetic tests where the
required tools can be isolated. Publish a sanitized audit with the source
revision, reproducible observations, candidate acceptance criteria and the
next bounded step. Keep live migration and boot design as separate proposals.

## Result and review

The [audit](../audits/2026-12-15-keyring-and-encryption-study.md) maps the
notebook's greetd login, passive service discovery and storage checks to
the supplied Omarchy reference. The inputs stayed in Downloads. The public
record contains the commands and observations needed for the next pilot
without publishing credential data or raw host records.

Both labs passed syntax checks. The LUKS2 laboratory matched all five
expected keyslot and passphrase states. All four keyring cases matched
the supplied JSON after binding the verified Arch daemon and libraries
from temporary storage into the private sandbox. The keyring laboratory
exercised the daemon directly. It leaves greetd PAM and application
credential integration open. The storage laboratory leaves boot,
backup restoration and notebook migration open.

The repository suite ran 178 tests in a temporary export of `089fa1b`.
Three tests were skipped. It reproduced the known Island failures in
`test_notification_child_focus_on_resize` and `test_bounds_and_text_limits`.
The straight-bar surface matrix passed. The straight-bar offscreen preview
reached the runner's 30-second deadline with no failed Qt assertion in the
partial output. A focused rerun with a temporary 60-second diagnostic
deadline passed all 104 Qt cases in 30.3 seconds. No runtime source or
test code changed in this round.

# Previous round — Notebook corner style rollout

- **Round** `notebook-corner-style-rollout`
- **Status** Corner selector deployed and verified on the notebook.
- **Comparison base** Installed shell files matching `e31883a`.
- **Source revisions** Selector `db80e85` and shared Rounded control geometry `7db4779`.
- **Published plan** `7d5d3ee` on `main`
- **Delivery** The commit publishing this rollout record on `main`.
- **Next action** Record owner feedback on the selected corner style during daily use.

## Owner instruction and authorization

> aplique no notebook.

## Plan

Deploy the Appearance corner selector and its shared geometry to the
notebook's installed shell. Apply the relevant QML patches against the
verified installed baseline so the other laboratory changes and the
notebook's existing files stay outside this rollout. Preserve the current
settings and use an atomic exchange with a complete prior shell snapshot.

Review the staged hashes and test the actual candidate including menu
routing, both styles, setting persistence, reload and rollback in a
private compositor. Exchange the notebook shell with administrative
authorization, wait for stable IPC after reload and confirm panel
navigation. Record the verified files and recovery path.

## Deployment, verification and recovery

The notebook received 11 updated QML files. The deployment patches combined
the native corner selector from `db80e85` with shared Rounded geometry
from `7db4779` on top of the verified `e31883a` files. A post-install
comparison matched the 11 candidate hashes and all 179 other entries in
the original directory. The user's corner preference and active palette
matched the pre-install values.

The candidate in private Wayland passed the atomic exchange, rollback and
reapplication. It exercised both styles through the menu, persisted both
choices, reloaded with Rounded, and passed checks for the 18 panels and
launcher at four scales with a second rotated output. The notebook
reloaded, settled on its existing palette and opened the launcher.
The compositor diagnostics were unchanged. A clipped live capture showed
**Aparência → Cantos** with Sharp active.
[Notebook menu capture](../visual/straight-bar/appearance-corners-notebook.png)

The previous shell is saved at
`/usr/local/share/myarchlinux/design-backups/corner-style-2zk_bxcu/straight-bar`.
The 11 affected files in that snapshot match their pre-install hashes.
Compare later edits before using the
[atomic exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with that snapshot's parent and `names = ('straight-bar',)`. Verify the
shell IPC and launcher after it settles. The corner preference is stored
separately in the user's MyArch settings, with recovery described in the
[appearance guide](../visual/straight-bar/visual-coherence.md#rounded-control-preview).

# Previous round — Appearance corner style selector

- **Round** `appearance-corner-style`
- **Status** Corner style control verified for the preview and the private native session.
- **Comparison base** `5f54c11` on `main`
- **Published plan** `44a332a` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Include the selector in the next reviewed notebook rollout and verify the saved choice on the physical desktop.

## Owner instruction and authorization

> crie um opção em aparência para poder trocar entre sharp e rounded.

## Plan

Add one Corners row to the existing Appearance menu. Show the current
style and let pointer and keyboard activation switch between Sharp and
Rounded in place. Use the shared panel and control geometry, with a square
bar for either explicit choice. Keep the existing compositor-derived
defaults for native installations with no saved choice. Store the native
preference in MyArch's desktop settings and keep preview choices in memory.
Verify compact and wide interaction, native persistence with private XDG
state and output scale geometry. Publish the feature for the laboratory.

## Result and verification

**Aparência → Cantos** shows the active style. Activating the row changes
the panel and control geometry in place and retains menu focus. Sharp
uses a zero radius and Rounded uses 12 logical pixels on panels and up
to 6 on shared controls. The bar stays square for both explicit choices.
Palette selection retains the corner style.

The standalone preview keeps the choice in memory and accepts
`--rounded` for its starting style. The native host saves `cornerStyle`
in MyArch's `desktop.ini`. With an absent or unrecognized value, it uses
the effective Hyprland radius, as in the earlier host.

The focused Qt run passed all 104 cases, including wide and compact
keyboard and pointer selection, and the matrix passed its 552 surface
checks. The isolated Wayland test started with a nonzero compositor
radius, switched to Sharp and Rounded through the menu, verified both
saved values, and reloaded the shell with Rounded still active. It opened
18 panels and the launcher at four scales and passed output rotation. The
read-only notebook shell comparison still matches the installed `e31883a`
revision. The selector is published for the laboratory. See [the menu comparison](../visual/straight-bar/visual-coherence.md#rounded-control-preview).

The complete suite ran 178 tests with the two historical Island
notification failures and three skips. Both straight-bar Qt suites passed
in the same run. Whitespace checks and QML lint on the menu, bar and
preview host passed.

# Previous round — Cross-shell design handoff review

- **Round** `cross-shell-design-handoff`
- **Status** Published design handoff with verified runtime and installation boundaries.
- **Comparison base** `e442bd4` on `main`
- **Published plan** `3bc5684` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Record physical guest portal and institutional Wi-Fi acceptance when those networks are available. The handoff lists the remaining hardware and real-application checks.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Review the finished laboratory rounds together at regular and compact
sizes, across the six curated variants and both sharp and rounded panel
geometry. Check each surface's bounds and Escape dismissal, alongside
the focused Qt suite and exact runtime revision. Recheck the reviewed
installed file hashes by reading the notebook installation. Publish the
validation boundary, replayable commands, recovery link and physical
acceptance queue in the project handoff and design review.

## Result and verification

The laboratory runtime at `e442bd4` opened and dismissed 22 panels and the
launcher in 24 configurations. The matrix crosses 1100 × 620 and 320 × 220,
the six curated variants, and sharp and rounded panel frames with a square
bar. All 552 checks passed. The [repeatable matrix command](../visual/straight-bar/redesign-review.md#december-handoff-review)
runs independently of the 104 focused Qt cases, which also passed. Changed
QML was linted in each round, and the final Python runner compiled.

The full checkout ran 178 Python tests. The two historical Island
notification failures remain `test_notification_child_focus_on_resize`
and `test_bounds_and_text_limits`. Three tests were skipped. The focused
straight-bar suite and repeatable matrix passed in the same run.

The private Wayland checks opened 18 panels and the launcher at scales
1, 1.25, 1.5 and 2, preserved a rotated output and verified private
notifications and launcher activation. Output retirement with video and a
mapped calendar passed its separate media-enabled probe.

All 23 installed rollout files matched `e31883a` in a read-only comparison.
The notebook runs that reviewed revision. The repository also carries the
later laboratory rounds. The existing rollback snapshot and the live
checks are in the [deployment record](#previous-round--deploy-the-reviewed-shell-redesign).

The [design handoff](../visual/straight-bar/redesign-review.md#december-handoff-review)
contains the reproducible checks and physical acceptance queue. The
[authoring guide](../design/themes.md) and
[theme skill](../../.agents/skills/create-myarch-theme/SKILL.md) describe
the candidate review workflow.

# Previous round — Tray action identity and empty focus

- **Round** `tray-action-identity`
- **Status** Tray keyboard and pointer routes verified against stale selection and removal.
- **Comparison base** `8903405` on `main`
- **Published plan** `a4f89cb` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Rerun the cross-shell compact matrix and reconcile the installed revision and published handoff.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Resolve pointer and keyboard actions by the selected tray item's ID.
Verify that a context-menu anchor belongs to the same item and make the
empty example reachable with the keyboard. Preserve guarded activation,
native menu dispatch and selection across reordering. Verify removed items,
duplicate labels, keyboard and pointer routes, and compact and native
window geometry.

## Result and verification

Keyboard and pointer actions resolve the selected item independently of
the delegate index. A current item reference takes precedence, with a
unique item ID as fallback when QML presents the row as a separate value.
Context opening checks the anchor against the resolved entry after layout.
An empty drawer focuses the example when available. An incoming item
leaves the example focused until the user chooses the list.

The baseline fixture lost the menu route with mismatched visual and logical
indices. All 104 Qt cases passed after the change, including duplicate
labels, stale index, reordering, unavailable or removed items, menu-only
activation, and Enter on the empty example. QML lint and whitespace checks
passed. The isolated Wayland runner checked 18 panels, four scales and
rotation. Real StatusNotifier application menus remain open for acceptance.
[Tray workflows](../visual/straight-bar/status-icons.md#status-tray-refinement)

# Previous round — Calendar day across month navigation

- **Round** `calendar-month-navigation`
- **Status** Calendar end-of-month navigation verified.
- **Comparison base** `4077f58` on `main`
- **Published plan** `3ca8e90` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Exercise tray activation by item identity while the inventory changes and verify focus when the last actionable item disappears.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Preserve the chosen day through repeated month changes and clamp only the
displayed date within a shorter month. A deliberate day move, date click
or Today starts a new day choice. Preserve the selected row and visible
keyboard focus at compact height. Verify leap and common years, keyboard
and header routes, and leaving or reopening the panel.

## Result and verification

The baseline selected March 29 after paging from January 31 through
February 2028. The calendar keeps the chosen day through both keyboard
and header month changes. Leap February displays the 29th, common
February the 28th, and March returns to the 31st. Arrow movement, an
explicit date click, Today and reopening establish a new day choice.

All 104 Qt cases passed, including wide and compact date navigation,
header focus, scrolling to the selected date and return to Today. QML
lint and whitespace checks passed. The isolated Wayland runner passed
18 panels, launcher, four scales and rotation. The exact pre-audio guest
portal revision `24e0777` also ran all 177 Python tests with the same two
historical Island notification failures and three skips.
[February and March at compact width](../visual/straight-bar/calendar/month-navigation.png)

# Previous round — Volume application controls and focus

- **Round** `volume-application-controls`
- **Status** Application audio focus and inert mute verified.
- **Comparison base** `24e0777` on `main`
- **Published plan** `cb7e0bd` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Verify repeated calendar month navigation around short and leap months, including compact focus and return to today.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Make the standalone application mute controls behave like the live
controls with inert levels and stable sample identities. Keep the focused
slider or mute button across playback list refreshes and reordering.
Return focus to Applications when a focused stream disappears. Exercise
duplicate app names, compact scrolling and independent levels. Preserve
the existing PipeWire commands and verify normal Wayland panel geometry.

## Result and verification

The playback rows retain stream IDs across inventory replacement and
reordering, so a volume update no longer recreates the focused slider or
mute button. Removing the focused stream returns focus to Applications.
Duplicate names retain independent controls by ID. The preview now uses the
same mute button and slider with inert per-app values. The PipeWire adapter
and its dispatch methods are unchanged.

The baseline test reproduced lost slider focus during model replacement
and the missing inert mute in compact and wide previews. The corrected
fixture passed all 104 Qt cases. It exercises independent mute, unchanged
level on mute and unmute, duplicate names and focus during reorder and
removal. QML lint and whitespace checks passed. The private Wayland runner
passed 18 panels, the launcher, four scales and rotation.
[Synthetic application mute in light and dark](../visual/straight-bar/volume/application-mute.png)

# Previous round — Wi-Fi guest action and pointer contrast

- **Round** `wifi-portal-and-primary-action`
- **Status** Compact guest layout and primary action contrast verified.
- **Comparison base** `9c835f7` on `main`
- **Published plan** `343a2d7` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Exercise per-application mute in the volume preview and observe focus while playback streams refresh.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Lead with the portal action when sign-in is required. Preserve access to
connection details and recheck while placing the initial keyboard focus
without scrolling away the first content. Keep Wi-Fi primary action text
readable through hover, press and focus with all six curated variants.
Verify pointer and keyboard paths in the compressed preview and run private
Wayland geometry checks. Native portal discovery and dispatch keep their
existing adapters.

## Result and verification

The guest sign-in status sits under the Wi-Fi heading, and the portal button
leads the scrollable area. Initial focus leaves the viewport at its origin
at 320 by 220. The recheck and the connected row remain available with Tab
and scrolling. The connection row continues to open network details.

The previous shared hover and press style paired the frame-colored label
with the tile, which gives 1.05:1 to 1.20:1 across the curated palettes.
The Wi-Fi primary actions retain their accent fill through hover and press,
and use the frame-colored border for interaction. Their label and focus
contrast range is 4.62:1 to 7.63:1. The same role covers hidden-network and
connection actions.

All 104 Qt cases passed, including measured hover, press and focus with
each curated variant, compact portal focus without initial scrolling, and
recheck dispatch to the synthetic backend. QML lint and whitespace checks
passed. The private Wayland run covered four scales, 18 panels, the launcher
and rotation. A real guest network remains open for physical acceptance.
[Before and after at 320 by 220](../visual/straight-bar/wireless/portal-compact-refinement.png)

# Previous round — Theme-authoring compact review

- **Round** `theme-authoring-compact-review`
- **Status** Theme-authoring review verified across the three curated pairs.
- **Comparison base** `b475252` on `main`
- **Published plan** `f3737aa` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review primary Wi-Fi action contrast on pointer hover and place the compact guest action within the initial viewport.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Use the repository theme-authoring skill to improve review of the same
temporary candidate slots. Exercise the true 320 by 220 preview and add
short wireless captures for portal, hidden-network and eduroam states.
Check contrast of primary action labels and focus where the shell actually
uses the colors, keeping findings advisory. Verify the three curated pairs
as private candidates and document how an agent should read the outputs.

## Result and verification

The authoring review now sets both dimensions of the 320 by 220 preview.
The earlier Oráculo compact Wi-Fi captures were 304 by 374 and 304 by 416
pixels for overview and portal. The four short Wi-Fi states now fit in
304 by 170, with keyboard focus revealing the hidden form's submit action
when it scrolls. The reviewer captures overview, portal, hidden network
and eduroam, alongside the regular bar and launcher.

Contrast findings include the frame-colored primary label on the accent
and the raw bar accent against the regular and selected bar surfaces.
The three curated pairs generated 48 images in private slots. All six
variants passed the primary label target. The raw bar accent fell below
4.5:1 in four role pairs, and capture verified the shell's rendered colors.
ANSI 0 remains a background-like advisory in each curated variant. A
synthetic low-contrast input emitted the expected primary and bar findings.
All 11 directory theme tests passed. Whitespace checks passed.
[Oráculo compact capture matrix](../visual/straight-bar/themes/compact-review.png)

The short portal capture revealed that initial focus scrolls most of the
connection row off the top of the body. The next round will compare the
guest action above the connected row and measure pointer contrast.

# Previous round — Wi-Fi hidden and institutional preview

- **Round** `wifi-hidden-and-institutional-preview`
- **Status** Hidden network and institutional variants verified in the visual laboratory.
- **Comparison base** `f8bd7e4` on `main`
- **Published plan** `d4ec22f` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Extend the theme-authoring skill review to true compact height and the newly available wireless states.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Expose the existing hidden-network security choices and password validation
in the standalone preview. Preserve the exact SSID, show the selected
security on the inert saved row, and clear the sample secret on submission
or departure. Distinguish eduroam guidance from other 802.1X profiles.
Make the institutional link demonstrable in the standalone preview and
preserve its native behavior. Verify name and secret validation, focus,
compact geometry and existing portal actions. Use private fixtures only.

## Result and verification

The hidden-network preview exposes four security modes and follows the
same byte and passphrase checks as the native form. Its saved sample row
retains the exact SSID and the selected security. Duplicate names leave
the form open, and sample passwords are cleared after submission and
never enter the sample model. The existing native adapter remains the
connection authority.

The eduroam row shows the specific profile and resource. Other 802.1X
rows direct the user to institutional IT. The standalone guide shows the
resource address inside the panel. The native guide opens the same eduroam
URL as before.

All 103 Qt cases passed. Tests cover keyboard selection of OWE, manual
security and passphrase rejection, exact leading and trailing spaces,
duplicate handling, return focus, distinct institutional routes and portaled
connectivity. QML lint and whitespace checks passed. The isolated Wayland
runner passed 18 panels, launcher, four scales and rotation. Physical
guest and institutional networks remain open for acceptance.
[Synthetic hidden and eduroam states](../visual/straight-bar/wireless/hidden-eduroam-preview.png)

# Previous round — Bluetooth pairing and long device details

- **Round** `bluetooth-pairing-focus-and-details`
- **Status** Bluetooth details and pairing focus verified with synthetic devices.
- **Comparison base** `447a9fb` on `main`
- **Published plan** `fb3fa06` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Bring hidden-network security and exact SSID behavior to the standalone Wi-Fi preview.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Review the keyboard handoff after pairing consent and code entry. Keep the
user on the selected device with an actionable focus target after a prompt
closes, and show a prompt only for its owning device. Use the common Mono
font and plain text in Bluetooth details and shared radio feedback. Give
long device headings a second line while keeping the back action visible.
Verify consent, rejection, code entry, compact reading and cancellation
with synthetic device data.

## Result and verification

The baseline fixture exposed lost action focus after consent. An incoming
prompt now belongs to its selected device. Consent focuses Decline, code
entry focuses the input, and completion returns focus to the available
device action or Back. The reply controls occupy the action row during
interactive prompts. Display-only prompts retain Cancel Pairing.

The device heading wraps to two lines and details and shared radio feedback
use plain text. Bluetooth fact values follow the Mono caption role. All 103
Qt cases passed. This includes compact consent and rejection, positive and
invalid code entry, prompt ownership when switching between duplicate names,
and the display-only action. QML lint and whitespace checks passed.
Private Wayland checked initial panel geometry at four scales and two output
orientations. Physical pairing is open.
[Light and dark synthetic capture](../visual/straight-bar/wireless/pairing-compact.png)

# Previous round — Wayland output retirement

- **Round** `wayland-output-retirement`
- **Status** Output retirement verified in private Wayland.
- **Comparison base** `7868d19` on `main`
- **Published plan** `3618eeb` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Verify Bluetooth pairing focus on completion and the readability of long device names.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Check native screen references while Hyprland removes a private virtual
output. Guard the affected wallpaper and bar delegates through retirement
while keeping existing output assignment, video policies and geometry.
Require a reproducible failure before changing runtime code, and verify
that the surviving output still scales, rotates and opens its panels.

## Result and verification

The private runner reproduced the baseline `name` read from a retired
screen in `shell.qml`. Wallpaper video now shares one suspension binding
for direct video and companion loops. Retiring screens suspend playback
while the living layers retain their existing fullscreen and power policy.
Bar selection skips instances whose output has already retired.

The regression test removes the original private output with a calendar
and video mapped. Its calendar and dismiss backdrop disappear, and the
surviving bar and wallpaper remain available. It verifies playback on both
outputs and playback with audio enabled on the surviving primary output.
The same runner checked four scales, 18 panels, rotation, video fullscreen
pause, and companion-loop power behavior. Python compilation and whitespace
checks passed. The [monitor evidence](../visual/straight-bar/monitors/README.md#output-retirement)
records the lab setup and remaining physical check.

# Previous round — Status hint geometry and pointer handoff

- **Round** `status-hint-geometry-review`
- **Status** Native status hint geometry and input verified.
- **Comparison base** `abe5e1e46e42d4bbb06d6332e091bfa8b5a86d45` on `main`
- **Published plan** `a9900d386937e51b2e8bcb4cdedfbac5ef3ecf25` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Audit native output retirement for screen references during wallpaper and bar teardown.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Use the shell font in native status hints and keep the first line visible
when output height constrains multiline status text. Preserve hover delay,
plain text and the click-through surface. Verify wrapping and bounds in Qt,
then exercise pointer entry, status changes and dismissal at fractional
scale with an isolated virtual pointer. Record actual native evidence
without using the notebook's pointer or private network names.

## Result and verification

Native and standalone hints use the common caption size and bar font.
Long plain text starts at the top inset when constrained by the output.
The native Wi-Fi hint tolerates an adapter with no entry model.

All 103 Qt cases passed. QML lint and whitespace checks passed. A
virtual pointer on a private Labwc output at scale 1.5 triggered the
Wi-Fi hint, opened its panel, moved to the volume hint and dismissed
it. Both hints stayed in the output, and the Wi-Fi hint used the
shared Mono font with a two-line synthetic name. The same run passed
18 panels, four output scales and the rotation check.
[Native scale 1.5 capture](../visual/straight-bar/status-hint-wayland.png)

The exact status-hint checkout ran 177 Python tests, with the two known
Island notification failures and three skips.

Physical pointer and display acceptance remains open. This refinement
is published for the laboratory.

# Previous round — Clipboard preview action parity

- **Round** `clipboard-preview-action-parity`
- **Status** Standalone clipboard clear and compact footer verified.
- **Comparison base** `0e9c55ef8271527a00214ab8314c73e4926ae1ff` on `main`
- **Published plan** `607b9da967b512b94299b4589725ca871ad0b489` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review status hint layout and typography in the native Wayland host, including constrained text and pointer handoff.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Expose inert bulk clear in the standalone clipboard preview. Match the
live confirmation, including Shift+Delete, and retain simulated copy and
single-item removal. Guard optional glyph and accessibility label fields
in partial UI entries. Verify compact controls, the difference between
an empty history and empty search, and cancellation and confirmation with
inert data. Preserve native data storage and paste dispatch.

## Result and verification

The [standalone clipboard](../visual/straight-bar/clipboard/README.md)
uses the same confirmation entry points as the live panel. Shift+Delete
opens the safe choice even when search has no matches. The fixture clears
its own entries after confirmation, and distinguishes empty search from
empty history. Its four actions fit at compact widths. Partial entries
retain a readable type and icon without QML undefined-string warnings.

All 103 focused Qt cases passed. Clipboard coverage includes wide and
compact interaction, an inert clear request, cancellation, filtering and
footer bounds. QML lint and whitespace checks passed. The private Wayland
probe loaded a synthetic PNG preview and passed four output scales plus
rotation.

# Previous round — Notification history clear confirmation

- **Round** `notification-history-confirmation`
- **Status** Notification history confirmation verified in the visual laboratory.
- **Comparison base** `c2e95f11c3be34d9ef170f14d13a5efa1d371134` on `main`
- **Published plan** `644f07a19dc003670671babb271b467dff095d94` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Bring live clipboard confirmation and safe optional-entry metadata fallbacks into the standalone fixture review.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Match the clipboard history confirmation pattern for irreversible clearing
in the notification center. Keep archive and history navigation available
through their existing paths. Focus Keep on entry and restore the original
control after cancellation. Clear history only on an explicit confirmation.
Verify compact geometry, live-source dispatch through an inert adapter,
cancellation and keyboard paths. Use private notification fixtures.

## Result and verification

The [history confirmation](../visual/straight-bar/notifications/README.md)
starts on **Manter**, returns focus to **Limpar histórico** when canceled,
and focuses **Recentes** after an explicit clear. The existing backend
removes archived entries through its existing command.

All 103 focused Qt cases passed. The wide and compact history cases
verify Escape and Keep cancellation, and an inert live-style backend
verifies that confirmation dispatches exactly once and leaves recent
entries available. The private Wayland notification fixture passed the
D-Bus, reload, fullscreen and history checks at four output scales.
QML lint and whitespace checks passed. An exact-revision checkout finished
the 177-test suite with the two recorded Island failures and three skips.

# Previous round — Transient notification readability

- **Round** `transient-notification-readability`
- **Status** Transient banner states verified in the visual laboratory.
- **Comparison base** `4a3956cffa9487b3bb255ef9cdb80c275e909d5b` on `main`
- **Published plan** `605b0033a28571d0434756f4dacb61d20a2bba54` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Add explicit confirmation for clearing notification history and preserve focus on cancellation.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Use the shell text family for notification banners and give critical urgency
and progress explicit readable cues. Keep grouping, source artwork and button
behavior. Verify the states and geometry at compact widths with synthetic
notifications. Exercise the existing notification route with a private
Wayland compositor and D-Bus service. Keep the current deployment checkpoint
separate from this laboratory work.

## Result and verification

The [banner refinement](../visual/straight-bar/notifications/README.md#transient-banner-refinement)
uses the shell font, a readable urgency label, and a numeric progress value.
The accessible description includes those states and the source group count.
Two lines fit in the ordinary message area. The low-battery notice is passive,
which keeps its input from activating a different application notification.
Private fixture captures cover grouped, progress and urgent examples.

All 102 focused Qt cases passed, including the progress clamp, passive
activation guard and two-line fit at a compact width. QML lint and
whitespace checks passed. The private Wayland notification fixture
exercised D-Bus, reload, fullscreen, maximized and history behavior
and checked four scales plus output rotation. The full 177-test check
finished with the two recorded Island failures and three skips.

# Previous round — Compact workspace navigation

- **Round** `compact-workspace-navigation`
- **Status** Compact workspace reflow and keyboard navigation verified.
- **Comparison base** `ffd6f48b298460dcf229dea53ea248e368934a9f` on `main`
- **Published plan** `63e1a99c6a939c8840b5296629f9ce5f7a537655` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Refine transient notification typography, urgency and progress feedback with private fixtures.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Fix the reproduced loss of the active workspace when a wide bar is narrowed
or activity indicators appear. Keep workspace labels within their allotted
strip and reveal focused rows during keyboard navigation. Preserve the
existing click, wheel and selection behavior. Verify the compact bar with
many workspaces, large workspace numbers, both activity indicators and the
12-hour clock. Review the same states in isolated Qt and private Wayland.

## Result and verification

The [workspace strip](../visual/straight-bar/workspaces.md) now reveals the
active workspace when available width changes, or the focused workspace
during keyboard navigation. Complete cells remain separate from the clock
and activity indicators. Arrow keys, Home and End move focus independently
of activation, and large workspace numbers get enough room in the strip.

The prior fixture placed workspace 15 at x=182 in a compact strip only 89
pixels wide. The revised viewport kept the selected label fully visible,
including with both activity indicators and a 12-hour clock. All 102
focused Qt cases passed, including a resize to 320 pixels, labels with three
digits and keyboard navigation across both endpoints. The private Wayland
probe passed four scales and rotation, and a temporary native hook verified
workspace 123 on a 320-pixel bar. The completed 177-test suite reproduced
the two recorded Island failures and three skips.

# Previous round — Selected-row contrast review

- **Round** `selected-row-contrast-review`
- **Status** Selected captions and applied profiles verified in the visual laboratory.
- **Comparison base** `7db477989fd4ff435713bf7e8e493cf9362950e1` on `main`
- **Published plan** `70ace4893c386a26322b3dc492eb7e767ac90778` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review workspace labels and keyboard visibility at compact widths, including active workspaces outside the leading group.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Use the repository theme review to compare existing palettes, then check
the roles actually used on selected controls. Resolve measured small-text
gaps by applying the existing foreground role to selected captions and
active profile names. Retain the selection fill, accent markers and focus
outlines. Verify at compact sizes and in the curated light and dark variants.
The notebook runs the previously reviewed deployment revision.

## Result and verification

The [paired evidence](../visual/straight-bar/contrast-review.md) records
measured contrast across the six curated palettes and actual selection fills.
The affected captions used muted text as low as 3.39:1 or accent text as low
as 3.35:1. The existing foreground role is at least 6.85:1 on those fills.
The applied power profile keeps an accent marker apart from keyboard focus.
Palette values and adapters are preserved.

The repository theme review resolved and rendered all six variants. Qt
passed 101 focused cases, including the clipboard caption, shortcut keys
and submap, package source and active power profile in the affected dark
and light fixtures. QML lint and whitespace checks passed. The full
177-test run reproduced the two Island notification failures and three skips.

# Previous round — Rounded controls in the visual laboratory

- **Round** `rounded-core-controls-preview`
- **Status** Both preview geometries verified. The notebook rollout is awaiting local authentication.
- **Comparison base** `bdc80601140a1c650b3644529afe1682f34bb326` on `main`
- **Published plan** `7109873bbe690bdecc7782f91c253d122dede36e` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review the existing shell palettes for text and focus contrast against actual control surfaces, then fix evidenced gaps within the visual laboratory.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

## Plan

Expose a standalone rounded review option for the approved visual reference
set. In the launcher and the shared search, row, picker and level controls,
use the existing effective radius to align rounded surfaces and keyboard
focus. Keep the square preview, surface placement, actions and color roles
consistent. Verify both shapes, including compact layouts and focus, and
capture the same fixture states for comparison. Keep the rollout candidate
at its already reviewed revision pending local authentication.

## Result and verification

The [rounded review](../visual/straight-bar/visual-coherence.md#rounded-control-preview)
adds `--rounded` to the standalone preview while keeping its bar square.
Shared search, rows, pickers and levels use at most a 6 px control radius,
with the same keyboard focus thickness. The launcher, volume and level OSD
have paired dark captures. Compact light captures include the launcher and
level OSD. The three sharp dark captures matched the baseline pixel for pixel.

All 100 focused Qt cases passed. The additional case checked frame and
control geometry, bounds and keyboard focus at 320 × 220. The CLI flag
started in a scoped Qt process. QML lint and whitespace checks passed.
Private Wayland covered 18 panels and the launcher at four scales with
output rotation. The full 177-test suite reproduced the two recorded
Island notification failures and three skips.

# Previous round — Deploy the reviewed shell redesign

- **Round** `shell-redesign-rollout`
- **Status** Deployed and verified on the notebook. Physical acceptance is open.
- **Comparison base** `e31883a9cc9dfd413327b23af282dc373c4e9298` on `main`
- **Installed comparison** First rollout at `b338734`, with observed file differences to reconcile.
- **Delivery** Deployment record published on `main`.
- **Next action** Try the deployed controls on the notebook. Record physical network, hardware and real-application findings against the review matrix.

## Owner instruction and authorization

> se elas estiverem prontas, aplique e continue o trabalho com a próxima janela de cinco horas.

The request authorizes deployment of the reviewed MyArch shell changes and
continuation of bounded design rounds. The installed shell remains the
rollout boundary.

## Plan

Compare runtime files with the installed baseline and preserve local
differences. Verify the reviewed commit with focused Qt tests and exercise
the exact reconciled tree, including atomic hot reload and rollback, in a
private compositor. On success, atomically exchange the notebook shell with
a staged copy and preserve the complete previous tree. Verify the installed
hashes, reload log, shell IPC, panel placement and active session state.
Restore the prior snapshot if the installed shell fails verification. Then
resume the next bounded design round and record the remaining physical checks.

## Readiness checkpoint

The candidate contains 23 reviewed runtime files from `e31883a`. Fifteen
installed files matched the first rollout. Seven others matched the earlier
revision preceding the icon and typography refresh. The Resource panel
had one local selection fix, whose intent is covered by the current explicit
PID retention and reset logic. The staged tree starts from the installed
snapshot and keeps files outside the manifest.

All 99 focused Qt cases passed. The exact staged and installed snapshots
completed atomic hot reload, rollback and reapplication in private Wayland.
The staged candidate then passed 18 panels and the launcher at four scales,
including output rotation. The launch helper requested local sudo
authentication. The full 177-test rollout suite finished with the two
recorded Island notification failures and three skips.

## Deployment, verification and recovery

The notebook runs the 23 updated files from the `e31883a` rollout. The
first exchange completed, but a theme IPC check sampled an empty reply
during a reload and triggered rollback. The initial installed hashes were
restored. The verifier then waited for the theme IPC to return a settled state.
The retry passed the installed hash comparison and live checks for the
launcher, Wi-Fi, central menu, shortcuts, notifications, power, recording
and tray. The 34 px bar returned, theme and active interfaces matched
baseline, and Hyprland configuration diagnostics remained clear.

The pre-rollout shell resides in
`/usr/local/share/myarchlinux/design-backups/shortcut-window-uxse9w3y/straight-bar`.
Preserve later changes and compare the installation before rollback. Use
the [atomic exchange and reload procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with that snapshot's parent and `names = ('straight-bar',)`. Allow the
theme IPC to settle and verify the bar and launcher after exchange. The
initial rollback used the same file manifest and verified all restored hashes.
Physical Wi-Fi, hardware and real-application routes remain in the
[acceptance queue](../visual/straight-bar/redesign-review.md#physical-acceptance).

# Previous round — Cross-shell fixture review

- **Round** `shell-fixture-review`
- **Status** Cross-shell fixture review complete. Physical acceptance is open.
- **Comparison base** `438061bd07cde7c8a3b1d1fc577f6c29a559fbca` on `main`
- **Published plan** `fcd907b81ccf29e1605c14eda86cf28cb21a5464` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Use the physical acceptance matrix to review notebook interaction, starting with Wi-Fi guest and institutional access when a suitable network is available. In the laboratory, reproduce any owner findings at the matching scale.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Check the standalone panels and launcher in all six curated appearance
variants at 1100 × 620 and 320 × 220 logical pixels. Record the resulting
coverage and compare a small set of representative captures. Fix a bounded
in-scope issue if found and repeat the affected checks. Summarize which
workflows still need a physical session and publish the checkpoint before
the current five-hour window renews.

## Result and verification

The [review matrix](../visual/straight-bar/redesign-review.md) covers 22
standalone panels and the launcher across six curated variants at 1100 × 620
and 320 × 220, for 276 checks. Each profile also exercised package review focus
and the shutdown confirmation return path. The compact capture menu now fits
all four choices and captions at 320 × 220. The final matrix passed after the
adjustment. The focused Qt suite passed 99 cases, including the compact row
bounds regression. QML lint and whitespace checks passed.

Private Wayland verified 18 panels and launcher placement at scales
1, 1.25, 1.5 and 2, plus output rotation. The completed 177-test run on
the review base reproduced the two recorded Island notification failures
and three skips. The full-suite repeat for the compact capture adjustment
received SIGTERM during the Island preview. The focused suite, visual
matrix and private Wayland checks ran on the adjusted revision.

Institutional Wi-Fi, captive portals, real application notifications and
tray items, recording and notebook hardware remain in the physical
acceptance queue.

# Previous round — Status tray redesign

- **Round** `status-tray-redesign`
- **Status** Status-tray refinements verified in the visual laboratory.
- **Comparison base** `56edab1c495db8ec52c8cf5a78aa0f5d3191137f` on `main`
- **Published plan** `1ac46ba7c273ad9835eec7f11d36e03ffe84f671` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Run a cross-shell review of the redesigned surfaces with the curated theme pairs and compact and wide fixtures.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Use the shared title and focused-row treatment in the system tray. Make
keyboard entry, list movement, activation and context menus discoverable.
Preserve the selected item as StatusNotifier items change and skip
unavailable rows. Keep the current adapter and context-menu anchor, and add
inert examples to the standalone preview. Verify empty, unavailable and
populated states, keyboard and pointer paths, and private Wayland placement.

## Result and verification

The [status tray](../visual/straight-bar/status-icons.md#status-tray-refinement)
supports keyboard focus, arrow and endpoint navigation, activation and
context-menu shortcuts. It retains selection by ID, skips unavailable rows
and focuses a populated list when items arrive. The standalone preview adds
inert examples. The native StatusNotifier menu anchor still uses the row.

The focused Qt preview passed all 98 cases, including asynchronous population,
disabled rows, right-click, keyboard menus, fixture activation and inventory
reorder. Lint and whitespace checks passed. Private Wayland covered 18
panels and the launcher at scales 1, 1.25, 1.5 and 2, including the tray
and output rotation. The full 177-test suite reproduced the two recorded
Island notification failures and three skips.

# Previous round — Power and level feedback redesign

- **Round** `power-level-osd-redesign`
- **Status** Power and level feedback verified in the visual laboratory.
- **Comparison base** `94ecd76828515bc63e06886417f041526275bd96` on `main`
- **Published plan** `e53fecc1c0f94249826166b15b9a543810314183` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Refine status-tray keyboard navigation, unavailable rows and the standalone example, then review remaining cross-shell consistency.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Refine the native power panel and use it for the F4 fixture. Keep charge and
source visible while the control area scrolls, label the power profiles and
differentiate focus from the applied selection. Preserve existing
capabilities, threshold behavior, and the extra action menu. Improve the
brightness and volume OSD's feedback at compact widths while preserving the
slider appearance, timing and click-through behavior. Verify battery and AC
fixtures, keyboard and pointer actions, and private Wayland presentation
with existing helper interfaces.

## Result and verification

The [power window](../visual/straight-bar/power/README.md#power-panel-refinement)
keeps battery, source and charge status above the scrolling control area.
The three profile labels differentiate the applied state from keyboard
focus. The F4 preview uses the native panel with inert battery and AC
examples and preserves profile and threshold choices across them. The
[OSD](../visual/straight-bar/osd/README.md#level-feedback-refinement) wraps
status messages while preserving the track, handle, timer and IPC behavior.

The focused Qt preview passed all 98 cases, including compact power focus,
profile and threshold operations, the AC example and full error feedback.
QML lint and whitespace checks passed. The private Wayland probe passed 18
panels and launcher placement at scale 1, 1.25, 1.5 and 2, plus output
rotation. The full suite reproduced the two recorded Island notification
failures and three skips.

# Previous round — Capture and recording redesign

- **Round** `capture-recording-redesign`
- **Status** Capture and recording flows verified in the visual laboratory.
- **Comparison base** `32bf8e7c2c2aee568d21398abb37da1fa1fcc9ba` on `main`
- **Published plan** `56788f823ec13efd420975f759218acc27d2df55` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Refine the power window, converge the power fixture on the native layout, and make level OSD feedback readable on narrow displays.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Bring capture and recording into the standalone preview with inert screenshot,
OCR, color and recording actions. Clarify the capture destinations and audio
choices, and show the selecting and recording states provided by the existing
controller. Use the same stop command already used by the keyboard workflow.
Keep one-step audio selection and existing screenshot and clipboard
integrations. Verify compact controls, focus, preview feedback and controller
routing with synthetic data, plus private Wayland placement.

## Result and verification

The [capture preview](../visual/straight-bar/capture.md#capture-and-recording-refinement)
opens from the central menu and F12, with inert image, OCR, color and recording
actions. Capture rows describe their destinations and release focus before
dispatch. The recording panel retains direct audio selection and uses the
controller's selecting and recording states to show the appropriate exit
action. The existing controller and capture helpers are unchanged.

The focused Qt runner passed all 98 cases, including actual preview menu
handoff, screenshot/OCR/color simulation, both recording states and
keyboard and pointer actions. QML lint and whitespace checks passed. The
private Wayland geometry probe covered 18 panels and the launcher at four
scales and verified output rotation. An extended temporary probe supplied
an inert recording controller and verified idle, selecting, recording
and stop. The full suite reproduced the two recorded Island notification
failures and three skips.

# Previous round — Shortcut inventory and agent panel redesign

- **Round** `shortcuts-agent-redesign`
- **Status** Shortcut and agent refinements verified in the visual laboratory.
- **Comparison base** `327d6ac074d8b45b23917f321a85043fcb198e64` on `main`
- **Published plan** `4d4f4e072c9d3ac0bf8748c4f2c4c542424d51d2` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Bring the capture and recording flows into the standalone preview and refine their audio choices and feedback.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Apply the shared heading, framed search and focused row treatment to the
shortcut inventory. Keep long descriptions, key combinations and submap names
readable on narrow displays. Preserve the selected shortcut across inventory
refresh, retain the read-only adapter, and verify filtering and keyboard
paging. Clarify the agent connection and account status and keep sample usage
and simulated actions in the standalone preview. Verify compact scrolling,
focus, private Wayland placement and the source behavior before publication.

## Result and verification

The [shortcut window](../visual/straight-bar/shortcuts/README.md) uses framed
search, wrapping compact rows and a visible submap label. It supports accent
folding and search with or without spaces around the plus sign. Refresh keeps
the selected shortcut when it remains in the inventory. Identical rows remain
separately navigable. The read-only adapter and three-second polling were
preserved.

The [agent panel](../visual/straight-bar/agent/README.md) gives connection and
account status more emphasis, with the disconnected native state showing
only those statuses. Simulated actions, the fixture path and sample usage
remain available in the standalone preview.

All 98 focused Qt cases passed, including shortcut reorder, duplicate rows,
keyboard paging, long labels and both agent states. Lint and whitespace
checks passed. Private Wayland covered 18 panels and the launcher at scales
1, 1.25, 1.5 and 2, plus output rotation. The full suite reproduced the two
recorded Island notification failures and three skips.

# Previous round — Package installer redesign

- **Round** `package-installer-redesign`
- **Status** All three installer routes verified in the visual laboratory.
- **Comparison base** `cca77606e19346e4912a1d7c2830f1314da63886` on `main`
- **Published plan** `98833a067a1666deb7f1f8a503b6cf691b783396` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Refine the compact shortcut inventory and the disconnected and example states of the agent panel.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Apply the shared heading, search and selection patterns to official packages,
AUR and Flatpak, keeping source and selected targets readable in wide and
compact views. Give the review a dedicated view, distinguish selected targets
and resolved operations, and restore focus when leaving it. Keep the
native catalog, recipe and transaction interfaces in place. Exercise the
same view with inert fixture review, including cancellation, blocked
transactions and confirmation. Check keyboard and pointer use, package helper
regressions and private Wayland placement before publication.

## Result and verification

The [installer preview](../visual/straight-bar/installer-menu/README.md#installer-refinement)
uses a dedicated heading for each source, framed search, a marked-target
count and a separate review view. Review displays conflicts before the
operations and keeps its content when the catalog refreshes. Returning
restores query, marks and focus. The standalone preview exercises the same
flow with inert confirmation. The native installer helpers are unchanged.

The focused Qt preview passed 98 cases. Package coverage includes keyboard
and pointer review, cancellation, catalog disappearance, blocked launch and
the separate confirmation. QML lint and whitespace checks passed. The
private Wayland geometry probe passed all 18 standard panels and the launcher.
An extended temporary copy with an inert package helper checked the three
installer routes and review at scales 1, 1.25, 1.5 and 2. The full suite
reproduced the two recorded Island failures and three skips.

# Previous round — Appearance pickers redesign

- **Round** `appearance-pickers-redesign`
- **Status** Theme and wallpaper refinements verified in the visual laboratory.
- **Comparison base** `b756c61e841872dbd12d8e8d247c37c10961a47b` on `main`
- **Published plan** `cfe4bf144f33ca6b98205544449f669674e2858f` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Refine official package, AUR and Flatpak browse and review layouts using fixtures, preserving the existing transaction backend.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Apply the shell interaction patterns to the theme and wallpaper galleries.
Preserve the curated theme pairs, theme application and retry behavior,
wallpaper validation and cached thumbnails. Distinguish the applied item,
keyboard cursor and hover, keep selection by key on collection updates,
and refine the mode controls and compact gallery. Verify both pickers with
fixtures and private Wayland before publishing this round.

## Result and verification

The [appearance pickers](../visual/straight-bar/themes/theme-system.md#picker-refinement)
use a framed search field, an applied check and a separate keyboard cursor.
The cursor follows the same item by key as a collection refreshes. Wallpaper
preparation remains visible until the existing backend returns. The curated
theme pairs and apply and retry flows were preserved. Review uses the
repository preview and the wide and compact fixture captures.

The focused Qt runner passed all 97 cases, including cursor retention, accent
normalization and the fallback after catalog removal. QML lint passed for the
gallery and wallpaper picker. The isolated Wayland runner covered all 18
panels and the launcher at scales 1, 1.25, 1.5 and 2 with output rotation.
The full 177-test suite reproduced the two recorded Island notification
failures and three skips.

# Previous round — Clipboard and emoji redesign

- **Round** `clipboard-emoji-redesign`
- **Status** Clipboard and emoji refinements verified in the visual laboratory.
- **Comparison base** `81571ca15453a43dab2098d8e4b95f59980a56e4` on `main`
- **Published plan** `10ad529f1d3796ccc78bc448a41a37040a83206b4` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Refine theme and wallpaper selection, preserving the curated theme list and the existing wallpaper application pipeline.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Refine the clipboard history and emoji picker without changing storage,
paste dispatch or the emoji catalog. Use framed search, clear selected states
and compact controls. Preserve clipboard selection when the live history
refreshes, and give bulk clearing an explicit choice and a safe initial
focus. Exercise filtering, image preview, copy, removal, confirmation and
emoji navigation with synthetic data and private runtime checks.

## Result and verification

The [clipboard preview](../visual/straight-bar/clipboard/README.md) uses
framed search and a selected-row marker. The live history update preserves
selection by ID while the item remains in the filtered results. Clearing
opens a separate confirmation with **Manter** focused and Escape returns
to search. Existing storage, sensitive event filtering, preview fetching,
copy and paste continue through the same backend calls. The
[emoji preview](../visual/straight-bar/emoji/README.md) uses the shared search
field, keeps category and grid selection distinct from keyboard focus, and
accepts Space from the focused grid.

All 96 straight-bar Qt cases passed. Coverage includes clipboard refresh,
accented search, clear cancellation and confirmation, and emoji keyboard
navigation. Private Wayland loaded a synthetic PNG clipboard preview and
checked the panels at scales 1, 1.25, 1.5 and 2, including output rotation.
QML lint and staged whitespace checks passed. The redesigns are available
in the repository preview.

The full 177-test suite reproduced the two existing Island notification
failures and three skips.

# Previous round — Monitors and resources redesign

- **Round** `monitors-resources-redesign`
- **Status** Monitor and resource refinements verified in the visual laboratory.
- **Comparison base** `c9765bcdce5e0d6da0382d84641ab801dcc064f5` on `main`
- **Published plan** `7cae647069df6690ee88d8acf1cd6bb9b5d8cdc7` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Apply the design rules to the clipboard history and emoji picker, with particular attention to compact search and content previews.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Begin the larger windows pass with monitors and resources. Improve the
distinction between focused and selected outputs, readability of display
controls and draft actions, and resource search, sorting and selection.
Preserve existing output capability boundaries, draft behavior, selection
by output or process ID, and the sampler lifecycle. Validate long output
names, compact controls, live fixtures and private Wayland geometry.

## Result and verification

The [monitor refinement](../visual/straight-bar/monitors/README.md) marks
output selection, keyboard focus and pending drafts separately. Output tiles
retain their identity when connector order changes. Apply and Discard stay
in the header. The [resource refinement](../visual/straight-bar/resources/README.md)
uses the shared search field for process names and PIDs, normalizes accents,
and separates the overview and process list on narrow displays. Sorting
and telemetry updates preserve the selected PID where it remains present.

All 95 straight-bar Qt cases passed, including output reorder, deferred
scale application, accented process search and the tall narrow layout.
Private Wayland covered 18 panels and the launcher at scales 1, 1.25, 1.5
and 2. It exercised a display draft and discard with unchanged layer
geometry, output rotation, and resource sampler start, stop and reopen in
the synthetic fixture. QML lint and whitespace checks passed. Review uses
the repository preview.

The full 177-test suite reproduced the two recorded Island notification
failures and three skips.

# Previous round — Notifications and calendar redesign

- **Round** `notifications-calendar-redesign`
- **Status** Notifications and calendar verified in the visual laboratory.
- **Comparison base** `b70d9297f8e94f387e94f27fbb51eb82b4d93f79` on `main`
- **Published plan** `9d3a88222add55726b28f2a0191bd6772015e817` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Apply the patterns to monitor settings and the resource monitor, preserving runtime capabilities and the current entry points.

## Owner instruction and authorization

> continue as rodadas até chegar perto do fim do limite de cinco horas.

## Plan

Complete the system controls pass with notifications and calendar. Keep
notification operations and privacy behavior, calendar navigation, local date
formatting, and the existing entry points. Refine focus, selection, fixed
controls, empty states and compact layouts in IBM Plex Mono. Verify the
changes with fixtures, private D-Bus and Wayland at representative scales.
Publish the result before starting the next bounded redesign round.

## Result and verification

The [notification preview](../visual/straight-bar/notifications/README.md)
gives the title a full text line, keeps actions within the card in a compact
window, and preserves focus and expansion by ID as notices arrive. Up and
Down move between cards, and numbered actions follow the focused card.
History, quiet mode, archive, link and code handling use the existing
service contracts. The [calendar preview](../visual/straight-bar/calendar/README.md)
separates selected, focused, current and event dates. The month and footer
controls stay outside the scrolling body.

All 94 straight-bar Qt cases passed, including notification insertion while
an entry is open, date boundaries and compact keyboard navigation. Private
Wayland verified the calendar and notification center alongside the other
panels at 1, 1.25, 1.5 and 2. The private D-Bus notification and launcher
fixtures passed. QML lint and the staged whitespace check passed. Review
uses the repository preview.

The full 177-test suite reproduced the two existing Island notification
failures in resize focus and text geometry, with three skips.

# Previous round — Bluetooth and volume redesign

- **Round** `bluetooth-volume-redesign`
- **Status** Bluetooth and volume redesign complete in the visual laboratory.
- **Comparison base** `1c0b1df2e4542d8e11f343905a96afd1bf825d52` on `main`
- **Published plan** `dd1e8439b1a8c2674901fd7b798d89f623af224c` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review the Bluetooth and volume previews, then inventory notification and calendar actions for the next design round.

## Owner instruction and authorization

> continue os trabalhos.

## Plan

Continue the system controls pass with the Bluetooth and volume panels.
Preserve the existing adapter operations, shortcuts, right-click actions and
volume OSD. Apply the shared typography, focus and row hierarchy, keeping
Bluetooth pairing and unavailable states understandable and audio controls
reachable in compact layouts. Check pointer and keyboard paths, shared shell
palettes, synthetic and adapter fixtures, then validate panel placement and
scale in private Wayland. Record comparable previews and the next surface.

## Result, verification and review

The [Bluetooth reference](../visual/straight-bar/wireless/README.md#bluetooth-refinement)
shows the connected marker, device details and removal confirmation. Rows
retain focus by device ID during telemetry and group updates. Up and Down
work across both groups. Pairing starts on **Recusar** for consent prompts
and on the code field for PIN and passkey prompts. Forget starts on
**Manter** and can be cancelled with Escape or Back.

The [volume reference](../visual/straight-bar/volume/README.md) shows the
stacked input, output and per-app controls in IBM Plex Mono. Digital readouts
retain the stored channel level during mute. Device pickers mark the applied
choice independently of keyboard highlighting. The initial focus follows
the available audio controls. Compact scrolling reveals the focused slider
and preserves the fixed header. Bar quick actions, OSD routing and the BlueZ
and PipeWire adapter operations keep their existing entry points.

All 93 straight-bar Qt cases passed, including BlueZ and PipeWire adapter
fixtures, stable Bluetooth focus, passkey validation, removal cancellation,
and compact app slider navigation. Private Wayland passed 18 panels and
the launcher at scales 1, 1.25, 1.5 and 2, and preserved output rotation.
A second private probe loaded a copy of the installed shell and passed the
hot reload to the current components. QML lint and `git diff --check`
passed. Delivery is a repository preview. Physical Bluetooth pairing,
reconnection and audio-device switching remain open.

The full 177-test suite reproduced the two existing Island notification
failures in resize focus and text geometry, with three skips.

# Previous round — Central and session menu redesign

- **Round** `central-session-menu-redesign`
- **Status** Redesigned menus and verification published for preview review.
- **Comparison base** `b3387349b5389fa6091d7ce79e41a8d4a9b3a308` on `main`
- **Published plan** `477374d6281646d73c7d7b5a52f50ba0b9820d30` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review the central and session menus in the preview, then apply the same design patterns to Bluetooth and volume.

## Owner instruction and authorization

> não consigo validar as redes wifi institucionais, mas consegui testar as de casa, tudo certo.
> o launcher também está funcionado.
>
> Ótimo trabalho, continue assim.

## Plan

Carry the approved shell patterns into the central and session menus in the
visual laboratory. Preserve existing routes, keyboard shortcuts and session
capability checks. Refine row alignment, focus, unavailable actions and the
confirmation sequence in both palettes and at compact sizes. Exercise every
existing menu route in fixtures, use private Wayland for the native windows,
and validate logout, restart and poweroff with inert commands.

## Result, verification and review

The [central and session menu reference](../visual/straight-bar/central-menu.md)
records the supported actions and includes light, dark, compact and
before-and-after evidence. The menus use IBM Plex Mono, selection markers,
and focus outlines within the square themed frame. Deferred and unavailable
actions have visible labels, while enabled rows preserve their original
routes. First-letter selection now handles accented Portuguese labels.

Logout, restart and poweroff keep explicit confirmation with **Cancelar**
focused first. The second button names the requested action. Cancellation
returns focus to that action when available. If a capability disappears
during confirmation, focus returns to **Cancelar** and the original request
cannot dispatch. The preview exposes these routes with simulated data.

All 92 straight-bar Qt cases passed, including all available central menu
routes in the fixture, compact keyboard navigation, and capability changes
during confirmation. Private Wayland verified 18 panels and the launcher at
scales 1, 1.25, 1.5 and 2, preserved rotation, and exercised all three guarded
session commands with an inert process. A separate isolated probe copied the
notebook's installed files and passed the transition to the redesigned menu
components by hot reload. QML lint, local evidence links and `git diff --check`
passed. The delivery in this round is the repository preview.

The full suite ran 177 tests. It reproduced the two existing Island
notification failures in resize focus and text geometry, with three skips.

# Previous round — Apply the first shell redesign to the notebook

- **Round** `first-shell-redesign-rollout`
- **Status** Deployed and verified on the notebook. Physical review open.
- **Comparison base** `1c25f1b89d380d3522bc7fc4893092f05a0865fd` on `main`
- **Published plan** `2ecbdc82e65af8a156b17a57c8421b8717e591d2` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Review typography on the notebook. Continue the next design round with an action inventory for the central and session menus.

## Owner instruction and authorization

> você já consegue ir aplicando as alterações?

The [standing owner authorization](CHATGPT.md#standing-owner-authorization)
covers this requested MyArch deployment and verification.

## Plan

Apply the first shell design pass to the installed Quickshell session on the
notebook. Reconcile launcher, bar and Wi-Fi dependencies with the installed
tree. Preserve local differences and user state. Test the exact staged tree
in a private compositor. Use the existing atomic snapshot exchange procedure
with an administrative prompt and a complete recovery copy. Verify live
reload and the launcher and Wi-Fi entry points through the project IPC.
Keep actual guest and institutional network association as physical review.

## Result, verification and review

The notebook uses IBM Plex Mono in the bar, launcher and Wi-Fi. The bar keeps
the installed 34 px height. The Wi-Fi window uses the session's NetworkManager
adapter, including the portal observer and saved institutional profile path.
The rollout reconciled 23 shell files and left the runtime tree's other files
in place. Live checks compared the installed hashes, confirmed the running
Quickshell had reloaded, opened and dismissed the launcher and the 320 × 394
Wi-Fi panel by IPC, and verified the active theme, active network interfaces
and Wi-Fi observer. Hyprland reported no configuration errors.

The first live reload rejected new inline QML types and retained the prior
configuration. Regular QML components fixed that transition. Private Wayland
reproduced the original installed version using its verified file hashes,
then passed the atomic hot reload to the new components. The next live
reload exposed a panel height binding loop. The Wi-Fi host now supplies the
height available on the output independently of the panel's preferred size.
The final live reload and panel checks ran without those QML errors.

All 91 straight-bar Qt cases and the private NetworkManager D-Bus event test
passed. Private Wayland passed 18 panels and the launcher at scales 1, 1.25,
1.5 and 2, preserved output rotation, and checked for the height regression.
The isolated snapshot exchange and rollback restored all 19 paths from the
original rollout rehearsal. QML lint and `git diff --check` passed.
Physical notebook appearance, guest sign-in and institutional association
remain to be verified.

The owner confirmed the launcher and household Wi-Fi during normal use. They
could not validate institutional Wi-Fi. Real guest sign-in also remains open.

## Recovery

The complete pre-rollout snapshot is
`/usr/local/share/myarchlinux/design-backups/shortcut-window-jh6ftx2s/straight-bar`.
The two subsequent exchanges retained the intermediate trees separately.
Compare the installed tree with the snapshot and keep later changes before a
rollback. Use the
[atomic exchange and reload procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with the pre-rollout backup directory and `names = ('straight-bar',)`.
Verify the running bar and both panel IPC routes after any exchange.

# Previous round — Bar, Wi-Fi and theme authoring

- **Round** `bar-wifi-design-and-theme-authoring`
- **Status** Repository preview and design guidance complete. Physical review open.
- **Comparison base** `00e1d1fddce674528d1214a51fffcde4b94cd840` on `main`
- **Published plan** `3adda538e13de8976f0d83ca39b1bcab7ca98e28` on `main`
- **Delivery** The commit publishing this result on `main`.
- **Next action** Inventory the central and session menu actions, keyboard paths and confirmation states, then apply the shared patterns to those two menus in the visual laboratory.

## Owner instruction and authorization

> então comece a trabalhar.
> Crie uma parte nova no repo para documentar e eu poder continuar o trabalho depois com a mesma filosofia e regras estabelecidas por ti.
>
> Além disso vamos criar um documento skill pra agentes poderem criar temas perfeitamente em nosso SO.
>
> Tudo isso vamos fazendo e aprimorando ao longo do tempo.

## Plan

Bring the launcher’s visual and keyboard rules to the bar and Wi-Fi in the
visual laboratory. Preserve the existing workspace, status, connection and
settings actions and verify the flat layout at normal and compact widths in
light and dark palettes. Establish a design section that explains how to carry
these rules into another surface. Add a repository skill for authoring and
reviewing MyArch themes using the existing directory format and an isolated
review workflow. Keep the curated picker and installed session outside this
round’s changes. Test the affected entry points and record the evidence and
the next design surface.

## Result, verification and review

The [design handbook](../design/README.md) records the shared philosophy and
rules, and points to the launcher, bar and Wi-Fi as reference surfaces. The
[theme-authoring skill](../../.agents/skills/create-myarch-theme/SKILL.md)
uses the same repository resolver as the shell and renders candidates with
temporary slots in a private, offscreen Qt process. The review command checks
variant IDs and resolved modes, reports compatibility and contrast findings,
and emits six captures per variant. The skill front matter validator passed.
The command produced 12 captures for Oráculo and another 12 for a new synthetic
pair. The negative controls rejected invalid TOML, mismatched modes and a
nonempty capture directory. Qt captures cover shell roles. Foot and other
application behavior use their existing integration tests and review paths.

The [bar and Wi-Fi evidence](../visual/straight-bar/bar-and-wifi/README.md)
shows the new focus and open-panel states, compact guest sign-in, and the
current connection style in Oráculo light and dark. All 91 straight-bar Qt
cases passed, including keyboard activation and focus restoration, radio,
hidden, institutional, saved and guest Wi-Fi flows in fixtures. Private
Wayland verified the launcher and 18 panels at scales 1, 1.25, 1.5 and 2,
output rotation, and activation through a disposable application catalog.
QML lint, the generated theme-catalog check and local guide links passed.
The full 177-test suite reproduced the two existing Island notification
failures in child focus on resize and text geometry, with three skips.

Delivery is in the visual laboratory. Use the comparison base for the earlier
design. Review the notebook display, real captive portals and institutional
network association separately from the fixture results.

# Previous round — Launcher redesign and shared interaction rules

- **Round** `launcher-design-foundation`
- **Status** Launcher reference complete in the repository. Physical review open.
- **Comparison base** `323a8445370b9d34abe9f31c89fe7dd9821cbf08` on `main`
- **Published plan** `d9d0da9cebce1e774b36372917e1406a37202141` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Review the launcher reference at the notebook's normal scale and apply its established layout and interaction rules to the bar's workspace, clock and status groups.

## Owner instruction and authorization

> começa com o redesign completo de algo, nele já estabeleça as regras para o resto. Leve o tempo que for.

## Plan

Use the launcher as the first complete reference surface. Keep the square
centered panel, theme palettes and existing application catalog. Establish a
clear input, result list, keyboard controls and feedback for empty, loading and
failed states. Improve search ordering and support Portuguese accents. Verify
key and pointer selection, long labels, compact layouts, catalog updates and
actual activation in a disposable profile. Apply IBM Plex Mono to the reference
surface and use shared QML measurements and styles where the design is ready to
reuse. Render the design in light, dark and compact conditions. Record the
interaction and visual rules the other panels should follow. Delivery is a
repository preview with an isolated runtime check.

## Result, verification and review

The [launcher guide](../visual/straight-bar/launcher/README.md) documents the
shared rules for IBM Plex Mono, input height, alignment, keyboard focus,
selection, hover, feedback and compact layouts. It links the light, dark and
compact captures. The redesign anchors the search as results shrink, ranks
name matches ahead of metadata, folds Portuguese accents, preserves a
selected desktop ID through catalog updates, and separates loading, empty,
retry and activation states. Long names can wrap and identical labels show
the desktop ID as a secondary line. The existing Gio application catalog and
launch helper remain the source of real activation.

All 90 straight-bar Qt cases passed, including search ranking, catalog
updates, duplicate names, retries, long labels, focus, all paired palettes
and compact activation. Seven desktop-entry helper tests passed. Private
Wayland passed the launcher and 18 panels at scales 1, 1.25, 1.5 and 2 and
preserved output rotation. The integrated bar and launcher-only entry points
both matched an accented title from an unaccented query and launched only a
marker in the disposable catalog. The full 177-test run reported three skips
and the two documented Island notification failures. Previously mapped icon
outlines and advances matched before and after the subset update at the default
and a non-default axis combination. QML lint of the changed standalone
components and `git diff --check` passed.

The new panel is in the repository and runs in the standalone preview. Runtime
validation used disposable sessions. The comparison-base commit provides the
previous design for review or recovery.

# Previous round — Monospaced baseline and shell redesign sequence

- **Round** `shell-redesign-baseline`
- **Status** Typography baseline and redesign plan published for review.
- **Comparison base** `85410e0386a7df58b4bcb943aa9d5da7d7e3edc0` on `main`
- **Published plan** `2c3e318f70f8d7477a0d9dbde2e56987a30a5bd1` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Run pass 1 of the redesign in the preview with representative bar, launcher and Wi-Fi states. Review the three compositions before revising shared styles.

## Owner instruction and authorization

> gostei dela, vamos usar.
>
> Como vamos fazer a reformulação da UI?

## Plan

Promote IBM Plex Mono to the design preview default and retain a way to open
the earlier Sans comparison. Resolve the two clipped Wi-Fi captions from the
font comparison within the current layout. Verify the entry points and compact
text in both palettes. Record the accepted typography and propose the order,
scope and acceptance criteria of the broader redesign, starting with the bar,
launcher and Wi-Fi. This milestone covers the shared preview and the plan.

## Result, verification and review

[Decision 0007](../decisions/0007-shell-interface-type.md) records IBM Plex Mono
for the shell redesign. The standalone command opens Mono by default. Use
`--sans` to compare with Plex Sans, and use the comparison-base revision to
review the prior preview. The [compact Wi-Fi render](../visual/straight-bar/wireless/wifi-mono-compact.png)
shows the shorter **Institucional** label and the compact summary of signal and
band at 304 logical px in Oráculo light and dark. The action's accessible
name is still **Wi-Fi institucional**.

The [redesign sequence](../visual/straight-bar/redesign-sequence.md) proposes a
first pass through the three representative surfaces, followed by system
controls and larger windows. The wider Mono clock text also exercises the
existing collision avoidance in compact 12-hour mode. Tests require the clock
to stay centered when it fits and preserve workspace and status clearance when
it shifts. Both preview commands started offscreen. All 88 straight-bar Qt
cases, QML lint and `git diff --check` passed.

# Previous round — IBM Plex Mono UI preview

- **Round** `plex-mono-preview`
- **Status** Repository preview ready for visual review.
- **Comparison base** `f51b48b4808673bc251e923a19dbc94b35e1cc0f` on `main`
- **Published plan** `31feffb473ca23862964a73375e0159aab7f494a` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Review the light and dark comparisons on the target display and decide where monospaced text belongs before adjusting widths or density.

## Owner instruction and authorization

> vamos usar a fonte  mono para testar

## Plan

Use the IBM Plex Mono family already provided by the installed Arch font
package. Add an opt-in typography comparison to the standalone straight-bar
preview. Use the same scale, layout, palettes, and text samples in both
variants and exercise the bar, launcher and Wi-Fi panel. Capture comparable
light and dark states, note any captions that need more room, and verify
preview startup and keyboard navigation. Publish the result for visual review.

## Result, verification and review

The [standalone command](../../README.md#run-the-straight-bar-preview) accepts
`--mono`. It selects the installed IBM Plex Mono for the preview's shared
interface text. The running desktop continues to use its approved typography.
The [comparisons](../visual/straight-bar/visual-coherence.md#monospaced-type-preview)
show the bar, launcher and Wi-Fi in Oráculo light and dark with identical styles
and contents. At 14 logical px the institutional Wi-Fi label measures about
113 px in Sans and 159 px in Mono against a 123 px slot. It remains operable
with the keyboard when the text is elided. Use the regular preview command to
return to Sans.

All 88 straight-bar Qt tests passed, including shared font selection, launcher
and Wi-Fi keyboard navigation at 320 px, and preservation of the Arch glyph
font. The normal launcher command started offscreen in Mono mode. QML lint and
`git diff --check` passed. Physical readability and density review are open.

# Previous round — Wi-Fi window redesign

- **Round** `wifi-window-design`
- **Status** Repository preview complete. Physical acceptance open.
- **Comparison base** `27f8f82252dee0f471aefd889ca91e4ca096d42d` on `main`
- **Published plan** `94786c95700412df1e2573709d76f2f62a709486` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Review the light and dark preview, then validate guest sign-in and a provisioned institutional profile on controlled networks before live installation.

## Owner instruction and authorization

> com isso refaça o design da janela wifi, sinta-se livre refazer do zero, mas não esqueça que temos um minimalismo em filosofia.
> Refine o máximo que puder, tente cobrir 100% das ações, não cometa erro.

## Plan

Use the existing straight-bar visual references and the Wi-Fi portal pilot.
Make the connection and its immediate action legible at a glance. Keep
network selection, radio, scan, hidden networks, password entry and retry,
and saved profile actions accessible with the keyboard. Place addresses,
DNS and per-family connectivity in details. Cover the guest portal path and
the first-use guidance and saved profile path for institutional networks. Check
that selecting a same-name network uses the intended security entry. Reuse the
existing adapters and shell styles. Render light and dark examples and verify
controls at compact sizes. Deliver as an isolated repository preview.

## Result, verification and review

The [wireless guide](../visual/straight-bar/wireless/README.md#redesigned-wi-fi-window)
records the action matrix and links the light and dark renders. The window
keeps the radio switch in its header, exposes the guest portal beside the
active network, and pins hidden-network and institutional access below the
scrolling list. IP, gateway and DNS details wrap and support selection. Password
fields use the same byte and hex rules as supported personal connections and
clear their contents after submission. Forgetting a profile first focuses the
option to keep it. Institutional networks guide first-time setup through the
institution's profile, with a direct link to eduroam CAT.

The list reuses rows by key through signal updates. Association, disconnection
and forgetting use the selected interface, network name and security key. Equal
names with different security remain distinct, and an ambiguous exact key is
reported before the adapter attempts an action. Tab, Enter, Space, list arrows
and Alt+Left cover keyboard use. The compact viewport keeps the focused row in
view after layout settles.

Focused Qt tests exercised the window in synthetic sessions, including compact
pointer use, keyboard traversal, same-name selection and signal updates, portal
actions, hidden-network validation, password retry and profile removal. The
private NetworkManager connectivity fixture passed. The 177-test repository run
reproduced the two documented Island failures and exposed a compact Energy
scroll regression. The compact scroll adjustment is now scoped to radio panels
with the fixed footer. The final standalone straight-bar run passed all 87 Qt
tests, including compact Energy and Wi-Fi. QML lint and `git diff --check`
passed. The isolated Wayland probe
passed all 18 panels and the launcher at scales 1, 1.25, 1.5 and 2 with a
rotated second output. A temporary read-only Quickshell session confirmed the
installed backend can resolve the active entry through the new key. No live
Wi-Fi action was exercised. Preview recovery uses the comparison-base revision.

# Previous round — Wi-Fi study and connectivity pilot

- **Round** `wifi-connectivity-pilot`
- **Status** Repository pilot complete. Physical portal acceptance open.
- **Comparison base** `ee2fee913ec0c2d35c080143f8398efa88d66191` on `main`
- **Published plan** `120e58bf73c0aa82a4701cfe36a5b2c1c304b674` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Test the portal pilot on an operator-controlled guest network with the normal SSH path available, then record actual browser redirection and post-login state before considering installation.

## Owner instruction and authorization

> deixei uma pasta de estudos sobre o wifi em downloads, veja e execute.

Use the guide and companion programs in `Downloads/Omarchy-WiFi-Codex` as
research inputs. Execute the read-only inventory and supplied tests. Adapt the
first connectivity steps to the existing MyArch Wi-Fi panel as an isolated pilot.
The guide calls for separate consent before enabling periodic connectivity checks
on a real system, and comparable measurements before tuning Wi-Fi.

## Plan

Inventory the active radio, driver, installed kernels, NetworkManager backend,
DNS and saved connectivity-check state. Record anonymized observations, including
missing dependencies and deviations from the source study. Reuse the existing
Wi-Fi panel and NetworkManager integration. Read connectivity for the selected
device and IP family by events, share it across displays, distinguish disabled
checks and partial access, and make opening the configured portal URL and
rechecking explicit in the preview. Preserve profiles and transport policies.
Verify synthetic state transitions, stale updates, mock D-Bus behavior and the
panel entry points. Report the remaining physical, throughput and operational
acceptance scenarios separately. Keep the live network configuration intact.

## Result, verification and review

The [Wi-Fi audit](../audits/2026-12-14-wifi-study.md) records the actual Intel
radio, kernel, NetworkManager and DNS stack. Connectivity checks were already
enabled with the Arch endpoint. The passive association sample lasted 30.01 s.
A second sample received all 30 IPv4 gateway replies with p50 2.65 ms and p95
5.64 ms. The supplied offscreen Qt study passed 27 synthetic assertions. A
negative control with one incorrect expectation failed as intended.

The repository panel now shares a single event-driven Wi-Fi model. It reads
addresses, gateways, link DNS and connectivity by family, indicates partial
portals, and offers explicit browser and recheck actions. A read-only headless
Quickshell instance reported full IPv4 and local IPv6 on this notebook. The
private NetworkManager fixture validated disabled checks, partial coverage,
portal URL revalidation, recheck across connection generations and AP roaming.
All 85 straight-bar Qt tests passed. The private Wayland geometry probe passed
all 18 panels and the launcher at four scales, including a rotated second
output. The broader Python runner reported 177 tests, 3 skips and the two
previously recorded Island failures for notification focus on resize and text
geometry. `git diff --check` passed.

The reviewed pilot is in the repository. The active desktop session, network
profiles, endpoint, VPN and connection settings were left intact. For preview
recovery use the comparison-base revision in a separate checkout. A real
portal, controlled LAN throughput and loaded latency remain unverified.

# Previous round — Hyprland shadows for light themes

- **Round** `hyprland-light-theme-shadows`
- **Status** Completed and deployed
- **Comparison base** `67117b06aa18f717d2a81e18473d09571f73a607` on `main`
- **Published plan** `72b7ebdb85cb8371b7df0aedb5c431bd1ad14bc8` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Review the light-theme windows in normal use.

## Owner instruction and authorization

> os temas claros possuem uma sombra extera nas janelas do hyprland? Se sim, remova.

## Plan

The running compositor reports its window shadow enabled. Connect the
existing theme mode to Hyprland's shadow setting, with disabled shadows for
light palettes and the existing enabled default for dark palettes. Save the
mode alongside the published semantic colors so the system theme module can
restore the setting on a compositor configuration reload. Keep older color
files usable. Check switching, reload behavior and failure handling in
isolated tests, deploy the changed files with backups, and verify the current
light theme and a dark/light switch in the live session. Publish recovery and
results.

## Result, verification and recovery

Hyprland reported `decoration:shadow:enabled = true` on the active Veredas
Light theme before the change. The theme adapter now publishes its validated
mode and sets the shadow with the border update. Light mode disables the
shadow, while dark mode enables the previously configured shadow. The system
theme module reads the saved mode on reload and leaves its default in place
for older palette files without a mode.

Fifteen theme tests and three browser adapter tests passed. The private
Hyprland configuration probe passed theme switching, both light and dark
shadow values after configuration reload, and its existing override and
recovery checks. Its Quickshell log also reported a `BarPanelSurface`
implicit-height binding loop during startup. In the live session, the theme
IPC switched from Veredas Light to Veredas Dark and back, reporting the
Hyprland adapter applied for both. The effective shadow setting was true
on dark and false on light. Veredas Light is active. The installed helper
and system theme module matched the reviewed repository copies.

The prior installed files are preserved in
`/var/backups/myarch-shadow/light-f_asrmto/`. To recover the previous
behavior, compare each saved file against the installed file and preserve
subsequent edits, then restore `straight-bar/apply_theme.py` and
`hyprland/defaults/theme.lua` to their corresponding paths below
`/usr/local/share/myarchlinux/experiments/visual/`. Reload the compositor
configuration and reapply the active theme. Personal Hyprland design modules
load after the system theme module and can override its reload setting.

# Previous round — Visual coherence across the straight bar and shell surfaces

- **Round** `shell-visual-coherence`
- **Status** Design pass completed and ready for visual review
- **Comparison base** `813b895a4bd88c28d9e7cb7bffdc37e8189509a7` on `main`
- **Published plan** `b027dd998bd7e4b8cdcd429069b1011c716c4e06` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Review the light comparison and dark preview, then take the appearance pickers and package windows into the next design pass.

## Owner instruction and authorization

> vamos fazer uma série de refinações no design geral do sistema agora.
> Revise as logos as logos da bar e janelas/menu e veja como podemos deixar-los mais bonitos, atualmente parecem pouco coerentes e não seguem a mesma ordem. A mesma coisa para as fontes e espaçamentos das janelas, que as vezes parecem quebradas e poucos coerentes.

This first design round covers the project-owned straight bar, its central,
capture and session menus, and the shared layouts used by shell windows.
The owner authorized visual refinements. Use the fixture and isolated
Wayland previews for review under the straight-bar design decision.

## Plan

Review the owner references, deployed typography and current QML, and capture
a representative baseline. Use one rounded icon family for equivalent system
actions, preserve the Arch mark and existing application artwork, and align
related menu groups with the established bar order. Define a small set of
shared text sizes, row and header alignment, and spacing. Apply them to the
central and session menus, the launcher, and shared or representative status
and utility surfaces. Preserve navigation, controls, theme colors and fit on
compact outputs. Check icon coverage, run the existing fixture and geometry
checks, compare light and dark captures, record remaining design work and
publish the result.

## Result, verification and review

The [visual review](../visual/straight-bar/visual-coherence.md) records the
source findings, font provenance and light and dark evidence. A shared
Material Symbols Rounded vocabulary gives capture, appearance, system and
status actions consistent glyphs. Configuration follows the bar order.
Common title, row, search and selection components align IBM Plex Sans text,
icon slots and padding. The bar keeps the Arch mark and adjusts the clock
position only when it needs clearance. The session list accounts for its
footer, and the monitor diagram reserves two lines for display names.

`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed all 84 Qt Quick cases. Checks cover the revised settings order,
capture glyphs, menu focus and confirmation, Wi-Fi password form geometry,
monitor labels and the compact 12-hour clock with a battery. The font's
character map contains all 41 code points named by the shared icons, with
all 48 original mappings and variable-font axis defaults preserved.

`python tests/wayland/straight_bar_scale_geometry.py --labwc-root PATH --notification-fixture`
passed on an extracted Labwc tree with a nested Hyprland session, disposable
D-Bus and test data. All 18 panels and the launcher fit at scales 1, 1.25,
1.5 and 2. The probe also checked dismissal, menu-to-confirmation routing,
notifications and a rotated second output. The last caption-size correction
was verified by repeating the Qt fixture suite. `git diff --check` passed.

The [comparison](../visual/straight-bar/visual-coherence-comparison.png) and
[dark preview](../visual/straight-bar/visual-coherence-dark.png) were reviewed
at their native logical size. The delivery is in the repository preview.
Physical-seat review and live installation are pending. Recovery for the
preview is the comparison-base revision recorded above.

# Previous round — Live Helium theme integration

- **Round** `helium-theme-sync`
- **Status** Completed and deployed
- **Comparison base** `c49315208ab70f00b875797db377fc4a31add9a1` on `main`
- **Published plan** `0e03cb70bd39c6d561e9235fcd456bbc1f3f38dc` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Review the Helium interface while switching themes with the existing picker.

## Owner authorization

> sim

The owner confirmed live color synchronization through a managed policy after
being told that it applies to all Helium profiles on the machine and locks
manual theme color selection while active.

## Plan

Opt this account into a Helium adapter that applies the accepted MyArch accent
after a successful theme change. A root-owned writer accepts only an RGB hex
value and changes a single policy file in the existing Chromium policy
location. Give the notebook's theme user a command-specific sudo rule for
that operation only. Refresh a running normal Helium session as the desktop
user. Report browser failures independently from the desktop theme result.
Test the privilege boundary and theme transaction before installation. Then
seed the current accent, test the live theme switch and restore the original
selection. Document and verify recovery and publish the delivery.

## Result, verification and recovery

The account opted into the [Helium adapter](../../experiments/visual/straight-bar/browser_theme.py).
It publishes the accent after theme acceptance and refreshes the installed
Helium browser as the session user. The root-owned
[policy writer](../../tools/set-browser-theme-policy.py) owns a single setting
in `/etc/chromium/policies/managed/myarch-theme.json`. The validated sudoers
drop-in permits a six-digit lowercase RGB argument to that writer.
Policy removal requires a separate administrative command.

Three browser adapter tests and thirteen existing theme tests passed. The
isolated writer check covered invalid arguments, symlinks, unrelated content,
atomic replacement, identical colors and removal. The theme test checked
transaction ordering and failure isolation. The closed-session test verified
that saving an accent leaves the browser closed. On the notebook, `visudo`
accepted the installed rule and `sudo -n -k` verified its argument boundary.
The installed publisher, adapter and writer matched their repository copies.

`python -m unittest discover -s tests -v` ran 173 cases in an isolated audio
runtime before the closed-session case was added. It reported the two known
Island failures, notification child focus on resize and the Noto Sans font
expectation in notification geometry. Three Minflair cases were skipped for
missing audit prerequisites. The focused rerun included the closed-session
case, and `git diff --check` passed.

The running Quickshell theme IPC switched from Veredas Light to Lula Light
and back. The policy reached `#b62a3e` and then `#537b3f`. Both calls reported
`Helium: applied` and the original browser process remained alive. The
session ended on Veredas Light. The separate pilot captures record the
rendered colors in a disposable profile.

Review against the published plan confirmed that the opt-in defaults to off,
the write is confined to the MyArch color policy, and the refresh uses the
desktop user. Ready for normal use on the verified Helium installation.

The [browser integration guide](../visual/straight-bar/themes/browser-integration.md)
documents disabling and removing the managed color. The previous installed
theme helper is in
`/var/backups/myarch-browser/helium-theme-jm1becxf/apply_theme.py`.
The previous opt-in settings are in
`~/.local/state/myarchlinux/backups/helium-theme-xh9l8awb/theme-integrations.json`.

# Previous round — Browser theme integration study

- **Round** `browser-theme-pilot`
- **Status** Private verification complete. Deployment approved in the following round.
- **Comparison base** `9eea859dc2e7f97a65f914a88c6ef341b3177381` on `main`
- **Published plan** `83e69584d14abda41bb6c08c5d0201df41459806` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner chooses between live managed colors and continued manual browser appearance.

## Owner instruction

> agora vamos fazer a integração dos navegadores com os temas do arch. Como podemos fazer isso? Como o omarchy faz?

## Plan

Inspect the current Omarchy theme scripts and the notebook's browser and
theme adapters. Verify whether Helium accepts Chromium's policy and whether
the interface recolors when the policy is refreshed in a private profile.
Compare that with the unprivileged startup color. Use a private Wayland
server and a temporary policy mount for verification. Document the observed
behavior and the recommended MyArch integration, including the scope of the
browser policy and the distinction between browser appearance and website
preferences. The private study precedes a decision on whether the live
browser should let MyArch manage its appearance.

## Result and review

The [browser integration study](../visual/straight-bar/themes/browser-integration.md)
pins Omarchy Quattro's scripts and records the Helium 0.22.7.1 experiment in
a disposable profile with a private system policy mount. The Linux Chromium
`BrowserThemeColor` policy recolored the running window from Lula red to
Veredas green and restored the clean profile's default color when removed.
All refresh calls exited successfully. The temporary Chromium startup flag
did not update the theme reliably on a populated profile.

The browser process sandbox remained enabled inside an offline filesystem
and network namespace. No system policy, personal profile, browser default,
or installed package was changed during the pilot. `git diff --check` verified
the repository changes. The following round records approval of the managed
policy and live deployment.

# Previous round — Center Omaview on its opening monitor

- **Round** `omaview-responsive-window`
- **Status** Completed and deployed.
- **Comparison base** `9736bbe170d5f2c07c8d2b3c96d07d4391f99473` on `main`
- **Published plan** `07408aa009ce822f9225f8875bbc5c5eb6f8eab2` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Open an image normally and review the spacing on any additional physical output.

## Owner instruction

> vamos fazer o omaview abrir centralizado na tela. Defina o melhor tamanho, e lembre-se que deve funcionar em todos os tamanhos de telas e monitores.

## Authorized plan

Add a named Hyprland rule for Omaview's native window class. Use a centered
floating window sized relative to the opening monitor in logical pixels,
with a ceiling for large desktops and space around the viewer. Verify that
the installed Omaview accepts the compositor geometry after loading small
and large photos. Exercise compact, large, portrait and scaled virtual
outputs, including opening on a second monitor. Back up and replace only the
installed window rule module, reload Hyprland, check configuration errors
and the live window, and publish the result.

## Result, verification and recovery

The [window module](../../experiments/visual/hyprland/defaults/windows.lua)
matches Omaview's native class and applies floating mode, 78% of the opening
output's logical width and height, and a 1600 × 1000 logical pixel ceiling.
Hyprland centers the initial window in the usable area. The compositor rule
applies to newly opened windows and keeps the initial size independent of
the photo dimensions. It leaves the viewer's native zoom and fullscreen
controls available.
[Hyprland size and placement rules](https://wiki.hypr.land/0.57.0/configuring/core/rules/window-rules/).

The installed Omaview 0.1.2 was tested in nested Hyprland 0.57.2 with two
virtual outputs, a 44-pixel top reservation, different output offsets and
small and large test images. GIO also opened a test PNG on the first output.
The window stayed on the output selected before launch and was within two
logical pixels of the usable-area center in the tested cases:

| Logical output | Scale | Opening window |
| --- | ---: | --- |
| 640 × 480 | 2 | 500 × 374 |
| 1280 × 720 | 1 | 998 × 562 |
| 1920 × 1080 | 1 and 2 | 1498 × 842 |
| 720 × 1280, rotated | 1.5 | 562 × 998 |
| 3440 × 1440 | 1 | 1600 × 1000 |

Nine Hyprland Python tests, Lua syntax and `git diff --check` passed. The
installed module matches the checkout and the live reload reported no
configuration errors. Opening a fresh PNG through GIO on the live notebook
produced the centered 1498 × 842 window on its 1920 × 1080 output. The test
closed its own window.

The previous system module is backed up at
`/var/backups/myarch-hyprland/omaview-window-h7l1amqa/windows.lua`. To roll
back, compare and preserve later edits, replace the installed module with
the saved file through a staged rename, then run `hyprctl reload` and
`hyprctl configerrors`. An account can also disable only this window rule
using its [personal window rules](hyprland/windows.md).

# Previous round — Install Omaview as the image viewer

- **Round** `omaview-image-defaults`
- **Status** Completed and installed.
- **Comparison base** `508ff828f827e4ea3258393889eb816b3f4a01dc` on `main`
- **Published plan** `928272f4df10523790f0d3b4f7f3019e3114a4f8` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** Open an image from Nautilus in the normal desktop session.

## Owner instruction

> vamos instalar o omaview e definir ele como nosso viewer de imagens para para os arquivos que ele suporta

## Authorized plan

Build Omacom Omaview v0.1.2 from the release archive checked against the
Omarchy packaging checksum and the pinned tag. Use the current Arch Qt
libraries and install the official additional Qt image codecs. Stage a local
pacman package without adding an Omarchy repository or running an upstream
installer. Limit its desktop entry and user defaults to image MIME types
supported by the installed build, including verified MIME aliases. Back up
the user's MIME settings and preserve other defaults. Check representative
decoders, XDG registration and a real graphical open in private Wayland.
Record the installation, verification and recovery and publish the result.

## Result, verification and recovery

The notebook has the local pacman package `omaview 0.1.2-1` and the signed
Arch package `kimageformats 6.33.0-1`. No other package was installed or
upgraded. The Omaview source was the upstream MIT release at
`4cd158ea43a6e63ae37d69fdc286fda03c5e7902`, with archive SHA-256
`d118f15c28a049e38cf03758ca355e4b8157a9704afc6df994be25d93fd1e0d1`
from the Omarchy package recipe. It was built with CMake and Ninja in a
temporary directory against the currently installed Qt 6.12.1. The package
contains the upstream binary, icon and MIT notice. Its desktop entry retains
the native Exec command and publishes only image MIME types. No Omarchy
package repository or upstream installation script was used.
[Omaview release](https://github.com/omacom/omaview/tree/v0.1.2) ·
[Pinned upstream packaging recipe](https://github.com/omacom/omarchy-pkgs/blob/17ae683e93d98c4bdf34085b517625fcc7f0ff13/pkgbuilds/omaview/PKGBUILD)

The user's XDG defaults select `omaview.desktop` for the 18 image types in the
upstream desktop entry plus the current shared MIME entries for ICO and PGM,
and compressed SVG. Both the existing keys and 33 queried non-image defaults
were preserved. The formats tested with Qt's decoder were JPEG, PNG, GIF,
WebP, BMP, TIFF, SVG, SVGZ, ICO, TGA 2.0, PPM, PGM, PBM, XBM, XPM, HEIF,
HEIC, AVIF and JPEG XL. The installed Qt plugin decoded an uncompressed
24-bit TGA 2.0 fixture and rejected the RLE-compressed version of the same
image. No generic gzip or plain-text types were associated.

All 21 image rules resolved to Omaview via `xdg-mime query default`. A clean
headless Cage session launched PNG, AVIF, HEIC and JPEG XL through `gio open`
using the deployed settings. The captured window showed the expected image
pixels for all four. `pacman -Qk omaview` found every installed file.
Upstream UI and CLI suites passed. The upstream backend suite had 37 passes
and one failure in `sidecarsAreFoundBesideTheVideo` where subtitle files were
returned in a different order. A retry with `LC_ALL=C.UTF-8` reproduced it.
This installation changes image defaults only.

The MIME file, original effective defaults and local package are saved under
`~/.local/state/myarchlinux/backups/omaview-2oukh2lg/`. To restore the old
default viewers, compare the live MIME file with that backup and restore the
saved entries for these image types while preserving later changes. Once no
default or user workflow needs Omaview, remove the `omaview` package with
`pacman -R omaview`. Keep `kimageformats` until its other consumers have
been checked, since Qt applications discover it at runtime.

# Previous round — Centered MyArch login screen

- **Round** `greeter-centered-clock`
- **Status** Completed and deployed. Physical review is pending.
- **Comparison base** `0a44db44fb8ce2e95d7f97fe26f5d2b4758e3563` on `main`
- **Published plan** `629e6c6d58b4e2d9ff9f555124d2e635111c811f` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** At the next local login, review the active theme and PAM-to-Hyprland transition. Verify restart and shutdown when a power cycle is intended.

## Owner instruction

> Deixei a um novo design para a tela de lofin em Downloads.
> Vamos trocar a nossa por ela, vamos fazer com que a fonte seja a do sistema e vamos implementar os botões de desligar e reiniciar lá também.
>
> Além disso a animação de login será o pontinho do relógio expandindo para toda a tela.
> A tela de login deve seguir o ultimo tema aplicado.

## Owner clarification

> lembre-se de que a tela de login é somente a parte preta de dentro os texto de "Ver erro, Entrada, layout" não devem aparecer

## Authorized plan

Use the owner's `login_ponto_coral_final.png` reference. The fullscreen layout
centers the clock and understated login line. The controls outside the dark
canvas are reference preview controls. Use the system interface font and the
existing persistent greeter palette for the surface, clock, separator and
controls. Show restart and shutdown as separate keyboard-accessible controls
with confirmation. Expand the clock dot after successful authentication and
send greetd the existing desktop command once the dot covers the screen.
Verify keyboard, power dispatch, theme reload, and greetd protocol in isolation.
Back up the installed files and deploy for the next login without restarting
the active session or exercising the real power commands during verification.

## Result, verification and recovery

The deployed design uses only the reference's inner canvas. The clock and
input are centered, with two separate power buttons in the lower right and
account switching in the lower left. The clock uses IBM Plex Sans Italic.
The existing greeter palette provides the background, text, field and accent.
The reference file was inspected locally with SHA-256
`b2e268f801fa54dd89b6114a1f86666476e6172bea99cf080e75d72c3db7d320`.
[Private dark and light captures](../visual/greeter/README.md).

The accent circle animates for 550 ms after authentication succeeds. It starts
at the clock dot and reaches the farthest corner before the launch request.
Qt tests checked the clock spacing, coverage, prompt handling and power
confirmations. The private Cage test checked palette replacement and rejection,
PAM denial and retry, visible and secret prompts, delayed greetd launch and
shutdown/reboot command dispatch through a fixture. The 13 existing theme
adapter tests passed. The broad unittest run exited with status 143 during
the integrated preview after recording the previously known compact
notification-focus failure and three Minflair prerequisite skips. There was
no final suite result. The focused greeter checks were rerun on the final code.

The root-owned runtime view, shell and preview match the repository. The
greeter account can read the active palette and resolves IBM Plex Sans Italic.
Read-only logind queries, made as the greeter account outside its local seat,
returned yes for `CanReboot` and `CanPowerOff`. This verifies query results,
with physical authentication and power execution pending. The greetd service
remained active and the current desktop session continued through deployment.

The old greeter tree is saved at
`/usr/local/share/myarchlinux/greeter-backups/centered-clock-b0mirhml/greeter`.
Compare and save later edits before rollback. Exchange it with
`/usr/local/share/myarchlinux/experiments/visual/greeter` using the documented
[atomic exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery).
The next greeter process opens the restored files. Keep the snapshot and use
tty1 or SSH for recovery if the graphical login fails. No greetd configuration
or power policy change was needed.

# Previous round — Theme-colored image logo for Fastfetch

- **Round** `fastfetch-image-logo`
- **Status** Completed and deployed; physical visual review remains open.
- **Comparison base** `b397c6880f06aa89b41d959839857ba14bb92047` on `main`
- **Published plan** `586a19c` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner can run `fastfetch` in Foot and review the image.

## Owner instruction and authorization

> cheguei a conclusão de que não quero logo com ascii, o que seria bom? um png? com um arquivo de imagem é possível fazer com que a logo mude de cor pelo tema?
>
> Você consegue colocar uma logo em alta qualidade?

The owner requests a high-quality image instead of character art and asks for
it to follow the active theme. The notebook already has the official Arch SVG
in the Arch `filesystem` package. Use it as the runtime source rather than
copying third-party artwork into the repository; preserve its proportions and
trademark declaration. The Arch artwork and trademark policy are documented at
https://archlinux.org/art/ and https://terms.archlinux.org/docs/trademark-policy/.

## Plan

Rasterize the system SVG to a transparent high-resolution PNG tinted with the
current validated theme accent. Cache generated images by source and color;
use the existing ImageMagick dependency. Use Fastfetch's Sixel support in Foot,
and preserve sensible behavior when graphics, the theme, the source, or the
converter are unavailable and when the user overrides the logo or redirects
output. Test theme changes, output protocol, transparency, cache invalidation,
user arguments and private Foot/Wayland rendering. Preserve the installed
configuration and launcher before deployment, document recovery, review and
publish. Physical visual acceptance remains with the owner.

## Result, verification and recovery

The [launcher](../../config/fastfetch/bin/fastfetch) uses the existing
`/usr/share/pixmaps/archlinux-logo.svg` from the installed Arch `filesystem`
package. It validates the theme accent, recolors the SVG fill without changing
the paths or trademark, rasterizes a 512 × 512 PNG with transparent background
using ImageMagick, and caches it under `myarchlinux/fastfetch/` in the XDG cache
home (normally `~/.cache/`), keyed by source bytes and accent. A changed theme is reflected on the next invocation;
an already printed image does not update. No third-party artwork was copied to
the repository. The system SVG and ImageMagick are runtime dependencies for
the image; if either is unavailable or conversion fails, Fastfetch runs without
a logo. A missing theme uses the standard Arch blue.

In an interactive Foot terminal at least 65 columns wide, the launcher uses
Fastfetch's Sixel image protocol. It leaves image selection to explicit caller
logo or config options, and omits the automatic image for redirected output,
unsupported terminals, `NO_COLOR`, and narrower terminals. Fastfetch's own image
cache is disabled to avoid retaining a rendering with old dimensions; the PNG
cache remains. The previous configuration and owner-provided Braille artwork
remain in place for explicit use and recovery.

Nine focused tests passed: palette and logo options, PNG dimensions, color and
transparent pixels for the six paired themes, cache reuse and invalidation,
conversion failure, plain redirected output and Sixel in a pseudo-terminal. An
isolated headless Cage/Foot session rendered the candidate against both a light
green and a dark red palette; captures showed theme-matched images, transparent
backgrounds, intact information and no overlap at the configured font. A PTY
also verified that the installed launcher emitted Sixel. Physical rendering,
resizing and appearance on the owner's display remain to be reviewed.

The full `python -m unittest discover -s tests -v` run used an isolated runtime
and unavailable audio servers. It reported 169 tests, two failures and three
skips: the previously recorded compact notification focus and Island font
family mismatches, and unavailable Minflair prerequisites. The straight-bar
preview passed 84 cases. The full run started before two focused fallback cases
were added; all nine focused cases were rerun after those additions and passed.
`git diff --check` passed. Review found no blocking issue in this change.

The previous launcher was saved at
`~/.local/state/myarchlinux/backups/fastfetch-image-mw07gdv1/fastfetch`.
To restore, compare the installed launcher for subsequent edits, preserve them,
and restore that backup. The configuration and owner artwork were not replaced.
The generated PNG cache can be removed after checking for active consumers; it
is recreated on demand.

# Previous round — Owner-provided Arch logo for Fastfetch

- **Round** `fastfetch-owner-arch-logo`
- **Status** Completed and deployed; physical visual review remains open.
- **Comparison base** `5ffa3e58988c6dea966b6059c9c164f60f71acd7` on `main`
- **Published plan** `3042720` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner can run `fastfetch` in Foot and review the supplied logo.

## Owner instruction and authorization

> vamos usar usar essa:
>
> ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣸⣇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢰⣿⣿⡆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⣿⣿⣿⣿⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢿⣿⣿⣿⣿⣿⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣷⣤⣙⢻⣿⣿⣿⣿⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⠀⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡀⠀⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⠀⢠⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⡄⠀⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⠀⢠⣿⣿⣿⣿⣿⡿⠛⠛⠿⣿⣿⣿⣿⣿⡄⠀⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⠀⢠⣿⣿⣿⣿⣿⠏⠀⠀⠀⠀⠙⣿⣿⣿⣿⣿⡄⠀⠀⠀⠀⠀
> ⠀⠀⠀⠀⣰⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⢿⣿⣿⣿⣿⠿⣆⠀⠀⠀⠀
> ⠀⠀⠀⣴⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⣿⣿⣿⣿⣿⣷⣦⡀⠀⠀⠀
> ⠀⢀⣾⣿⣿⠿⠟⠛⠋⠉⠉⠀⠀⠀⠀⠀⠀⠉⠉⠙⠛⠻⠿⣿⣿⣷⡀⠀
> ⣠⠟⠋⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠙⠻⣄

The owner supplies this exact Braille-character artwork and authorizes its
use in Fastfetch. Preserve its shape and the active-theme color behavior.

## Plan

Store the supplied artwork with Fastfetch color markers, preserving every
Braille character and row. Configure it as a text logo without changing the
information modules or launcher. Verify font coverage, theme accents, plain
output, layout and logo overrides. Back up and compare installed files before
deployment, document recovery, run relevant checks and publish. Physical visual
review remains with the owner.

## Result, verification and recovery

The [user-provided artwork](../../config/fastfetch/owner-arch-logo.txt) is
installed at `~/.config/fastfetch/owner-arch-logo.txt`. Its 13 rows of 28
Braille characters match the instruction above exactly after removing the
Fastfetch `$1` color marker from each line. The existing launcher applies the
current MyArch accent when Fastfetch starts. The configuration, launcher and
information modules otherwise retain their previous behavior.

Focused tests passed for all six paired theme accents, plain output, missing or
invalid theme fallback, alignment and user-specified logo and color overrides.
They checked the presence of every complete artwork row in Fastfetch output.
On the development system, all 33 distinct Braille characters had a width of
one cell according to `wcwidth`, and fontconfig found Adwaita Mono with coverage
for the Braille range. The installed files matched the repository and a live
Fastfetch invocation emitted the artwork in the current theme accent. Actual
physical font rendering and appearance in Foot remain for the owner to review.

The full `python -m unittest discover -s tests -v` run used an isolated runtime
and unavailable audio servers. It reported 165 tests, two failures and three
skips: the previously recorded compact notification focus and Island font
family mismatches, and unavailable Minflair prerequisites. The straight-bar
preview passed 84 cases. `git diff --check` passed. Review found no blocking
issue in this logo change.

The previous configuration is saved at
`~/.local/state/myarchlinux/backups/fastfetch-owner-logo-vdqxp5co/config.jsonc`.
No file existed at the new artwork destination before deployment. To restore,
compare the installed configuration and new artwork for subsequent edits,
preserve any changes, restore the saved configuration, and remove or move the
artwork after checking for other consumers. The previously retained project logo
and theme-aware launcher were not replaced.

# Previous round — Detailed Arch ASCII logo for Fastfetch

- **Round** `fastfetch-detailed-arch-logo`
- **Status** Completed and deployed; physical visual review remains open.
- **Comparison base** `5fa4ff47e22c8c6fabff8853b5e102b671cfdb59` on `main`
- **Published plan** `4203b78` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner can run `fastfetch` in Foot and review the logo.

## Owner instruction and authorization

> não tão minimalista, faça algo mais detalahado e reconhecivel.

The owner requests a more detailed and recognizable Arch logo in place of the
previous minimal mark. Retain the active-theme accent and Fastfetch behavior.

## Plan

Draw an original ASCII rendition with a fuller recognizable Arch silhouette,
its central arch cutout and geometric detail. Preserve the theme color marker
and fit it beside the existing information. Verify the six theme accents,
plain output, fallback, spacing and logo override. Back up and compare the
installed art before deployment, document recovery and publish. Physical visual
acceptance remains with the owner.

## Result, verification and recovery

The configuration selects `arch3`, the detailed ASCII Arch logo already built
into installed Fastfetch 2.72.0. Its recognizable outline, characteristic
cut and central arch offer more detail than the previous sparse wireframe. This
is a change from the plan to draw a new logo: the bundled version met the
owner's request while preserving ASCII and requiring no imported artwork.
The existing launcher applies the active accent to its logo colors on each run;
the information modules remain unchanged. The previous project-drawn logo
remains in the repository and at `~/.config/fastfetch/arch-logo.txt`.

Three focused tests passed, covering all six light/dark accents on the logo and
labels, missing or invalid theme fallback, plain output, spacing and explicit
logo and color overrides. The installed configuration matched the repository;
a live invocation displayed the selected logo with the current theme accent.
Physical visual review in Foot remains open.

The full `python -m unittest discover -s tests -v` run used an isolated runtime
and unavailable audio servers. It reported 165 tests, two failures and three
skips: the previously recorded compact notification focus and Island font
family mismatches, and unavailable Minflair prerequisites. The straight-bar
preview passed 84 cases. `git diff --check` passed. Review found no blocking
issue in this change.

The previous configuration was saved at
`~/.local/state/myarchlinux/backups/fastfetch-detailed-7x0y3wjq/config.jsonc`.
To restore the earlier logo, compare the installed configuration and retained
`arch-logo.txt` for later personal changes, preserve them, and restore the saved
configuration. No personal files or launcher were removed.

# Previous round — Minimal Arch ASCII logo for Fastfetch

- **Round** `fastfetch-minimal-arch-logo`
- **Status** Completed and deployed; physical visual review remains open.
- **Comparison base** `014f5bb01bd60a1a5a63b2ccb0d31b5d1716ddca` on `main`
- **Published plan** `4e7e6c5` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner can run `fastfetch` in Foot and review the new logo.

## Owner instruction and authorization

> agora substitua a logo do arch por outra mais "legal" moderna e minimalista

The owner authorizes replacing the Fastfetch Arch ASCII logo with a more
modern, minimalist interpretation. Preserve the theme-aware accent, information
layout and normal Fastfetch behavior. Design the logo in the repository rather
than importing unreviewed artwork.

## Plan

Create a compact geometric Arch-inspired text mark and configure Fastfetch to
color it with the existing runtime theme accent. Test its rendering and alignment
beside information, all six selected theme accents, color-free output and theme
fallback. Compare and preserve the installed configuration before deploying;
retain the previous configuration and document recovery. Review and publish the
result, leaving physical visual acceptance to the owner.

## Result, verification and recovery

The [project-drawn ASCII mark](../../config/fastfetch/arch-logo.txt) uses a
compact geometric outline and a central arch. Fastfetch reads it from
`~/.config/fastfetch/arch-logo.txt`; the existing launcher supplies the active
accent on every invocation, with cyan as the missing-theme fallback. The art
uses Fastfetch's native `$1` color marker. Keeping the logo in a text file lets
`fastfetch --logo arch` select the built-in logo normally. The information
modules and launcher are unchanged.

The focused Fastfetch suite passed on version 2.72.0. It checked all six
light/dark accents on the logo and labels, missing and invalid theme fallback,
plain output, visual-column separation, and explicit logo and color overrides.
The installed files matched the repository and a live invocation rendered the
new logo in the current accent. Physical review in Foot remains open.

The full `python -m unittest discover -s tests -v` run used an isolated runtime
and unavailable audio servers. It reported 165 tests, two failures and three
skips: the previously recorded compact notification focus and Island font
family mismatches, and the unavailable Minflair prerequisites. The straight-bar
preview passed 84 cases. This broad run began before the final move of the art
to a separate file; the focused suite above was rerun after the final change.
`git diff --check` passed. Review found no blocking issue in this logo change.

The preceding configuration is saved at
`~/.local/state/myarchlinux/backups/fastfetch-logo-oigk9t79/config.jsonc`.
No `arch-logo.txt` existed before this deployment. To recover, compare both
installed files for subsequent changes, preserve any personal edits, restore
the saved config and remove or move `~/.config/fastfetch/arch-logo.txt` after
checking for other consumers. The theme-aware launcher remains in place.

# Previous round — Theme-aware Fastfetch refinement

- **Round** `fastfetch-theme-refinement`
- **Status** Completed and deployed; physical visual review remains open.
- **Comparison base** `e0f918f7183272499233455d8190482d752bcfc5` on `main`
- **Published plan** `3475777b7e879380f97a099896ff9f52a6209e45` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner can run `hash -r` and `fastfetch` in Foot and review the result.

## Owner instruction and authorization

> faça isso, e pegue ou crie uma logo do arch em ascii que possa seguir as cores do tema ativo no momento de execução do fastfetch

The owner authorizes the proposed simplification of CPU and GPU, theme accent
colors, a smaller palette, spacing, battery clarity and an Arch ASCII logo
colored according to the current theme. This supersedes the earlier request to
keep the logo colors unchanged. Preserve the recognizable Arch shape, use the
existing Fastfetch logo where suitable, and avoid importing unlicensed artwork.

## Plan

Read the currently published MyArch theme accent at Fastfetch invocation,
validate it and apply it to the logo and labels, with a usable native fallback
when the theme data is missing or malformed. Keep ordinary Fastfetch arguments
and noninteractive behavior working. Shorten hardware rows using native
format variables, refine spacing and palette circles, and retain battery status.
Keep the source in the repository, preserve installed files before deployment,
verify at least the six selected light/dark theme accents and fallback behavior,
check command output in a terminal and document recovery. Review and publish.

## Result, verification and recovery

Fastfetch's built-in Arch ASCII logo is retained and its two colors, the title
and the keys now use the active MyArch accent. The small
[launcher](../../config/fastfetch/bin/fastfetch) reads the validated accent
from `theme-colors.json` on every invocation and executes `/usr/bin/fastfetch`.
A missing, unreadable or invalid palette leaves Fastfetch's own colors in
place. User-provided arguments follow the defaults, so explicit color options
can override them. Direct `/usr/bin/fastfetch` calls bypass the launcher.
The Bash PATH already includes `~/.local/bin`; existing Bash sessions that
cached the old binary can run `hash -r` or open a new terminal.

The [native configuration](../../config/fastfetch/config.jsonc) uses the built-in
Arch logo, adds top and right spacing, shortens CPU and GPU details, displays
battery percentage and status, and shows five color circles. The built-in
Colors circle mode always emits eight circles, so the five circles use native
custom-format color markers instead. The reference image was not imported.
[Fastfetch Colors documentation](https://github.com/fastfetch-cli/fastfetch/wiki/Modules-Colors)

Three focused tests passed on Fastfetch 2.72.0, including all six paired theme
accents, absent or malformed palette fallback, plain output and explicit logo
color overrides. The installed launcher and configuration matched the repository
copies, and a live invocation emitted the current accent and five circles.
Physical visual review in Foot remains open.

The full `python -m unittest discover -s tests -v` run was interrupted with
exit 143 during the video wallpaper test, so it has no final suite total. Before
interruption, it recorded the previously observed compact notification focus
failure and Island font-family mismatch, three missing Minflair prerequisites
as skips, and 84 passes in the straight-bar Qt preview. The video wallpaper
test passed when rerun with an isolated runtime directory and unavailable audio
servers. No cause for the interruption was established. `git diff --check`
passed. Review found no blocking issue in this Fastfetch change.

The preceding configuration was backed up at
`~/.local/state/myarchlinux/backups/fastfetch-theme-t84yna8r/config.jsonc`.
No launcher existed at `~/.local/bin/fastfetch` before deployment. To recover,
compare both installed files for subsequent personal edits, preserve any such
edits, restore the backed-up config and remove or move the launcher. A Bash
session may need `hash -r` to forget the previous command path.

# Previous round — Fastfetch reference layout

- **Round** `fastfetch-reference-layout`
- **Status** Completed and deployed; physical visual review remains open.
- **Comparison base** `cd7223c0b70f070e97a137b91d467d07880aba4a` on `main`
- **Published plan** `815583e00026117ce38a41be2ec2854477556ac2` on `main`
- **Delivery** The commit publishing this result on `main`
- **Next action** The owner can run `fastfetch` in Foot and review the layout and icons.

## Owner instruction and authorization

> observe referência de fastfetch que eu quero alcançar em Downloads.
> Não mude a logo do arch.

> Comece a trabalhar. Você tem permissão total para fazer tudo. Senha sudo se necessário: [redacted]

The password is intentionally omitted from this public record. The owner authorizes
implementing the observed Fastfetch layout and live deployment. Preserve the
existing Arch logo, including its colors, and leave the bar unchanged.

## Plan

The reference groups labeled, icon-led system, environment and hardware rows,
separated by space, with the user and host above and palette dots below. Use
Fastfetch's native configuration, active terminal palette and detected data;
avoid importing the reference image or personal details. Store the configuration
in the repository and deploy it to the user's Fastfetch config directory after
checking for existing files. Preserve any pre-existing configuration and document
recovery. Confirm the installed Fastfetch version accepts the config, preserves
the default logo, and handles unavailable modules. Verify in an isolated terminal
context and the real user configuration, then review, document and publish.

## Result, verification and recovery

The [Fastfetch configuration](../../config/fastfetch/config.jsonc) groups
system, session and hardware information, uses Nerd Font icons and terminal
palette colors, and ends with palette circles. It keeps the native default
logo and does not load the reference image. Modules without available data
are omitted by Fastfetch. The default logo output with a one-line structure
was byte-for-byte identical with and without the configuration on Fastfetch
2.72.0. A headless run succeeded without diagnostics, and the installed
configuration was byte-identical to the repository copy. Core rows and the
palette appeared in a plain-output check. A pseudo-terminal execution produced
ANSI styling, the expected labels and palette. `fc-match` found Symbols Nerd
Font Mono. Physical appearance and glyph alignment in Foot remain for the owner
to review.

The full `python -m unittest discover -s tests -v` run on Qt 6.12.1 reported
162 tests, three failures and three skips. The compact notification focus and
straight-bar Wi-Fi height failures were previously recorded. The Island
notification geometry test expected Noto Sans and got DejaVu Sans; this run
alone does not establish its baseline. The skips need the pinned Minflair
source or audit binary. These Qt checks do not exercise the Fastfetch config.
The configuration parsed with Fastfetch 2.72.0 and `git diff --check` passed.
Review found no issue blocking this bounded configuration delivery.

There was no user or system Fastfetch configuration at the inspected search
paths. The new file was created exclusively at `~/.config/fastfetch/config.jsonc`;
no prior file was replaced. To revert, compare it for later edits, preserve any
personal changes, and remove or move that file. Fastfetch then returns to its
default configuration. No startup command was added.

# Previous round — Restore the previous top bar

- **Round** `restore-previous-top-bar`
- **Status** Deployed and verified.
- **Comparison base** `6fe7ead1eb635bed65d81cfb80ec7179f571b877` on `main`
- **Published plan** `8a4750ddefbe85d5fcf7c08b6004445b271b5eff` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can use the restored bar.

## Owner instruction

> volte atrás nessas modificações, tudo antes do ultimo prompt.

Restore the bar, menu, shell behavior and visual reference documentation
from the revision before the centered-bar request, `84dae82`. Preserve
the earlier wallpaper and package work. Compare the installed shell with
the current revision, back it up, deploy the previous bar, verify the
running shell and publish the result.

## Result, verification and recovery

The bar, menu, shell, Qt fixture and visual reference index match the
pre-redesign revision `84dae82`. The installed QML files match the
repository and the running Quickshell reloaded under the same process.
The bar and wallpaper surfaces are present, panel, audio and theme IPC
respond, the current theme has no reported error and Hyprland reports no
configuration errors.

The straight-bar Qt suite passed 83 cases and reported the previously
recorded Wi-Fi panel-height fixture failure, also observed at
`84dae82`. The centered layout that was active before this restoration
is retained in
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-9q92r5pp/straight-bar`.
Compare subsequent edits before restoring a snapshot.

# Previous round — Centered Quickshell top controls

- **Round** `centered-quickshell-controls`
- **Status** Deployed and verified.
- **Comparison base** `84dae8216d09c8a94f84f1277756b09fa70ceba8` on `main`
- **Published plan** `e12d309f862b3a5be1d1dace2485fd19e4fab3fb` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can review the centered bar and hover controls on the physical display.

## Owner instruction

> em Downloads tem uma prévia do que eu quero que você faça com o quickshell.
> Só não modifique a logo do arch

The owner confirmed the reference:

> A imagem “fastfetch e blur.png”, com os três controles centralizados no topo

Use the visual file `~/Downloads/fastfetch e blur.png` as the working
reference. The other recent download, `Omarchy-WiFi-Codex.zip`, is a
wireless engineering guide and contains no bar mockup. The image shows
three centered top controls over the wallpaper. Apply that composition
to the existing Quickshell bar. Preserve the Arch glyph, typography and
color treatment, and use the active MyArch palette for the surrounds.
The reference's terminal, hostname, artwork and wallpaper are contextual
and are left outside this change.

Use the existing menu, clock and Wi-Fi controls in the centered
composition. Keep workspaces and secondary controls reachable, including
the existing right-click radio and audio actions. Preserve keyboard
access, theme contrast and panel interactions. Verify the primary layout
and expanded states in Qt and a private Wayland session, then preserve
an installed-shell recovery snapshot, deploy and publish.

## Result, verification and review

The running bar shows three centered capsules for the Arch menu, clock
and Wi-Fi. The original Arch glyph, family, size and palette bindings
were retained. The clock puts active recording and stay-awake indicators
inside its capsule and keeps the date in its accessibility label and
calendar. The active MyArch palette supplies the capsule fill.

Hovering over the Arch button reveals workspaces. Hovering over Wi-Fi
reveals the status controls and resource button when there is room.
The Arch menu provides narrow-screen routes for the tray and agent.
The primary and secondary wireless and audio actions retain their
existing handlers. The empty strip passes pointer events through, and
panel backdrops preserve the button cutouts.
[Quickshell input regions](https://quickshell.org/docs/v0.3.0/types/Quickshell/Region/)

The private Hyprland probe verified dark and light presentation,
symmetrical positioning, hover reveals, Arch menu, calendar and Wi-Fi
handoffs, outside dismissal and both directions of the simulated
right-click radio action. All 85 straight-bar Qt cases passed, including
centered and narrow geometry, the Arch glyph and font, activity
indicators inside the clock, and secondary click signals. The live
Quickshell reloaded under the same process and its installed files
matched the source. A cropped live readback showed three capsules,
with the active stay-awake indicator inside the clock. Hyprland
reported no configuration errors.

The reference SHA-256 is
`1b3759cf51d59887f9abdcd501119e3c2f4cc068e8cb37e3ffb4a1b6572d3b6e`.
The original remains in Downloads and includes another desktop's
personal details, terminal artwork and wallpaper.

## Recovery

The previous shell snapshot is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-7rkua923/straight-bar`.
The intermediate centered layout is retained at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-7pj0tkc1/straight-bar`.
Compare later changes, exchange the installed shell with the appropriate
snapshot using the deployment helper, and touch the watched QML in
both trees. Verify the Quickshell reload through its log and IPC.

# Previous round — Wallpaper gallery loading and transitions

- **Round** `wallpaper-gallery-loading-transition`
- **Status** Deployed and verified.
- **Comparison base** `087f34507ca26a6c6298b86a80c779c7ff972ec1` on `main`
- **Published plan** `e7666f8edeb1d3487a199db0974858e2e1431871` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can browse and switch wallpapers with Super+Ctrl+Space on the physical display.

## Owner instruction

> vamos otimizar o seletor de wallpapers.
> Atualmente as imagens demoram para carregar, além disso falta uma transição para a troca de wallpapers.

The owner authorizes optimizing the live wallpaper gallery and adding a
transition when applying a wallpaper. The gallery currently opens its
folder models on demand and draws previews from the source files. It also
runs a separate image load for selection. The installed assets include
a PNG of about 19 MB, so limiting a rendered tile's dimensions alone
does not remove the cost of decoding the original.

Keep the active theme's entries available between openings, and prepare
small cached previews for the selected item and the visible rows.
Perform generation outside Quickshell using the existing optional
ImageMagick tool, and fall back to Qt previews when unavailable.
Version cached previews by source metadata and bound their storage.
Keep the desktop wallpaper's original source and existing per-theme
selections. Blend the incoming wallpaper over the visible one after
loading, coalescing rapid requests, while retaining desktop video
playback, companions and fullscreen suspension.

Measure original and cached preview loading under the same conditions.
Verify keyboard and pointer selection, invalid media, and interrupted
transitions in tests, then exercise the deployed picker and preserve a
recovery snapshot before publishing the result.

## Result, verification and review

The active wallpaper catalog stays loaded between picker openings. A
background helper prepares the first six previews, then prioritizes the
selected item and viewport on open and during scrolling. Cached files
use the source identity, size and timestamps for invalidation. The
gallery validates the original file on activation and falls back to
Qt image loading if it cannot prepare a thumbnail. The cache is bounded
to 256 files and 64 MiB.

On Qt 6.12.1 with the software renderer, seven paired runs loading the
three installed Lula light files into 380-pixel Qt Quick previews gave
a median 405 ms for originals and 31 ms for cached previews. The files
read by the gallery fell from 21,334,670 to 656,953 bytes. This
measurement starts when the test creates the images and ends when all
three report Ready. Cold thumbnail generation runs ahead of opening
where possible. In a separate private Hyprland session, the warm picker
opened with its selection ready in 84 ms on one observed run.

The desktop now waits for incoming still images or playing videos
and blends them over the visible wallpaper for 280 ms. It retains the
previous layer until the animation completes and applies the latest
pending request after a blend. A failed incoming load keeps the
visible wallpaper. The existing companion intros, loops, audio rules
and fullscreen suspension remain available.

The private Wayland probe verified prewarming, keyboard activation,
per-theme persistence of the original file, mixed red/blue pixels
during a blend, rapid selection, still-to-video and video-to-still
changes, and an invalid image retaining the previous background.
Five wallpaper-focused Python tests passed. The straight-bar Qt run
passed 83 cases, including the new crossfade and existing pointer and
keyboard picker cases. One Wi-Fi fixture asserted a different panel
height. The same failure and values were reproduced on the untouched
comparison revision. Ruff and `git diff --check` passed.

The running Quickshell reloaded the deployed files under the same
process. The live picker mapped and closed on the current output with
three active-theme previews already cached. The saved settings matched
before and after that check. Wallpaper changes were exercised in the
private compositor.

## Recovery

The previous shell snapshot is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-8yg09916/straight-bar`.
Compare later edits before exchanging the installed shell with the snapshot
using the deployment helper. Touch the watched QML in both trees, then
verify the Quickshell reload. The preview cache can be regenerated from
the original files and is independent of the saved per-theme selections.

# Previous round — Touchpad and status icon right-click actions

- **Round** `touchpad-status-right-click`
- **Status** Deployed and verified.
- **Comparison base** `ed80bb24c649a9e9dac0cfb4cc7fcaea1ff708e6` on `main`
- **Published plan** `7c4089970ec9ba1180cf09c4e596edffa4f7559a` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can use the two-finger tap and check it on the physical touchpad.

## Owner instruction

> Vamos implementar para o touchpad usar a configuração de dois dedos para toque direito por padrão.
> Além disso vamos colocar o toque com o botão direito do mouse/touchpad para desligar o wifi e bluetooth ou mutar todo o som do sistema.

The owner authorizes making two-finger tap an explicit system default
and adding right-click actions to the three live status icons. Use
Hyprland's left/right/middle tap mapping with tapping enabled in the
versioned input module. Left clicks and keyboard activation keep opening
the existing panels. Right-clicking Wi-Fi or Bluetooth toggles the
corresponding radio through its existing adapter. Right-clicking volume
toggles all currently available playback outputs through PipeWire, retaining
prior individual mute settings when restoring a group mute. The playback
action leaves input levels and stream-specific controls alone.

Verify the input settings in Hyprland, test both buttons on the status
icons with isolated radios and use private playback outputs to verify mute
and restoration. Exercise unsupported or busy paths. Preserve backups of
the installed input module and shell, reload both in the current session,
verify their effective state and publish the result. Live wireless testing
should permit the connected session to remain online.

## Result, verification and review

Hyprland explicitly enables tapping and sets the default to `lrm`.
The running Hyprland 0.57.2 session reports both options set, recognizes
the notebook's ELAN touchpad and continues to report the personal `br`
keyboard layout. The right mouse button and two-finger touchpad tap use
the same right-click route on the status icons.

Right-clicking Wi-Fi or Bluetooth calls that adapter's existing power
control and leaves navigation to the primary click. Busy, unavailable
or unwritable adapters suppress their shortcut. The volume icon uses
PipeWire to mute every ready playback output. It records which sinks
it just muted, so restoration preserves pre-existing sink mutes. The
restoration list survives a Quickshell reload. The level display confirms
system playback mute and restore.

All 83 focused Qt cases and nine Hyprland configuration tests passed.
A private Hyprland session with an injected pointer verified the
right-click routes, both directions of the simulated radio toggles,
the busy and unwritable guards, and left-click panel openings. Three
real private PipeWire null sinks were all muted. After a Quickshell
reload, restoration left the independently muted sink muted and kept
all three prior volume levels. The live Hyprland reload reported no
configuration errors, and the running Quickshell loaded the updated
shell. Live radio states were read back while Wi-Fi and Bluetooth
remained enabled. Physical tap and live radio switching were not
simulated on the owner's hardware.

## Recovery

Compare for subsequent edits before restoring the input module from
`/var/backups/myarch-hyprland/touchpad-input-70u1ugzd/input.lua` to the
installed Hyprland defaults. Run `hyprctl reload` and verify input options
and configuration errors. The prior shell snapshot is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-5qac6kvt/straight-bar`.
Exchange it with the installed shell using the deployment helper and
touch the watched QML in both trees. Verify the Quickshell reload with
its log and IPC.

# Previous round — Flatpak search in localized sessions

- **Round** `flatpak-localized-search`
- **Status** Deployed and verified.
- **Comparison base** `069f1ce9e2c9f066736bfce204c968e5b900c15c` on `main`
- **Published plan** `3361df2f1b987c02e2a96bcf9b7eb8df989c6428` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can resume installing their chosen Flatpak from the central menu.

## Owner instruction

> a intalação dos pacotes do flatpak ainda não funcionam pois não da busca

The report authorizes fixing the search and checking that search results
reach the install review. Reproduction with the running Quickshell
environment found that Flatpak 1.18.6 emits Portuguese JSON member names
under `pt_BR.UTF-8`. The parser reads the English member names and exits
with `'origin'` before returning any applications. In a C UTF-8 locale
the same installed helper returned 3,574 signed Flathub catalog entries.

Use a stable UTF-8 locale only for the subprocess that emits the catalog
JSON. Exercise both cached and fresh listing, and rerun the real local
Flatpak fixture in a localized environment. Test the real Flathub search
and install review on the live Portuguese shell and keep any test
installation private. Deploy the corrected helper with a recovery copy,
verify the installed version and publish the result.

## Result, verification and review

Flatpak 1.18.6 translates its table headers before using them as JSON
member names. The catalog subprocess now uses `C.UTF-8` for both cached
and fresh results. This gives the parser stable field names and preserves
UTF-8 app metadata. The shell and the native install transaction retain
the session locale. [Flatpak table translation](https://github.com/flatpak/flatpak/blob/1.18.6/app/flatpak-table-printer.c#L150-L164) ·
[JSON serialization](https://github.com/flatpak/flatpak/blob/1.18.6/app/flatpak-table-printer.c#L682-L709)

The existing private native integration test reproduced the `'origin'`
failure under `pt_BR.UTF-8` before the patch. After the patch it verified
cached and fresh catalogs, metadata, review validation and a real
fixture app with its runtime. All 13 package installer tests passed,
along with Ruff, Python compilation and `git diff --check`.
The installed helper returned 3,574 Flathub results in the running
Portuguese Quickshell environment. Verified by keyboard in the live
window, search by name and exact ID found VLC and opened its installation
review. The live user store was unchanged by the test.

The running shell starts the updated Python helper at its existing path,
so deployment required no shell restart. The previous helper is backed up
at `/usr/local/share/myarchlinux/resource-backups/flatpak-locale-nlaiibq4/flatpak_backend.py`.
Compare for later changes before atomically restoring it to the installed
shell directory. Reopen the Flatpak panel to load the restored helper.

# Previous round — Flatpak installer and terminal colors

- **Round** `flatpak-installer-colors`
- **Status** Deployed and verified.
- **Comparison base** `e7e698807456df547b53f32f061cfb31fc50f7d7` on `main`
- **Published plan** `3c725f63847694dc7d226b7c399c245008e9a8` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can install their first chosen Flatpak and review the terminal colors on the physical display.

## Owner instruction

> De uma cor para o "Pressione qqualquer tecla para fechar"
>
> Além disso faça a implementação do flatpak e sua janela agora.
> Adorei as cores, se possível pesquise como pode melhorar ainda mais e implementar em todo o sistema.

Use a distinct, readable palette color for the terminal dismissal cue.
Enable the existing Flatpak window and its keyboard route in the live
shell. Search real application data from enabled user remotes and use
native libflatpak to resolve, review and execute explicit application
refs and dependencies. Recheck the resolved plan before execution.
Support the official signed Flathub remote in the current user's Flatpak
installation. This machine already has Flatpak and its Python bindings
but no remotes. Record how to remove the new remote once its apps and
dependencies have been reviewed. Keep any test installs in a private
Flatpak installation.

Research the existing terminal palette, common CLI color support and
TTY behavior. Reuse the existing interactive Foot Bash profile to give
common diagnostic commands consistent automatic colors, preserving user
overrides and plain redirected output. Apply the new profile with a
backup and keep ordinary package-manager configuration intact. Verify
the Flatpak catalog, resolved review, actual private installation and
live window. Test the terminal and shell color behavior, verify the
deployed files and publish recovery.

## Result, verification and review

Flatpak is live under **Instalar** in the central menu and **F10** opens it
with search focused. It loads the user catalog locally and updates
AppStream metadata in the background when more than a day old. Search
matches display name, application ID and description. Details include the
app's branch, runtime, download and installed sizes, and selected declared
permissions. The review shows the app and its runtime operations. The
terminal checks the resolved operations and commits against the review and
applies the transaction to the current user's Flatpak store. The live
Flathub remote came from the official descriptor and reports GPG
verification enabled. Its catalog contained 3,574 apps at verification.
VLC's review resolved nine operations. The notebook's user store
contained zero installed Flatpak refs after deployment.

All three installer routes use a cyan dismissal cue and stay open until
the user presses a key. The floating Foot window keeps the installer
width and uses its height when it fits below the bar. A private
1280 × 720 compositor verified a 900 × 620 terminal from a 900 × 704
installer. The cue measured at least 4.61:1 against the six bundled
terminal backgrounds, or 4.55:1 if Foot substitutes bright cyan.
The interactive Foot include applies automatic colors to `ls`, `grep`,
`diff` and `ip` through native options. It preserves existing aliases and
color variables. The [terminal guide](terminal.md) records the researched
options and their TTY behavior.

A private Hyprland session verified hot reload, the F10 focus handoff,
Flathub onboarding by Enter, exact ID search, Tab selection, runtime
review, native fixture installation and one-key exit from the floating
Foot terminal. The fixture transaction installed a real Flatpak app and
runtime in a disposable user store. A separate native fixture test
confirmed stale review rejection before installation. The live Quickshell
reload and all three menu routes were exercised. The Bash tests verified
styled TTY output, plain redirected output, user overrides and
`NO_COLOR`. The 82 focused Qt cases passed. The full suite ran 161 tests
with two existing Island notification failures and three skips. Ruff,
Bash syntax, Python compilation and `git diff --check` passed.

## Recovery

The pre-round shell snapshot is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-p_f1vlf_/straight-bar`.
The intermediate deployed snapshot is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-k1mfys_c/straight-bar`.
Check for later changes before exchanging the installed directory with
the pre-round snapshot using the deployment helper. Touch the watched
QML in both trees and verify the running Quickshell reload.

The prior user terminal include is in
`~/.local/state/myarchlinux/backups/foot-command-colors-Db5icAp9/`.
Compare later edits, restore `bash-prompt.bash` into
`~/.config/myarchlinux/`, and open a new Foot shell. To reverse Flathub
onboarding, first review the apps and runtimes associated with the user
remote, then use `flatpak --user remote-delete flathub` if it is unused.
Preserve existing data and avoid forced removal.

# Previous round — Package terminal output colors

- **Round** `package-terminal-colors`
- **Status** Deployed and verified.
- **Comparison base** `84c2ee316c09ae0b759c77a6187afbeaa992448a` on `main`
- **Published plan** `8d5467b` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can review the colors on the next official or AUR installation.

## Owner instruction

> Como podemos adicionar mais cores aos textos dos terminais para melhor visual e entendimento? Como poderia afetar a instalação por exemplo
>
> faça o que achar melhor.

The owner delegates the presentation choices after discussing native package
manager colors, meaningful accents and theme contrast. Use the configured Foot
ANSI palette for the installer heading, authorization and progress, success,
failure and interruption. Enable native pacman and yay colors in the dedicated
Foot terminal while recording a readable plain transaction log. Enable color
only for supported terminal output. Preserve package review, dependency
resolution, authentication, native exit status and one-key dismissal. Verify
both native routes with disposable or controlled work, back up the installed
helper and publish the result.

## Result, verification and review

The dedicated Foot window now uses its active ANSI palette for installer
headings, sudo authorization and progress in blue, verified success in
green, failure in red, and interruption in amber. Each heading resets its
formatting before the next line. The user still reads and closes the
result with one key. The optional native colors are passed directly to
pacman and yay. Package prompts, review, target qualification and exit
status are handled through the existing transaction path. ANSI color and
cursor sequences are removed from the saved native log. The terminal
receives the original stream. Redirected output, `TERM=dumb` and
`NO_COLOR` use plain installer headings. The Foot configuration and the
system pacman configuration were left untouched.

Twelve installer regression tests passed, including pseudo-terminal
status colors, plain output, and native CSI sequences split across
reads. A real pacman transaction in a disposable root installed one
fixture and its dependency. A real yay transaction built and installed
a harmless package from a local AUR fixture in that disposable root.
Both emitted native ANSI sequences and wrote logs without those sequences.
A private Hyprland session rendered the official success case in
Oráculo light and the AUR failure case in Oráculo dark, then dismissed
the two floating terminals by key. The four regular ANSI role colors
met a minimum 4.60 contrast ratio against the declared background in
the six bundled palettes. The check covered the bundled values, with
custom palette presentation open for physical review.

All 82 focused straight-bar Qt cases passed. The full Python suite ran
159 tests with the two previously recorded Island notification failures
and three skips.

The installed helper matches the source. Live pseudo-terminal probes
invoked the installed helper for both sources using intentionally stale reviews. Both
printed the failure in red and retained the one-key exit. Installed
fastfetch and Spotify versions matched before and after the probes.
Quickshell invokes the helper by path, so this deployment needed no
reload. Ruff, Python compilation and `git diff --check` passed.

## Recovery

The previous helper is retained at
`/usr/local/share/myarchlinux/resource-backups/package-terminal-colors-a0pbj2xl/package_installer.py`.
Compare subsequent changes before atomically restoring the previous
helper. Retain the backup, logs and personal settings.

# Previous round — Installer exit key

- **Round** `package-terminal-exit-key`
- **Status** Deployed and verified.
- **Comparison base** `8b220fe62130c82af0e263e8ed000c4e6e5b98f1` on `main`
- **Published plan** `9906807` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner can use one keystroke to close the terminal
  following the next install. Close the older held window with Super+W
  if it is still open.

## Owner instruction

> após instalar o spotify a janela ficou presa aqui.
> Bug ou você removeu o "aperte qualquer tecla para fechar..."

The screenshot shows Spotify finishing successfully with the terminal left
at the result. The owner previously removed automatic closure. The held
Foot window from the last round left no installer process to read a key.
Keep output visible until the user acts. Restore a clear key-to-close cue
for successful, failed and cancelled installs. Keep the floating geometry,
review and authentication behavior. Verify the terminal interaction without
mutating host packages, retain the installed shell backup and publish the
result.

## Result, verification and review

The screenshot and the live pacman query confirm that the owner installed
Spotify `1:1.3.12.2781-1`. The previous release used Foot's hold mode after
the process exited. It kept the output visible without an installer process
waiting for input. The installer now prints
`Pressione qualquer tecla para fechar…` after success, error or cancellation.
It waits for one key without a timer, discards keys buffered during the
transaction and restores the terminal mode before exit. The original status
is preserved. Non-terminal calls skip the wait.

Ten package installer tests passed, including a real pseudo-terminal
that checked success, error and interruption statuses and sent one
character without Enter. A private Hyprland session verified the same
floating Foot geometry, waiting for input, and closure on one key for
both routes with controlled outcomes. Live pseudo-terminal checks with
stale reviews confirmed both installed paths waited for Space, exited
with the original error status and restored the original terminal settings.
No authentication or package transaction was attempted by those checks.
Ruff, Python compilation and `git diff --check` passed.

The installed helper was replaced atomically and matched the reviewed
source. Quickshell invokes it by path for each new terminal, so the running
shell did not require a reload. A terminal that had already finished under
Foot's old hold mode retains that mode and can be closed with Super+W.

## Recovery

The previous helper is retained at
`/usr/local/share/myarchlinux/resource-backups/package-terminal-exit-irqsnc55/package_installer.py`.
Compare subsequent changes and replace the installed helper atomically if
rollback is needed. Retain the backup, the package logs and personal settings.

# Previous round — Package browsing and keyboard navigation

- **Round** `package-browsing`
- **Status** Deployed and verified. Owner keyboard and visual acceptance is pending.
- **Comparison base** `8b7879ca2649ebe8149c212c2a2f9b9a5bb95ce6` on `main`
- **Published plan** `709c3d6` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner rechecks `po` and `test`, Page Down, F6 and
  Ctrl+L on the notebook and closes the install terminal manually.

## Owner instruction

> O terminal não precisa fechar sozinho.
> O design ainda precisa de polidez.
>
> Os pacotes demoram a carregar, as vezes falham.
> A lomoção com o teclado ainda parece fraca.

The owner supplied two screenshots of the AUR window. The first shows a
`po` search rejected as too broad. The second shows `test` results and a
package still waiting for details. The earlier standalone correction about
terminal lifetime repeats the instruction above.

Keep the dedicated floating terminal open until the user closes it.
Retain GUI confirmation and sudo-only authentication. Use the public
AUR metadata archive to provide a locally searchable catalog and immediate
details after the first refresh, with atomic cache replacement and usable
stale data during network failures. Retain fresh network validation at
installation review. Cover broad and failed searches and refine the
installer header, result rows, metadata and states. Provide keyboard
paging, direct list and detail movement, review and return shortcuts that
work through the normal session. Test in isolation, back up the deployed
shell and publish verification and recovery.

## Result, verification and review

Both routes open the same floating Foot window with the native transaction
output held after exit. The owner can close it through normal window
controls. The terminal continues to use the existing GUI review and sudo
authentication path. No test packages were installed in the notebook's
live package database during this round.

The AUR installer uses a local SQLite index populated atomically from
the [public extended archive](https://lists.archlinux.org/pipermail/aur-general/2021-November/036659.html).
The cache contains 130,115 packages in the inspected snapshot and takes
about 82 MiB. The measured cold refresh took 6.62 seconds. Warm helper runs
for `po` and `test` took 0.137 and 0.141 seconds respectively, each returning
250 displayable rows. The `test-yourself` detail lookup took 0.074 seconds.
These are single helper timings including process startup. They are not
frame-latency measurements. A fresh installation plan still checks the
network. The live cache was warmed under the desktop user's environment.

Cold two-character queries use the AUR name endpoint. Other cold queries
can fall back to names when the description search exceeds the remote cap.
A failed archive refresh retains the previous snapshot and the panel labels
it as a saved catalog. The visual review removed an empty strip caused by
process objects participating in the footer layout. The search and results
have clearer states and the details area shares the current theme.
Page Up and Page Down move a full page, F6 switches arrow navigation
between results and details, and Ctrl+L returns to search. The selected
package stays highlighted when the cache refreshes the same query.

Nine installer regression checks passed, including cold broad search,
offline browse and details, preserving a stale index after a failed update,
and the held Foot command. Ruff, Python compilation and `git diff --check`
passed. A private Hyprland session verified an exchange and hot reload
from the previous release, the broad `po` results and populated
`test-yourself` details, Page Down, F6, Ctrl+L, marking and review.
The Foot probe stayed floating at 900 × 704 more than eight seconds after
the child exited, then closed via Hyprland. A deliberately stale review
prevented any package transaction in that probe.

All 82 focused straight-bar Qt cases passed. The full Python suite
reported 156 tests, two previously recorded Island notification
failures (child focus on resize and notification text geometry), and
three skips.

The notebook's live shell reloaded after notifying the watched QML inodes
and their installed paths. Both routes opened at 900 × 740 and dismissed
through IPC. The bar geometry was preserved, Hyprland returned no
configuration errors, and the four installed files match the reviewed
sources. Physical keyboard and visual acceptance remain open.

## Recovery

The shell from before this round remains at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-3g72e7ub/straight-bar`.
Compare and preserve later changes before exchanging the trees using the
[deployment helper](../../tools/deploy-shortcut-window.py). Notify the
watched QML inode in the exchanged-out tree and its corresponding installed
path. Verify reload, bar geometry, and both installer routes. Retain the
backup and personal settings. The standalone user cache can be retained
when rolling the shell back.

# Previous round — Package installer refinement

- **Round** `package-installer-refinement`
- **Status** Deployed and verified. Owner review of the revised flow is pending.
- **Comparison base** `7585bfee646aa14471ebe66cb6062ad1e51d9ced` on `main`
- **Published plan** `ce02e04` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner reviews the new details and confirms an official
  package or a conflict-free AUR package through the temporary terminal.

## Owner instruction

> testei instalar o fastfetch pelos pacotes oficiais e funcinou mas ainda tem algumas coisas que precisamos lapidar.
>
> Tanto no AUR quanto nos pacotes oficiais o terminal que abre precisa ser flutuante e temporário. Do mesmo tamanho da janela do instalador se possível.
> O design da aba direita precisa ser reformulado para mais polidez e delicadeza com os detalhes.
> Na instalação dos pacotes do Aur não está automatizado. A única ação que deveria ter é a senha sudo. Pesquise como o Omarchy faz. (O mesmo com os pacotes oficiais)
> Veja como podemos deixar todos os menus mais responsivos e diretos.
> Revise o design de cada etapa da instalação e janela e mude se achar necessário.

The owner physically installed fastfetch through the official route and
authorizes this refinement and reversible deployment. Study the released
Omarchy selectors and launcher, then retain the reviewed package selection
as the MyArch confirmation step. Use native sudo authentication and
noninteractive pacman and yay afterward. Recalculate the review at handoff,
keep AUR builds under the user account and keep failures visible in the
temporary terminal and operation log. Do not modify the host package
catalogs or build live AUR packages during development verification.

Open a dedicated temporary Foot window with launch-scoped Hyprland rules
for floating, centered geometry based on the installer bounds. Refine the
search and result states, metadata, recipe and transaction review in both
package routes. Make the entry menus and package navigation more direct and
avoid stale network requests delaying the active AUR selection. Verify
keyboard and visual behavior, floating/temporary geometry and automated
native arguments in a private session and test pacman in a disposable
root. Back up the installed shell, verify both live routes and publish the
review and recovery.

## Result, verification and review

The [installer guide](../visual/straight-bar/installer-menu/README.md)
records the inspected Omarchy 4.6.1 menu, native installation commands and
sudo refresh helper. Both of its selectors call their package manager with
`--noconfirm` after the user picks targets. MyArch keeps that approval in the
GUI, revalidates the review and opens a dedicated Foot instance with
one-shot Hyprland rules. The ordinary terminal and compositor configuration
were not changed. Sudo validates once if authentication is required.
Native execution consumes no interactive answers. The sudo adapter forces
yay's credential refresh and package commands to be noninteractive,
including its direct validation calls that bypass `--sudoflags`.

The detail pane uses the selected package as its heading and surfaces
installed state, source, dependencies and conflicts. The AUR recipe has
a visible action as well as Alt+B. The review labels explicitly selected
packages and resolved binary dependencies. Enter can review the highlighted
package without marking it first. F8 and F9 open the routes from the central
menu. Up and Down skip unavailable menu entries, and the central menu
accepts initial letters and Home and End. AUR searches and details cancel
obsolete processes. A private test replaced a deliberate five-second query
in 1.23 seconds, including the replacement network query and test IPC.

The installed `fastfetch` from the owner's acceptance test remains at
`2.72.0-1`. Public AUR metadata for `fastfetch-git` declared the conflict
with `fastfetch` and the review blocked automatic installation. The
[installer guide](../visual/straight-bar/installer-menu/README.md) lists the
transaction logs and terminal lifetimes. No host package transaction was
performed by Codex during this refinement.

A disposable native pacman transaction installed a target and its automatic
dependency without input. A separate native yay run used a local RPC and Git
fixture and compiled and installed its harmless package in a disposable
pacman root. The sudo fixture recorded one interactive validation call and
only noninteractive calls afterward. No responses were sent to either
manager. An earlier version of the test exposed additional bare yay
validation calls. The final noninteractive sudo adapter covered those calls.

Seven Python installer checks and all 82 focused Qt cases passed. Ruff,
Python compilation and `git diff --check` passed. The complete Python
suite during the round reported 154 tests, two previously recorded Island
notification failures and three skips. The final focused tests were rerun
after the hot-reload adjustment.

The private compositor test started the previous release, atomically exchanged
the shell tree, reloaded it and exercised both menu shortcuts, the marked
and highlighted review paths, recipe display and the installed conflict.
Both Foot windows were floating at 900 × 704, matching the bounded
installer dimensions on that output. Both closed on success. Sharp and
rounded themes were checked in private sessions. In the live session the
first reload rejected the new inline metadata components and retained the
previous shell. Moving those components into regular QML files corrected
both the private and live reload. The live IPC routes mapped at 900 × 740
and dismissed normally. The installed files matched the reviewed source,
the sudo adapter was executable, and Hyprland returned no configuration
error text. A live stale-review probe opened a floating 900 × 740 Foot
window and then closed automatically without authentication or installation.

## Recovery

The pre-refinement shell is retained at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-9tj4q0bg/straight-bar`.
A separate snapshot contains the first reload attempt. Use the
pre-refinement snapshot for rollback. Compare and preserve subsequent changes
before atomically exchanging the tree using the
[deployment helper](../../tools/deploy-shortcut-window.py). Touch the
watched `shell.qml` in the exchanged-out tree, verify the reload and
retain both trees and personal settings.

# Previous round — Live package installer

- **Round** `package-installer`
- **Status** Deployed and verified in isolation and through live IPC. Physical acceptance pending.
- **Comparison base** `9af068a4741d05ab764533ab4634433e552b6489` on `main`
- **Published plan** `8b9cd9b` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner opens **Super+Alt+Space → Instalar** on the
  notebook and checks the keyboard flow, readability and terminal confirmation.

## Owner instruction

> deixei a prévia do design em downloads.
> Você tem permissão total para fazer tudo. Senha sudo se necessária: [redacted]
>
> Implemente nosso instalador.

This request authorizes a live application package installer and reversible
deployment. The preceding discussion and the supplied image identify the target
as the MyArch Quickshell package center. The local reference is
`instalador_pacotes_detalhado_rounded_sharp.png` (1536 × 2680, SHA-256
`2c7f499316e98b5bbe28372e1804fd1a833c301119909a8f0c9cec6af5cbb78f`).
Use it for the two-column design, sharp and rounded frames, markable results,
metadata, conflict notices, recipe inspection and keyboard controls.

Reuse the existing package panel and central menu. Enable the official Arch
and AUR routes on the live desktop. Query the configured binary repositories
and installed status without refreshing production indexes. Show repository
identity, preserve marks across searches, and load package details on demand.
Use the public AUR metadata service and display PKGBUILD as text. Show a
pacman preview of the binary installation and recheck it at handoff.
For AUR, show marked targets, installed conflict evidence when available and
hand off build review and installation to interactive yay. Open both
transactions in a separate terminal with normal authentication. Verify
real queries, failure and stale-response paths, keyboard navigation and
arguments with isolated checks. Keep the existing Flatpak visual fixture.
For this round, scope live mutations to user-confirmed installation through
these routes. Exercise package mutations only with disposable state or
controlled test processes, and back up the running shell before deployment.

## Result, verification and review

The [installer guide](../visual/straight-bar/installer-menu/README.md) records
the live entry points and keyboard controls. The package panel supports search,
selection, marking by repository, metadata, and a review step. The official
catalog uses the installed pacman indexes. The AUR path uses the public RPC
and reads PKGBUILDs as text. Both paths recheck the review before handing off
to the configured terminal. Pacman and yay own interactive provider, conflict,
authentication and transaction decisions. The AUR review identifies requested
packages and current metadata. Yay computes the build and dependency plan.
The local design reference, dossiê and package inventory were consulted without
copying their assets or captured catalog into the installation.

The installed Arch indexes yielded 15,608 records across two repositories at
test time. The official `extra/fastfetch` preview listed the target and
`extra/yyjson`. The AUR returned `fastfetch-git` community metadata and recipe
text. Its declaration of a conflict with `fastfetch` was visible in details.
This host had no matching installed package, so the installed-conflict warning
was checked through a controlled pacman result. The installer starts no index
refreshes. No real host package was installed, removed or built during delivery.

Five Python regression checks passed for repository identity, dependency and
ARGV handling, installed conflict checks, stale review and the interactive
handoffs. The focused Qt run reported 82 passes. A disposable Labwc/Hyprland
session opened and reloaded both surfaces, used Tab and Enter for marking and
review, Escape to return and dismiss, and Alt+B for the real AUR PKGBUILD.
It verified sharp geometry and a 12-pixel rounded frame with Veredas light.
The configured Foot terminal opened independently and passed the expected
pacman arguments to a controlled sudo executable. A separate read-write
pacman root inside a network-isolated user namespace installed two temporary
test packages through the official terminal handoff, including one implicit
dependency, and verified the files and local database. Neither package was
present in the notebook's database. Python compilation, Ruff and
`git diff --check` passed.

The completed full Python run during the round reported 152 tests, with
two failures and three skips. The failures were the previously recorded
Island notification child-focus-on-resize check and notification text
geometry check. The package checks passed. After the live reload correction
the final Wayland and live checks were rerun successfully. The later full
repeat was interrupted before reporting a summary.

On the live notebook the initial hot reload rejected an inline QML component
while the prior shell stayed active. Using the existing concrete
`BarPanelSurface` pattern fixed the reload in the private session and live.
Quickshell reported `Configuration Loaded`. Both panel IPC routes opened at
900 × 740 logical pixels and dismissed. The bar geometry matched its prior
state, Hyprland reported no configuration error text and the four installed
files matched the delivered source. Physical keyboard and pointer acceptance
and a real AUR build remain open.

## Recovery

The pre-installation shell is retained at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-xlwqdfh7/straight-bar`.
A separate snapshot holds the first hot-reload attempt. Use the pre-installation
snapshot for rollback. Compare and preserve subsequent changes before
atomically exchanging the installed tree with the snapshot using the
`exchange` helper in
[deploy-shortcut-window.py](../../tools/deploy-shortcut-window.py). Notify the
`shell.qml` inode watched by the running Quickshell in the exchanged-out tree.
Verify the configuration reload, bar and central menu. Preserve both trees
and personal settings. Installation outcomes are handled by pacman or yay
independently of the shell deployment.

# Previous round — Thicker occupied workspace underline

- **Round** `workspace-occupied-underline-thickness`
- **Status** Deployed and verified; physical acceptance pending
- **Comparison base** `a8eef6c84cc5616dafb0d33d19719e9bc315497a` on `main`
- **Published plan** `7abccaa` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner reviews the line thickness on the physical display.

## Owner instruction

> você consegue deixar um pouco mais alto a linha de quando está inativo mas com janela?

The owner provided a bar screenshot and authorizes a small visual adjustment.
Increase the occupied, unselected underline from one to two logical pixels,
leaving the selected underline at three pixels and preserving its background,
colors, positioning and interaction. Update the existing geometry checks and
documentation, run the focused Qt tests and verify the reversible live reload.
Record the results and recovery, and publish the delivery. Physical appearance
remains for the owner to review.

## Result, verification and recovery

The occupied, unselected underline is now two logical pixels tall, including
its urgent state. The selected underline remains three pixels tall, and the
background, colors, alignment and workspace interactions are unchanged.

The isolated offscreen straight-bar suite reported 81 passing cases and one
failure: the unrelated `test_wifi_networkmanager_state` expected a height of
227 and observed 285. Both workspace interaction and geometry tests passed,
as did the six-theme contrast test. The private Hyprland test's expected
height was updated, but that integration was not rerun in this round. Python
compilation and `git diff --check` passed.

The installed component matched the reviewed source after the atomic shell
exchange. The watched TopBar inode was notified, and Quickshell logged
`Reloading configuration` followed by `Configuration Loaded` at 17:11:52;
Hyprland reported no configuration errors. A bar-only live capture showed the
thicker occupied line next to the selected line. Physical appearance remains
for the owner to review.

The previous installed shell is retained at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-lnfz3rps/straight-bar`.
Before restoring, compare and preserve later changes. Atomically exchange the
installed tree with its snapshot, notify the `TopBar.qml` inode watched by the
running Quickshell, and verify the reload log and bar. Keep both trees and
personal settings.

## Previous round — Workspace underline indicators

- **Round** `workspace-underlines`
- **Status** Deployed and verified; physical acceptance pending
- **Comparison base** `ef2fad2521d425a3781831c371864ff5e1ab1ec5` on `main`
- **Published plan** `703eda6` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner reviews the underline thickness, spacing and motion on the physical display.

## Owner instruction

> perfeito.
>
> Agora tenho uma pequena melhoria para as workspaces na bar.
> Deixei uma imagem em Downloads da nova proposta.
> Elas devem conter as linhas em baixo da workspace ativa, e a workspace selecionada deve ter a linha mais grossa.
> (podemos manter o fundo colorido também)

The owner authorizes this bar refinement and reversible deployment. The
provided `~/Downloads/workspaces linha print.png` (706 × 169, SHA-256
`63ca5c9a1a2df8ed48cc8bcd1cc131878f2422ef2ebdffc4e1de5854c75a0ad9`)
shows thin continuous lines under occupied workspaces and a thicker colored
line under the selected workspace. Treat occupied workspaces as those with
windows, and show the thicker selected line even when the selected workspace
is empty. Keep the selected background and its existing motion, the urgent
state, interaction and contrast behavior. Review wide and compact geometry,
adjacent occupied cells, selection changes, light/dark themes, scrolling,
keyboard and pointer behavior. Test in Qt and private Wayland, preserve the
installed shell for recovery, verify live reload and publish the result.
The owner-supplied image remains local; its independent redistribution rights
have not been established. Publish this plan before implementation.

## Result, verification and review

The former three-pixel occupied dots are replaced by full-cell, one-pixel
underlines for occupied but unselected workspaces. Adjacent lines meet. The
selected workspace has a three-pixel accent underline, even when it is empty;
the line moves with the existing 180 ms selection background. The background,
readable theme colors, urgent state, visible-workspace rules, click, wheel and
keyboard interactions remain in place. An urgent occupied workspace uses its
readable error color; selection takes precedence.

Focused Qt checks passed for selected-empty, occupied, adjacent, urgent and
workspace 10 states, line dimensions, position, theme colors, click, wheel and
keyboard activation. The separate straight-bar preview suite passed 82 Qt
cases; the later workspace-10 addition was rerun in the focused suite. A private
Hyprland and Quickshell run created a window on workspace 1, selected an empty
workspace 2 and verified the thin and thick line geometry, including the
settled highlight position. The private capture matched the supplied line
arrangement. The full private compositor configuration, theme transitions and
input probes also passed. Physical input, real urgency and multi-output review
remain open.

The full Python suite completed 147 tests with two failing wrappers and three
skips. The Island preview checks again reported the previously recorded
notification resize-focus and notification font-geometry failures. The same
run also reported a compact focus-and-scroll mismatch (5 versus 7); its isolated
rerun passed. Its cause is unconfirmed, and the full suite is not clean. The
straight-bar Qt cases passed in that full run.

The installed bar matched the reviewed source. The current TopBar inode was
confirmed as watched before the atomic shell-tree exchange. Notifying the old
watched component produced `Reloading configuration` and `Configuration
Loaded` at 17:05:22. A bar-only live capture showed the thick selected line and
thin occupied line; the current Oráculo light theme, folder icon adapter and
desktop settings digest remained unchanged. Hyprland reported no configuration
errors. This does not replace the owner's physical motion and appearance
review.

## Recovery

The previous installed shell tree is retained at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-fm8atrqb/straight-bar`.
Before restoring, compare and preserve later changes. Atomically exchange the
installed tree with its snapshot, notify the `TopBar.qml` inode watched by the
running Quickshell, and verify the reload log, bar and theme IPC. Keep both
trees and personal settings.

## Previous round — Theme-colored Colloid folders

- **Round** `theme-colored-folders`
- **Status** Deployed and verified; physical acceptance pending
- **Comparison base** `021d3f402f66cf1a6d5e7eb6fd07ce7b30d58f5e` on `main`
- **Published plan** `091311b` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner checks the folder colors and unchanged icons in Nautilus while switching themes on the physical display.

## Owner instruction

> vamos implementar de novo essa função, ela serve para complementar os temas.
> As diferentes versões devem mudar somente as cores das pastas, os ícones devem permanecer os mesmo.

The owner authorizes restoring theme-matched folder colors while preserving all
other Colloid icons. This supersedes the previous fixed-color restriction, not
the choice of Colloid as the source. The old full variants have verified
non-folder differences and are unsuitable for this requirement. Build
folder-only inherited icon themes from the installed, licensed Colloid folder
artwork, using each active palette's accent and retaining all other icons via
Colloid. Preserve the originals and the GPL license and provenance; never run
an upstream installer or overwrite a personal icon theme. Review fixed and
scalable folder sizes, aliases and theme lookup, missing or changed base icons,
atomic creation, switching, rollback and current theme persistence. Verify
actual GTK/Nautilus behavior in an isolated session, all six palettes and
non-folder icon identity. Deploy reversibly, confirm live selection and record
physical-review limits. Publish this plan before implementation.

## Result and provenance

Folder-only icon themes now derive from the installed Colloid source and use
the current palette accent. The six bundled variants use the Lula red,
Oráculo blue and Veredas green accents, with the chosen light or dark value.
Each generated icon theme inherits `Colloid` for everything outside the
folder overrides. Fixed-size monochrome folder drawings are preserved where
the original has no highlight color; symbolic icons remain in the base theme.
The launcher continues to request Colloid directly. The prior full variants
are retained but not selected: a read-only comparison of the installed Teal
variant found, among the compared files, 25 changed action icons, 129 changed
application icons and three changed status icons, plus four missing application
paths. Thus those full variants do not satisfy the folder-only requirement.

The generator changes only the `ColorScheme-Highlight` value in applicable
folder SVGs; source icons and other existing themes are not changed. The
inspected installed Colloid included a GPLv3 license; the exact revision of
that base installation is not established. The 452 selected source SVG paths
were scanned individually: no file-specific copyright/license tags, scripts
or external resource links were found; 140 paths referenced the same embedded
59 × 10 PNG. The installed license covers the icon theme; independent origin
of that embedded image was not established. Each
generated directory carries the installed license and a notice naming the
source, unknown installed revision, modification, accent and fingerprint.
No third-party artwork was added to the repository. Source changes produce a
new name, existing variants are validated and never overwritten, and a missing
or incompatible source falls back to Colloid or leaves the previous setting.

The six active-palette variants were generated in the user icon directory,
approximately 2 MiB each on this notebook. Before deployment, a legacy theme
unit test inherited the real XDG data directory and created an additional
`MyArch-Colloid-Folders-cbb8f4-b0a4682a352e` variant. It did not change the
real icon setting. The test now uses private HOME and XDG data paths and no
session bus. The extra variant is retained rather than deleted.

## Verification and live result

Six focused Python cases passed for all paired accents, inheritance,
unchanged original files, fixed-size drawings, GPL notice, repeated and
concurrent creation, collisions, external symlinks and SVG resources, and
theme-switch rollback. A private D-Bus, dconf, Wayland and Nautilus test
applied all six actual palettes to the same Nautilus window and process. It
found the requested folder colors in rendered screenshots and confirmed that
representative non-folder GTK lookups at sizes 16, 24 and 64 resolved to the
same Colloid files at scales 1 and 2, while small folder SVGs matched the base. Invalid CSS,
user GTK CSS precedence and repeated file-manager launches also passed.
The private compositor reported missing host power/portal services. Its private
tracker also logged a temporary-cache write failure during shutdown after the
test directory was removed; no matching tracker process remained. No host
session settings were changed by that test.

The theme-helper suite passed 13 tests. The private Hyprland and Quickshell
configuration and theme integration also passed. After a final validation
adjustment, one full-suite attempt received SIGTERM before finishing; a retry
in its own process session reported 147 tests, two failures and three skips.
The failures were the previously recorded compact notification focus and
notification geometry cases. Python compilation and `git diff --check` passed.

The installed adapter and folder helper match the reviewed source. Reapplying
the existing Veredas light theme reported `Folder icons: applied` with no
theme error and selected `MyArch-Colloid-Folders-537b3f-1c7e8466be04`.
Live GTK lookup resolved the 64-pixel folder to the generated variant, and
file-manager and document-open icons to the original Colloid files; the
16-pixel folder SVG matched the base. The desktop settings digest remained
unchanged, so the saved theme and wallpaper were preserved. Physical
appearance and use of applications outside the sampled GTK lookups remain to
be reviewed.

## Recovery

The previous adapter is retained at
`/usr/local/share/myarchlinux/resource-backups/folder-theme-1745k9xa/apply_theme.py`.
An intermediate adapter before the final validation check is retained at
`/usr/local/share/myarchlinux/resource-backups/folder-validation-q9ksx2ox/apply_theme.py`.
The prior icon setting and a private copy of the desktop settings are in
`~/.local/state/myarchlinux/backups/folder-colors-before-6pmjd2hd/`. To revert,
first compare and preserve subsequent edits, restore the adapter with a staged
mode-0755 atomic replacement, and set the saved GNOME icon theme (previously
`Colloid`). Reapply the current theme and verify GTK lookups and theme status.
The new helper and generated icon themes can remain unused; do not remove them
without reviewing consumers and later changes.

## Previous round — Light-theme readability

- **Round** `light-theme-readability`
- **Status** Deployed and verified; physical acceptance pending
- **Comparison base** `0972d573eba9defed2476cdd7141015538588a98` on `main`
- **Published plan** `43b1eff` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner checks bar readability and Neovim syntax, diagnostics and plugins on the physical display in the light themes.

## Owner instruction

> agora vamos revisar detalhes dos temas.
> Em temas brancos certos textos da bar e do nvim ficam ilegíveis.
> Rfine os temas.

The owner authorizes refinement of the existing themes, focused on text and
status readability in the bar and Neovim. Inspect the actual three light and
dark variants, palette consumers and live editor integration. Measure relevant
foreground/background pairs, fix confirmed fixed-color and editor-mode issues,
and review syntax, diagnostics, editor surfaces, bar states and light/dark
transitions without replacing the chosen palettes or personal configuration.
Exercise all six variants with isolated contrast and Neovim checks, test theme
updates and representative UI rendering, preserve installed and personal files
before reversible deployment, and verify the current theme and editor update.
Record measurements, limitations, recovery and owner review. Publish this
plan before implementation.

## Findings and result

The live notebook was using Veredas light. A private capture of only the bar
showed a faint weekday, Arch mark and stay-awake indicator. Against the three
light bar backgrounds, the previous fixed weekday gray measured 1.80–1.92:1,
the fixed Arch blue 1.28–1.36:1 and the neutral-white activity indicator
1.04–1.11:1. Empty workspace opacity further reduced its contrast. Neovim
always set `background=dark`, even on light frames, and its fixed warning text
measured 1.46–1.51:1 against the light editor backgrounds. Some theme accents
and syntax colors also fell below 4.5:1 against the selected or current-line
surface. These are computed color-pair measurements, not physical readability
or anti-aliased pixel measurements.

The bar now uses a theme-aware weekday and opaque workspace text. Its active,
muted, urgent and Arch inks keep their existing colors when readable and move
toward the theme's bar text when needed. Active text is checked against both
the bar and selected workspace. The activity icons retain neutral white where
it contrasts and use the bar text color on light backgrounds. Canvas repaint
follows a color change. The underlying theme files and selected theme are
unchanged.

The MyArch Neovim scheme infers light or dark mode from the editor background,
avoids recursive colorscheme reload when it changes, and uses semantic error
and warning colors rather than fixed light inks. Syntax and diagnostic inks
are adjusted toward the theme foreground when necessary on the normal,
current-line and selected surfaces. Existing palette watching and the choice of
an alternate editor colorscheme remain intact.

## Verification and review

The actual six bundled palettes passed QML bar-color tests for the weekday,
workspace, accent, Arch mark and activity icons against their respective
backgrounds, with a measured threshold of at least 4.49:1 after color rounding.
Neovim tests switched all six palettes in one running isolated editor and
checked the mode and representative syntax, diagnostic, selection and menu
highlight colors against normal, raised and selected backgrounds. The 13 theme
helper tests and both Neovim tests passed. A private LazyVim profile with a copy
of the 42 locked plugins started all six themes and sampled editor, completion,
diagnostic, Neo-tree and other plugin highlights without a measured failure in
the sampled explicit foreground/background pairs. It is not complete coverage
of every plugin or a physical appearance review.

The private Hyprland/Quickshell integration exercised all six theme transitions,
rendered captures and checked live bar contrast, restart, migration, wallpaper,
failure recovery and bindings. An initial run stopped at the old hard-coded
shortcut count; after comparing with the current binding inventory, the probe
was updated to account for Super+Escape and the full private run passed. A
separate offscreen straight-bar suite passed 82 Qt cases. Default `stylua
--check` rejected the file's existing two-space formatting; the comparison
base also failed the same default check. Lua syntax and `git diff --check`
passed.

The full `python -m unittest discover -s tests -v` run reported 141 tests,
three failures and three skips. Two failures were the previously recorded
compact notification focus and notification geometry cases. The third was the
previously intermittent Wi-Fi fixture-height case (285 versus 239); it passed
in the separately run straight-bar suite. No menu or theme assertion failed.

After installation, the initial notification of the exchanged-out `shell.qml`
did not reload the running shell. Inspection of its inotify entries showed
that it still watched the `TopBar.qml` inode under the earlier
`shortcut-window-8kw3l9bm` snapshot. Notifying that watched component caused
`Reloading configuration` and `Configuration Loaded` at 16:39:54. A second
bar-only capture showed the weekday, Arch mark and stay-awake indicator with
the new colors. The running shell reported Veredas light applied with no
adapter errors, and the installed files matched the reviewed source. A
headless read of the installed Neovim scheme and current palette reported
`background=light` with the MyArch scheme. No Neovim process was running when
the editor file was installed. Physical display and plugin interaction review
remain pending.

## Recovery

The previous shell tree is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-07yhht0a/straight-bar`;
the previous personal editor file is
`~/.local/state/myarchlinux/backups/nvim-readable-theme-xf5veni6/theme.lua`.
Before restoring, compare and preserve subsequent edits. Exchange the shell
tree atomically with its snapshot and notify the `TopBar.qml` inode currently
watched by the running Quickshell, then check its reload log and theme IPC.
Restore the editor file with a staged, same-directory atomic replacement after
comparing it with the current personal file. Restart existing Neovim instances
to load whichever version was restored. Keep the backups.

## Previous round — Menu visual and keyboard review

- **Round** `menu-coherence-navigation`
- **Status** Deployed and verified; physical acceptance pending
- **Comparison base** `5c617084b24a1a176c769a7cb06ace2b1d12b861` on `main`
- **Published plan** `ce09a61` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner reviews both menus, keyboard navigation and confirmation appearance on the physical display.

## Owner instruction

> observe na pasta de print as duas últimas.
>
> Os menus parecem poucos lapidados, eles precisam estar mais coerentes. Além disso precisam melhorar a nevegação por seta assim como o menu de tema e wallapaper melhoraram.
> Faça com que seja possível avançar com a tecla direita e retroceder com esquerda.
> Revise 100% do menu.

The owner authorizes a complete review of the two pictured menus: the central
menu and the system session menu. The two latest local screenshots show
different selection outlines, typography, spacing and excess empty session
footer space. Review root, all submenus, disabled items, capture mode, session
actions and confirmation, pointer and keyboard behavior, narrow geometry,
focus, dismissal and transitions. Harmonize the existing theme and visual
language without changing action meanings or bypassing confirmation. Right
advances or activates, Left returns, and confirmation uses Left/Right to move
between Cancel and Confirm; Escape returns or cancels before closing the root.
Keep unavailable actions identifiable and inert. Test every branch with
fixtures and private Wayland, including safe session-action stubs. Deploy the
reviewed changes reversibly, record evidence and physical-review limitations,
and publish. Publish this plan before implementation.

## Result, verification and review

The two most recent local screenshots, from 16:14:36 and 16:14:47 on
December 13, showed the session and central menus respectively. They used
different focus outlines, type sizes, icon colors and spacing; the session
menu also reserved an empty footer. The revised menus use matching 14-pixel
row text, 19-pixel icons, filled selection and corresponding action glyphs.
The session menu gains the same restrained heading and removes the empty live
footer. Its confirmation has a smaller centered surface. Additional height is
reserved when simulation or an error needs a footer, and short displays scroll.

Up and Down move through rows; Right or Enter activates an available row.
Left and Escape return from central submenus, and close a root action list.
Unavailable entries remain visible and inert. Session confirmation starts on
Cancel: Right moves to Confirm, Left returns to Cancel or the action list,
and Escape cancels. Confirm still requires Enter or a pointer click. All
existing action routes and system policy remain in place.

Ten targeted Qt test cases passed, covering central root and every submenu,
capture mode, session actions, confirmation, keyboard return, unavailable
entries and compact and wide windows. The geometry check caught a partially
clipped final row in preview; increasing the session height corrected it, and
an offscreen bounds assertion and a later private capture confirmed the fix.
A private confirmation capture exposed excess vertical space; the shorter
confirmation was then captured and its buttons checked for clipping.
Private Wayland checks exercised 18 surfaces at scales 1, 1.25, 1.5 and 2,
plus all three central-to-confirmation routes and error reporting using
`/usr/bin/false` in the disposable shell. No real session or power action was
invoked. The full 140-test Python run had two previously recorded notification
failures and three skips; its straight-bar Qt suite reported 81 passes. A
separate straight-bar run reported the previously documented intermittent
Wi-Fi fixture-height failure (285 versus 227); menu cases passed.

After deployment, the three installed QML files matched the reviewed files.
Live IPC opened and closed both session and central layers; Hyprland reported
no configuration errors. The reference screenshots were inspected locally and
were not copied to the repository. Physical appearance, pointer and keyboard
acceptance remain open.

## Recovery

The previous installed shell is retained at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-m8ib3tlz/straight-bar`.
An intermediate version before the confirmation-height refinement is retained
at `/usr/local/share/myarchlinux/resource-backups/shortcut-window-8kw3l9bm/straight-bar`.
Before restoring it, compare and preserve any later changes, then exchange the
installed tree and snapshot atomically and notify the watched old `shell.qml`
inode as described in the [central menu guide](../visual/straight-bar/central-menu.md).
Verify the shell log and menu IPC after recovery. Keep both trees.

## Previous round — System session menu

- **Round** `system-session-menu`
- **Status** Deployed and verified; physical acceptance pending
- **Comparison base** `6c43f801257c0fcc9750be5fdbbca6df4f8f81dd` on `main`
- **Published plan** `0b3da6d` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner checks Super+Escape, the confirmation controls and real session and power operations when convenient.

## Owner instruction

> Você tem permissão total para fazer tudo.
>
> Vamos implementar a função de desligar, reiniciar e sair.
> O menu do sistema deve aparecer com bind Super + esc.

The owner authorizes implementation and reversible deployment. Connect the
existing session-menu design to the active shell, with Super+Escape opening it.
Provide keyboard and pointer navigation, confirmation and cancellation for
logout, reboot and poweroff, route existing System menu actions consistently,
and keep existing lock, saver and supported sleep behavior. Use the compositor's
session exit and the system power manager, report failures, and do not execute
real logout or power operations during verification. Test behavior and command
selection with isolated fixtures, verify the binding and shell reload live,
preserve the previous installed files and record rollback. Publish this plan
before implementation.

## Result, verification and review

The existing session preview is now available in the live shell. Super+Escape
toggles it. Saver and lock use the existing power service; suspend and
hibernate remain capability-gated. Logout, reboot and poweroff require a
confirmation with Cancel initially focused. Escape cancels. The central
System menu opens the corresponding confirmation. Logout requests
`hyprctl dispatch 'hl.dsp.exit()'`; reboot and poweroff use systemctl with
fixed argument lists. A nonzero exit or a rejected compositor reply is shown
in the menu. Existing Super+Shift+Escape still exits immediately.

The straight-bar offscreen suite passed 79 Qt cases, including action
selection, cancellation, confirmation, requested-action routing and fixed
command mapping. The two Hyprland module tests passed, and `luac -p` accepted
the binding module. A nested private compositor exercised the new surface,
Escape and backdrop at scales 1, 1.25, 1.5 and 2. Its copied shell replaced
the three commands with `/usr/bin/false`: confirmation, cancellation, failure
reporting and all three central-menu handoffs worked without invoking a real
system action. The first private run completed successfully. The follow-up
reached all checks, including the three menu handoffs, but exited with a
temporary-directory cleanup error after the checks: empty runtime directories
appeared during removal. No matching private compositor process remained;
the remaining empty directories were removed separately. A separate private Hyprland
accepted the actual logout dispatcher, replied `ok` and exited normally.
No real reboot, shutdown or live session exit was requested during testing.

The full `python -m unittest discover -s tests -v` run reported 140 tests,
two failures and three skips. The failures were the previously recorded
compact notification focus on resize and notification geometry cases.

The live installed shell and binding matched the reviewed files after
deployment. Hyprland reload returned `ok`, configuration errors were empty,
and the binding inventory showed one Super+Escape menu binding and the
existing Super+Shift+Escape exit binding. The personal `br` layout remained
effective. Shell IPC opened the `myarch-session` layer with the dismissal
backdrop and closed it. Physical input, real power policy authorization and
actual shutdown, restart and logout remain for owner acceptance.
Read-only logind `CanPowerOff` and `CanReboot` calls returned `yes` from the
inspection process; that does not replace an action from the graphical session.

## Recovery

The prior shell tree is at
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-2jfzf27z/straight-bar`.
The prior binding is at
`/var/backups/myarch-hyprland/bindings-si9a7ck6/defaults/bindings.lua`.
Before restoring, compare and preserve subsequent changes. Atomically exchange
the installed shell tree with its snapshot and notify the watched old
`shell.qml` inode as described in the [central menu recovery guide](../visual/straight-bar/central-menu.md).
Restore the saved binding with a staged mode-0644 atomic rename, reload
Hyprland, check `hyprctl configerrors` and verify shell IPC and bindings. Keep
both snapshots; reverting the shell removes the new session menu.

## Previous round — Brazilian ABNT2 keyboard

- **Round** `personal-brazilian-keyboard`
- **Status** Completed; physical keyboard acceptance pending
- **Comparison base** `7110b8d43ed4de7c43985140a9edfecddfef8d51` on `main`
- **Published plan** `413578c` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** The owner checks ABNT2 keys, accents and shortcuts on the physical keyboard; Codex resumes the performance study prototype when requested.

## Owner instruction

> na pasta hypr, troque meu teclado para br abnt2. seguindo as recomendacoes de nosso sistema.

The owner authorizes changing the personal Hyprland keyboard layout. Follow the
project's category layering: create `~/.config/hypr/input.lua` with only
`kb_layout = "br"`, leaving shared defaults and other input settings intact.
The installed XKB symbols identify the default `br` layout as ABNT2. Inspect
existing personal overrides and the active session, reload the configuration,
and verify the effective option, keyboard layouts and configuration errors.
Record recovery and physical-keyboard acceptance separately. Publish this plan
before changing the personal configuration.

## Result, review and recovery

The personal file `~/.config/hypr/input.lua` did not exist before this round.
It now contains only `hl.config({ input = { kb_layout = "br" } })` and has
mode 0600. The shared default remains US; no personal input overrides were
found in the other existing personal files. The XKB symbols installed on the
notebook identify `br(abnt2)` as the default for `br`. `xkbcli compile-keymap
--layout br` succeeded and showed the cedilla mapping.

On Hyprland 0.57.2, `luac -p` accepted the file and `hyprctl reload` returned
`ok`. `hyprctl getoption input:kb_layout` changed from `us` to `br`, the
variant remains empty, and `hyprctl devices` reports Portuguese (Brazil) for
all five listed keyboards, including the main device. `hyprctl configerrors`
was empty before and after. Follow-mouse remains 1 and natural scrolling
remains disabled. The two `test_hyprland_modules.py` tests passed. These
checks do not demonstrate physical key positions, accents or shortcut feel.

The full `python -m unittest discover -s tests -v` run reported 140 tests,
two failures and three skips. The failures were the previously recorded
compact notification focus on resize and notification geometry tests; they
are outside this keyboard change. `git diff --check` passed.

To restore the previous US layout, first check for any later personal changes,
remove the keyboard override from `~/.config/hypr/input.lua` (or remove the
file if it still contains only this override), then run `hyprctl reload` and
check `hyprctl configerrors` and `hyprctl getoption input:kb_layout`.

## Previous round — ImageMagick for capture verification

- **Round** `imagemagick-capture-verification`
- **Status** Completed
- **Comparison base** `7e2ddb91cda763a7884f18863f78112e05ef5851` on `main`
- **Published plan** `285af9f` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** Codex resumes the disposable graphical session and app placement prototype from the performance study round when requested.

## Owner instruction

> instale para poder usar então

The owner requests installation of ImageMagick on the development notebook.
Install it from Arch's configured repositories with its required dependencies.
Verify `magick` on the shell path, then run the capture comparison and export
tests affected by its absence. Record the package transaction and test results.

## Installation and verification

`pacman -S --needed --noconfirm imagemagick` installed the official `extra` package
`imagemagick 7.1.2.37-1` together with `liblqr 0.4.3-1` and
`libraqm 0.11.0-1`. The transaction added 22.98 MiB. `/usr/bin/magick`
reported ImageMagick 7.1.2-37 and identified a synthetic 3 × 2 RGBA image.
`pacman -Qkk imagemagick` reported 802 files and zero altered files.
`python -m unittest discover -s tests -p 'test_capture*.py' -v` passed all
11 tests, including the two comparison tests and the export test affected
by the missing command in the previous round.

`python -m unittest discover -s tests -v` ran 140 tests. The capture checks
passed, with two remaining failures in compact notification focus on resize
and notification geometry, three fixture-related skips, and zero errors.
`git diff --check` passed.

For rollback, `sudo pacman -Rs imagemagick` prompts with a list of packages
to remove. Review the list against any dependencies added since installation
before confirming the transaction.

## Previous round — Omarchy performance study applied to MyArch

- **Round** `omarchy-performance-study`
- **Status** Completed
- **Comparison base** `11c04c4b240e61d8f3f298df5263f0849b4d7b67` on `main`
- **Published plan** `25a50c5132adb3cfa1687f2e0e39d368006fa6d9` on `main`
- **Delivery** The commit publishing the result below on `main`
- **Next action** Codex prototypes graphical session and app placement in a disposable login, then verifies startup, restart and activation before considering resource weights for the live session.

## Owner instruction

> Deixei um documento de estudo do Omarchy na pasta de downloads. Use ele.

Use the owner's December 13 Omarchy performance study as research input.
Record its provenance and distinguish external observations, pinned source and
MyArch measurements. Inventory the actual session tree, renderer, surface
geometry and current memory policy. Take a passive sample using the study's
method. If supported, measure a single CPU-contention hypothesis using two
bounded sibling groups in a private compositor, comparing equal CPU weights
against a larger shell-group weight. Leave persistence and broad resource
changes for cases backed by target evidence. Record tests, limitations and
recovery in an audit and update the roadmap. The
[standing authorization](CHATGPT.md#standing-owner-authorization) covers the
read-only inspection and isolated measurements.

## Result and review

The [performance audit](../audits/2026-12-13-omarchy-performance-study.md)
records the supplied study and pinned sources, the notebook baseline, and the
private CPU-contention comparison. Hyprland and the running Quickshell
occupied separate login scopes. A user `session.slice` drop-in would miss
those processes. The passive sample recorded stable proportional memory and
zero major faults for both over 60 seconds. The CPU-weight comparison
measured 240 panel requests in nested Hyprland. Under load the median fell
from 163.7 to 85.2 ms for Wi-Fi and from 133.5 to 78.9 ms for Bluetooth.
Wi-Fi's P95 changed by about 3%, and Bluetooth's P95 increased in one of
the three pairs. Test scopes and private mounts were cleared. This round's
configuration changes were limited to the isolated probe.

`python -m py_compile tests/wayland/desktop_response_probe.py` and
`git diff --check` passed. `python -m unittest discover -s tests -v` ran 140
tests, with three failures, two errors and three skips. Missing `magick`
accounted for the capture safety failure and two image comparison errors.
The Qt failures were compact notification focus on resize and notification
geometry. The skips required the pinned source or audit fixtures. The
changed Wayland probe was exercised separately in the private comparison.

The next prototype should verify one shell owner after login and restart,
and follow a newly launched application, a desktop-entry activation and a
reused browser window through their actual scopes. Check keyboard focus,
pointer handoffs and audio under load before proposing any live resource
policy. The audit keeps memory pressure and frame pacing as separate tests.

## Previous round — Notebook responsiveness and Qt runtime

- **Round** `notebook-responsiveness`
- **Status** Applied and verified
- **Comparison base** `e829fc0e7861483c9ad28343cea2ebb4e24f97bf` on `main`
- **Next action** Measure physical input and frame pacing if stutter remains during daily use.

## Owner instruction

> faça

This accepts the preceding performance proposal. Compare the current TuneD
`powersave` profile with `balanced` on AC using paired, repeated launches and
desktop interactions in a private compositor. Measure observable window and
panel response, distinguish compositor mapping from displayed frame pacing,
and record measurement limits. Temporarily restore the original profile
after the probe, then apply a persistent choice if the comparison supports it.
Check the Quickshell/Qt build mismatch against the packaged release. If a
compatible official rebuild is unavailable, build the same Quickshell release
against the installed Qt, validate it in isolation and preserve the current
package and recovery instructions before using the replacement. Keep unrelated
packages and desktop services out of scope. Publish evidence and runtime
changes under the [standing authorization](CHATGPT.md#standing-owner-authorization).

## Measured result and live AC profile

The plan was published as `d0dd2ee`. The private comparison supported
Balanced in all six response measures. The MyArch power panel's backend saved
it for AC and the previous battery preference was preserved. Capture cadence
was similar under both profiles. See the [performance audit](../audits/2026-12-13-notebook-responsiveness.md)
for medians, the test boundary and rollback. A separate package-energy probe
showed the higher instantaneous power and temperature of Balanced under short
load. No battery lifetime claim was made.

The signed Arch package was retained for rollback, and Quickshell 0.3.2 was
rebuilt as local package `0.3.2-1.1` against the installed Qt 6.12.1. Private
Hyprland and offscreen greeter smoke checks passed. The rebuilt package was
installed and the bar restarted. Its live log shows no version mismatch,
and theme, notifications, power and panel handoffs responded. The audit also
records the failed restart command and the verified retry. The first
measurement delivery was `508e19b`. The final record and the reusable probe
are on `main`.

## Previous round — Direct panel switching by pointer

- **Round** `panel-pointer-handoff`
- **Status** Deployed and verified. Physical pointer review remains open.
- **Comparison base** `80f579678536961f78cc20d76211cc58de175396` on `main`
- **Delivery** `02286a44d464737bc61e565ab073bcb9273d8813` on `main`
- **Next action** Review physical pointer feel along with the panel motion.

## Owner instruction

> Atualmente ao clicar fora de uma janela ela fecha. Isso é bom mas pode ser melhor.
> Gostaria que tivesse como identificar quando estou clicando para abrir outra janela.
>
> EX: Ao clicar no wifi para abrir sua janela não posso clicar no bluetooth. Preciso clicar duas vezes, uma para fechar o wifi e outra para abrir  bluetooth.

The shared backdrop currently covers the bar and handles button clicks as
outside clicks. Reserve the real hit areas of panel buttons on the bar's
output and let their normal actions replace or toggle the existing panel.
Keep ordinary dismissal, Escape, the shared backdrop and its transitions.
Cover the integrated launcher and preserve its standalone route. Validate
with Wayland pointer events in isolation and publish the result. Use the
[standing authorization](CHATGPT.md#standing-owner-authorization) for a
reversible installation.

## Implementation and review

The plan was published as `42a471f`. The backdrop still paints across the
output, with its input region excluding the menu, calendar, resource monitor
and status buttons on the bar's output. Wayland delivers those clicks to the
original controls, so the shared panel router can replace the active panel and
keep the transition. A second click on the active button closes its panel.
Clicks elsewhere continue to dismiss the panel. The integrated launcher's
input follows its popup bounds, and on short outputs its scrolling list fits
below the bar so it cannot cover the buttons. The standalone launcher's layout
and outside-click entry point are unaffected.

A focused run with a private Wayland pointer verified that one click on
Bluetooth replaces Wi-Fi, that the same button toggles Bluetooth off, that
Wi-Fi replaces the launcher, and that a subsequent outside click dismisses the
panel. An earlier run caught the launcher's overlap at 640 × 360, which the
height and placement adjustment corrected. The test is in the private geometry
probe. For coordinate checks, set `MYARCH_TEST_POINTER_COORDS=1` and use a
`MYARCH_TEST_POINTER` helper accepting four absolute coordinates
(`x y width height`) in addition to its usual no-argument and `hold` modes.

The full private geometry probe passed with that helper. Escape and outside
clicks dismissed every panel and the launcher. The probe also passed four
scale checks, second-output geometry and the two-output private lock.
The full unittest run again reported 140 tests, four failures, two errors and
three skips. The results matched the recorded Wi-Fi, notification and compact
focus failures, the missing `magick` executable and the missing audit inputs.

## Installation and recovery

The live base matched the four files being replaced. They were staged in a
copy of the installed shell before atomic exchange. The previous tree remains
at `/usr/local/share/myarchlinux/experiments/visual/.straight-bar-pointer-_18t7rje`.
Quickshell logged `Configuration Loaded` at 14:39:21. Live IPC replaced Wi-Fi
with Bluetooth and then the launcher on the same backdrop and closed it.
The installed files matched the delivery and the desktop settings digest and
active theme matched their preflight values. Pointer events were exercised
only in the private compositor.

To revert, compare any subsequent edits, exchange the installed
`straight-bar` tree with the snapshot, notify the changed QML files in the
exchanged-out tree and verify the shell log and IPC. Keep both trees.

## Previous round — Minimal desktop motion

- **Round** `minimal-desktop-motion`
- **Status** Deployed and verified. Physical motion review remains open.
- **Comparison base** `ae792dddcdef9462668802b4763837c9a6bd33fe` on `main`
- **Next action** Review motion on the physical display before tuning additional surfaces.
- **Delivery** `cc76fff905614ee262562a252d07dfbf6794cef3` on `main`

## Owner instruction

> Agora vamos trabalhar em todas as animações do sistema. Desde as janelas do hyprland as configurações do quickshell.
>
> As animações devem ser fluidas e minimalistas. Essa será nossa filosofia.
>
> Quero animações para trocar de workspaces (hyprland e quickshell na bar).
> Animações abrir uma janela do quickshell.
> Animação com transição para uma janela do quickshell virar outra.

## Plan and authorization

Use restrained, short motion with no bounce across Hyprland application windows,
workspace changes and Quickshell surfaces. Animate the active workspace marker
without delaying selection. Use synchronized surface fades and a persistent
dismissal backdrop for a Quickshell panel handoff, including the launcher.
Keep current panel routing and immediate input ownership, and reuse existing
window geometry and dismissal behavior. Verify the animation configuration,
workspace changes, panel opening and replacement, rapid input and teardown in
isolated Qt and Hyprland tests. Record the motion philosophy, review the result,
publish and prepare a reversible live installation. The earlier picker-only
installation approval did not cover changing the live Hyprland configuration.

## Result and review

The plan was published as `87a26ad`. Hyprland now uses 180 ms of short
directional travel and fade for workspace changes. Application windows use a
97% scale transition with 180 ms entry and 130 ms exit. Interactive layer
windows use matching 140 ms fades, including the launcher. The outgoing layer
is released immediately for input. A shared backdrop per output stays mapped
as the destination takes over. The capture menu can hand off directly to the
recording options. Screen captures still wait for the menu and its backdrop
to clear. The bar reuses one moving marker instead of recreating the
selection background inside each workspace cell. See the
[motion decision](../decisions/0006-desktop-motion.md) and
[animation guide](hyprland/animations.md).

The Qt straight-bar suite reported 77 passes, including workspace marker
movement, wheel and keyboard input, and the known Wi-Fi fixture-height failure.
The private Hyprland 0.57.2 integration accepted the configured styles and
passed workspace shortcuts, real virtual-keyboard input, rapid switching,
launcher replacement, backdrop identity across handoffs and cleanup by Escape.
The separate private geometry probe passed Escape and outside clicks for all
panels and the launcher, four scale checks and second-output geometry. Quickshell reported
the previously documented build/runtime mismatch in the private Quickshell
log. These checks cover configuration and interaction, while the visual feel
and frame pacing on the notebook still need physical review.

`python -m unittest discover -s tests -v` ran 140 tests with four failures,
two errors and three skips. The failures and errors were the recorded Wi-Fi,
compact focus and notification geometry cases and three capture tests that
require the missing `magick` executable. The skips required the external
Minflair audit inputs. Both private Wayland probes completed successfully.
`git diff --check` passed.

## Live installation and rollback

The owner approved the installation and gave standing authorization for
project work. The [workflow](CHATGPT.md#standing-owner-authorization) preserves
the instruction verbatim.

All six installed runtime files matched the comparison base. The updated
Hyprland module and five Quickshell files were staged in copies of the
installed trees. The two trees were exchanged individually using
`renameat2(RENAME_EXCHANGE)`. The previous trees are preserved beside the
live ones under `/usr/local/share/myarchlinux/experiments/visual/`:

- `.hyprland-motion-eggledcf`
- `.straight-bar-motion-7k7nkduv`

Hyprland reloaded without configuration errors. Its running animation table
reported the expected `myarchMotion` curve, 97% application window scaling,
6% workspace travel and matching layer fades. Quickshell logged
`Configuration Loaded` at 14:27:01 after notifying the moved QML files, and all
six installed files matched the delivery. IPC replaced themes with wallpapers,
then with the launcher, while the same dismissal backdrop stayed mapped.
The backdrop disappeared on close. The active theme and desktop settings
file were verified before and after the checks. Physical keyboard and pointer
input were exercised in the previously reported private compositor through
virtual devices. Live verification used IPC and layer inspection.

To roll back, compare and preserve later changes first. Exchange `hyprland`
and `straight-bar` with their respective snapshots, notify the exchanged-out
QML files watched by Quickshell and use `hyprctl reload` for Hyprland. Verify
the animation table, compositor errors and shell IPC. The
[exchange example](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
shows the atomic operation. Use the two snapshot paths above and retain both
versions. Physical frame pacing and visual acceptance remain open.

## Previous round — Picker arrow navigation correction

## Authorized correction — vertical arrow behavior

- **Round** `picker-vertical-arrows`
- **Status** Deployed; owner physical acceptance pending
- **Comparison base** `997f1dae2d82819e3a360b385dbfb7e50d8726f3` on `main`
- **Next actor** Owner: verify Up/Down on the physical keyboard in both pickers.

### Owner instruction

> Ao apertar a seta para cima ele volta para a primeira opção mas a seta para baixo não desce. Deixe tudo mais coerente.

### Plan and authorization

In a single-row gallery, make Up/Down select the preceding/following option,
just as Left/Right do. In a multi-row gallery, Up/Down move between rows while
preserving the column where possible, and remain at the boundary when there is
no adjacent row. Keep activation, filtering, empty lists, scrolling and modified
text-editing keys intact. Add focused single-row and multi-row Qt coverage for
both pickers and verify vertical keys through the private Hyprland seat. Publish
the plan, changes and results. The owner's prior authorization for the same
reversible live picker deployment remains applicable in this session; verify
the installed base, preserve the prior tree, exchange and verify the reload.

### Result and verification

The plan was published as `a9b41a4`. The prior implementation always used a
column-sized vertical jump; in a one-row gallery Up clamped to the first item
and Down did not move. Single-row Up/Down now move one option at a time and
stop at the ends. With multiple rows they move by one row, stop at the first and
last rows, and choose the last available item when the next row is incomplete.
Horizontal navigation, search, activation and scrolling remain supported.

The focused Qt picker suite passed five cases, covering both pickers in a
single row, top and bottom boundaries, multiple rows, compact screens, empty
and filtered lists, scrolling and modified text keys. The broader offscreen
straight-bar suite reported 77 passes and the previously documented Wi-Fi
fixture-height failure. The private nested Hyprland integration passed with
Up and Down delivered to both real picker surfaces by virtual keyboard; a
preceding run exposed the need to wait for compositor focus before injection.
The complete private integration, including existing theme, clipboard and
configuration checks, passed after that test adjustment. Physical input still
needs owner acceptance.

### Deployment and recovery

The delivery `e147e5bfd6ff4e62f2277ac84f8ae4f13205ac06` was published and
verified on the remote. The installed gallery matched the comparison base, the
entire installed tree was copied and the updated `AppearanceGallery.qml` was
staged before atomic exchange. The original tree is preserved at
`/usr/local/share/myarchlinux/experiments/visual/.straight-bar-arrows-qoaysyqd`.
The installed gallery matches the delivery; theme IPC reported `veredas-light`
with no error before and after. No theme or wallpaper was selected during
deployment.

Touching the moved old `shell.qml` alone did not produce a reload in this
round. The live process still watched the moved old `AppearanceGallery.qml`;
touching that changed component triggered `Reloading configuration` and
`Configuration Loaded` at 14:11:14. The log showed no new warning after the
reload. This is a runtime reload check, not physical key acceptance.

To roll back, first compare and preserve any subsequent changes. Exchange
`straight-bar` and `.straight-bar-arrows-qoaysyqd` atomically in their shared
parent, notify the watcher for the exchanged-out changed component, and verify
the reload, IPC and logs. Preserve both trees and user data. The
[theme guide](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
illustrates the exchange; unlike the earlier root-file notification, notifying
the changed component was necessary in this deployment.

## Previous round — Picker sizing and arrow navigation

## Authorized round — picker sizing and navigation

- **Round** `picker-sizing-navigation`
- **Status** Deployed; owner physical acceptance pending
- **Comparison base** `72528bc24bf7426a251b12facc24575375e08e93` on `main`
- **Next actor** Owner: review sizing and physical arrow keys in both pickers.

### Owner instruction

> Aumente o tamanho do seletor de temas.
> Faça o seletor de wallpapers seguir um tamanho parecido do seletor de temas.
> Observe na ultima print que tirei (na pasta de prints) que tem um espaço sobrando no seltor de temas.
> Corrija a navegação por setas do seltor de temas e wallpapers.

### Plan and authorization

Inspect the owner's latest screenshots and compare their timestamps with the
deployed state. Increase the theme picker and give the wallpaper picker similar
proportions, while sizing both to their content and screen, avoiding unused
space, and keeping scrolling for larger collections. Repair intuitive arrow
navigation in both pickers, including theme search focus, and preserve typing,
mode selection, mouse activation and wallpaper validation. Verify geometry,
single- and multi-row selection, empty and filtered lists, keyboard activation,
scrolling and compact screens with isolated tests; record the evidence and
review. Publish the plan before implementation and commit and push the result.
The owner's earlier authorization for the same reversible picker deployment in
this session remains applicable to this refinement. Recheck the installed base,
stage and exchange the revised files, retain the old tree, and verify reload.

### Implementation and verification

The plan was published as `b3b643c`. The two latest owner screenshots were
captured before the previous deployment; the theme screenshot showed the
reported extra space. The new gallery computes height from visible rows and
header instead of reserving a fixed excess, caps the height to two rows before
scrolling, and uses the same 680-pixel maximum width for themes and wallpapers.
For equal item counts the two windows have the same height. Screen bounds and
compact two-column layouts remain in effect. Plain arrow keys navigate in both
galleries, including while the theme search has focus; modified arrows retain
text editing. Return activates the selected item.

The focused Qt picker suite passed all five cases, including one-row geometry,
multi-row scrolling, both arrow axes, search filtering, empty results, modified
text navigation and compact width. The wider offscreen straight-bar suite
reported 77 passes and the previously recorded Wi-Fi fixture-height failure.
The private nested Hyprland integration completed successfully, including both
picker sizes and arrow navigation using a persistent virtual keyboard, plus the
existing theme, reload, clipboard and configuration probes. The first private
attempt used a transient virtual keyboard and lost seat focus when that device
exited; a follow-up found and fixed the test's own failure to restore the theme.
No physical-seat or physical multi-output acceptance is claimed.

### Deployment and recovery

The delivery `e1e1a966d0f0705d79d5a6e8e6682f9fd147bde5` was published and
verified on the remote. The two installed files matched the comparison base;
the unchanged installed tree was copied, the revised `AppearanceGallery.qml`
and `shell.qml` were substituted, and the two trees were atomically exchanged.
The original is preserved as
`/usr/local/share/myarchlinux/experiments/visual/.straight-bar-sizing-xya9n9up`.
Quickshell logged successful reload at 14:04:51. Both installed files match the
delivery, theme IPC reported `lula-light` with no error, and both panel toggles
returned success. The desktop settings file had the same SHA-256 before and
after the reload. These runtime checks did not simulate physical seat input.

To undo, compare any subsequent changes and atomically exchange the installed
`straight-bar` tree with `.straight-bar-sizing-xya9n9up` in the same parent,
then touch the exchanged-out `shell.qml` for the watcher and verify IPC and
logs. The [theme guide](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
contains the tested `renameat2` exchange pattern; use only these straight-bar
paths, preserve both trees and avoid overwriting subsequent personal changes.

## Previous round — Theme and wallpaper picker refinement

## Authorized round — picker refinement

- **Round** `theme-wallpaper-picker-refinement`
- **Status** Deployed; owner physical acceptance pending
- **Comparison base** `ebefd250cce0d749e5649fb6f9de1cca6b3da10d` on `main`
- **Next actor** Owner: review both pickers and direct wallpaper selection in the real session.

### Owner instruction

> Verifique por que aparece "Recursos do tma parcialmente suportados" no seletor de temas.
> Refaça o design da janela de wallpapers para ela ser o mesmo design do seletor de temas, mas sem nome de wallpaper, opção para busca, pasta, ou botão de aplicar etc. Extremamente minimalista, somente wallpapers.
> Deixe a janela de tema um pouco maior.

### Plan and authorization

Inspect the compatibility flags and their concrete causes for the six paired
themes, distinguishing supported resources from outstanding limitations.
Redesign the wallpaper picker as a minimal theme-style gallery of artwork,
without names, search, folder navigation or Apply controls. Activate a chosen
wallpaper directly while retaining safe image/video validation, error feedback,
keyboard navigation and the existing per-theme collection and persistence.
Enlarge the theme window moderately, respecting small outputs. Exercise relevant
isolated Qt and theme tests, review the diff, document findings and remaining
physical acceptance, then commit and push. This request authorizes repository
changes; live deployment requires separate authorization under the workflow.

### Result and review

The plan was published at `2a88152`. At the comparison base, all six owner
variants reported `shell-gradient`: discovery warned whenever a gradient
contained spaces even after valid Hyprland gradients had been implemented.
Discovery now warns only when gradient validation fails; other compatibility
warnings remain. Live local artwork was available in this inspection, and the
six variants reported only this stale warning. Missing artwork or unsupported
application resources can still produce other warnings in other environments.

The wallpaper picker now shares the theme picker's three-column card treatment,
with two columns on narrow outputs. It shows no wallpaper names, search, folder
browser, color-reset control or Apply button. Clicking a card or using arrow
keys and Enter validates and applies that image or video directly. Per-theme
collections, current selections, keyboard access and error messages remain.
Theme and wallpaper windows are 520 logical pixels wide at most, bounded by the
output; the theme window was previously 452 pixels wide. Add personal images
through the documented per-theme collection directory.

On Qt 6.12.1, `test_directory_themes.py` passed 11 tests and
`test_straight_bar_theme.py` passed 13. The straight-bar offscreen suite passed
the picker cases, including compact/wide geometry, mouse and keyboard selection,
invalid images and collections; the previously recorded Wi-Fi fixture height
failure remains. An isolated multimedia test including direct video activation
passed outside the sandbox with temporary runtime and disconnected audio;
inside the sandbox its backend was blocked and timed out. A reentrancy warning
found by this video test was fixed by deferring application until the next event
turn. No physical desktop or multi-output review was performed.

The required `python -m unittest discover -s tests -v` run reported 140 tests,
17 failures, four errors and three skips. It included the known Wi-Fi and compact
focus failures, a separate notification geometry failure, missing `magick`, and
private bus, recording and multimedia failures with sandbox permission errors.
Those results are not a clean full-suite pass; the independently rerun multimedia
test passed in the isolated unrestricted environment described above.
`git diff --check` passed. Review found no other in-scope blocking issue in the
source changes; video and physical acceptance remain bounded by the evidence.

### Proposed reversible deployment

The five installed files `AppearanceGallery.qml`, `ThemePicker.qml`,
`WallpaperPicker.qml`, `shell.qml` and `theme_catalog.py` matched `ebefd25`
when inspected. After explicit owner authorization, recheck those hashes and
the published delivery, copy the current installed tree into a uniquely named
sibling staging directory, replace only those five files from the delivery,
preserve permissions, and atomically exchange the staged and installed trees.
Retain the exchanged-out original as the rollback snapshot. Trigger the watched
old `shell.qml` to reload, verify the shell and picker IPC without changing the
saved theme or wallpaper, and record the exact snapshot path. If verification
fails, exchange the directories back and trigger the old watch again. Preserve
all snapshots, theme assets and personal settings; visual and physical input
acceptance remain for the owner. See the previously exercised exchange procedure
in [the theme guide](../visual/straight-bar/themes/theme-system.md#validation-and-recovery).

The workflow's live-deployment authorization requirement is in
[CHATGPT.md](CHATGPT.md#desktop-to-notebook-ssh-workflow).

### Live deployment and recovery

Owner authorization after the delivery was published:

> autorizo

The published delivery was `3035f74abbc6d564ffe82a2cff76dbbcbedd83dc`.
The five installed files matched `ebefd25` before staging, and the source files
matched the published delivery. A copy of the entire installed tree was staged,
the five revised files were substituted, and the two trees were exchanged with
`renameat2(RENAME_EXCHANGE)`. The preserved original is
`/usr/local/share/myarchlinux/experiments/visual/.straight-bar-picker-4zhpenzb`.
The watched old `shell.qml` was touched after the exchange; the live log recorded
the reload and `Configuration Loaded` at 13:54. All five installed files then
matched the delivery. The installed catalog reported six valid owner variants
with empty compatibility warning lists in this environment. Theme IPC reported
`lula-light` before and after, with no application error and all reported
adapters applied. Theme and wallpaper panel IPC each returned success when
opened and closed; no wallpaper selection was performed. The log showed no
new warning after this reload. The previously documented Qt build/runtime
version warning remains. These checks do not replace physical visual, pointer,
keyboard, video and multi-output acceptance.

For rollback, first compare and preserve any subsequent changes. Atomically
exchange `straight-bar` with `.straight-bar-picker-4zhpenzb` within
`/usr/local/share/myarchlinux/experiments/visual`, then touch `shell.qml` in
the exchanged-out directory to notify the existing watcher. The
[documented renameat2 procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
illustrates the operation; use only the straight-bar paths for this round.
Verify IPC and logs after restoring, and retain both directories and user data.

## Previous round — Omarchy-compatible theme format

- **Round** `omarchy-theme-format`
- **Status** Three paired themes deployed; physical review pending
- **Comparison base** `3d38023` on `main`
- **Next actor** Owner: review the six variants and their wallpapers in the real session

## Owner instruction and authorization

> Vamos recriar o formato de tema do Omarchy então.
> Implemente tudo, leve o tempo que for. Não cometa erros, sem bugs e revise tudo no final.

Adopt directory-based `colors.toml`, `preview.png` and `backgrounds/` theme
sources compatible with the documented Omarchy format, including legacy theme
palettes where feasible. Preserve existing built-in and personal JSON themes,
current settings, wallpaper selections, shell design, and the existing theme
adapters with reversible deployment. Discover and validate themes as data,
map their colors to MyArch's semantic and ANSI palette, show real previews and
per-theme images, and make unsupported features explicit. Avoid executing
third-party theme code or modifying Omarchy's installation. Inspect and pin the
upstream format, test real and synthetic themes in isolated environments,
review edge cases, test startup, switching, persistence and failure recovery,
then document compatibility limits. Publish plan, results and recovery,
commit and push without force. No new theme artwork is requested.

The [previous wallpaper round](https://github.com/PedroAugustoOK/myarchlinux/blob/3d38023/docs/project/current-task.md)
remains deployed pending physical review.

## Delivered foundation and review

MyArch now discovers `colors.toml` theme directories in its own user and
installed paths and the documented Omarchy user and system paths. It also
accepts legacy Alacritty palettes, translates semantic and ANSI colors,
selects a first still background when no choice has been saved, reads per-theme
backgrounds and preview images, and keeps JSON themes and saved choices. Light
mode sets the desktop preference and generates both Foot color sections. Theme
files are treated as data and unsupported resources are flagged. Installing a
new directory theme is detected when reopening the theme picker; the active or
in-flight palette remains stable on rescans.

**This is not 100% compatibility.** Video backgrounds, application-specific
overrides, Omarchy templates and icon-palette generation remain unsupported;
existing bundled MyArch themes remain JSON rather than migrated directories.
Color mapping uses fallbacks where the shells have different roles, and exact
visual parity is unverified. These are remaining tasks, not completed work.
No theme artwork or third-party source was imported into the project. See the
[theme guide](../visual/straight-bar/themes/theme-system.md#directory-themes-and-omarchy-compatibility)
and [decision](../decisions/0005-directory-theme-compatibility.md).

- Published plan `359a742`, base `3d38023`; upstream Omarchy reference
  `3f284359768be4dce2bfe0ad23fd92bcfe515d6b`. All 24 official theme directories
  from that revision produced valid mapped palettes; this is a parsing check,
  not a claim of rendered or application compatibility for all themes.
- Five directory-catalog unit tests cover modern/legacy data, invalid input,
  duplicate precedence, images, light mode and unsupported video detection.
  Nineteen focused theme tests passed after the Foot light-mode change. Qt
  checks passed for directory data, existing theme picker, collections, and
  compact/wide layouts.
- A private Hyprland run verified discovery after opening the picker, switch,
  first background selection, restart restoration, JSON compatibility, failed
  application rollback and saved previous wallpaper restoration. A separate
  private geometry run checked dismissal and four scales. These checks do not
  establish physical appearance or behavior of unsupported resources.
- A full suite run during development reported 129 tests, four failures, two
  errors and three skips; the failures match previously documented capture,
  Island and Wi-Fi fixture failures and missing ImageMagick `magick`. The run
  overlapped subsequent bounded edits; focused tests were rerun on the final
  changes. It does not establish a clean full suite.
- The installed originals matched base before deployment and were saved under
  `~/.local/state/myarchlinux/backups/omarchy-themes-1Rpx2zOT/` along with
  private snapshots of relevant settings. Installed files match source;
  live theme and notification IPC responded, theme and wallpaper settings were
  unchanged, and `foot --check-config` passed after the reload.

## Recovery and next action

Compare the saved files against the installed shell and preserve later work.
Restore the saved QML files, `apply_theme.py`, `myarch-foot.py` and
`appearance/DesktopTheme.qml` to the installed straight-bar directory, with
`shell.qml` last to reload. The added `theme_catalog.py` can remain unused.
The saved settings are private historical snapshots: inspect before restoring
because settings may have changed since. No user theme or image folders need
be deleted.

Next: continue compatibility work for animated wallpaper playback and
application-specific theme resources, with explicit supported-format and
safety tests; then broaden real-theme rendering and cross-version coverage.
The owner can review the current palette/preview implementation on the physical
session. Do not label the system fully compatible until those remaining tasks
are implemented and validated.

## Owner-authorized continuation

> Implemente o resto do trabalho restante.

Continue the same round: implement and verify remaining theme-format support,
including animated backgrounds, safe application-specific theme data, template
and icon-palette support, migration of existing built-in themes, and expanded
compatibility coverage. Preserve personal configurations and existing images;
use isolated fixtures and a reversible live deployment. Record tested support
and any remaining limitations precisely. The user has not requested new theme
artwork. Publish this plan before continuing implementation.

### Continuation result, review and recovery

The six existing built-in themes now have directory-format `colors.toml`
sources with MyArch role metadata; the existing JSON catalog remains a fallback
and personal JSON entries remain supported. Tests compare every migrated
palette, ANSI value, name and artwork index against the original. No new theme
or wallpaper artwork was generated.

The wallpaper picker recognizes supported video files, validates them with Qt
Multimedia, and plays them in a loop on each output, with audio only on the first output.
Preview playback remains muted. Fullscreen coverage of each active workspace
and the MyArch screensaver suspend playback on the affected output. A matching
`loops/` video for a selected still plays muted on AC and falls back to the
still on battery; the still remains the saved wallpaper. Invalid or missing
videos cannot be applied from the picker. The video component is loaded
lazily, preserving startup if the multimedia module is absent. On this host,
`qt6-multimedia` and `qt6-multimedia-ffmpeg` 6.12.1-1 were newly installed;
the transaction installed only those two packages. The portability dependency
is documented in the Arch reinstall guide.

Theme directories can supply Foot color overrides; only validated color keys
are read, and executable or unrelated Foot settings are ignored. Selected
colors apply to both dark/light Foot sections, new Foot launches and live
retint. User Foot templates support bounded color, strip, RGB, mix and gradient
expressions; the template renderer never executes theme code. Selected
`bar`/`menu` colors in `shell.toml` and its matching section files are mapped
to MyArch roles. Validated Hyprland border gradients are applied while
respecting personal border overrides. An `icon_mark` or accent selects the
nearest already-installed Colloid color variant rather than installing or
copying an icon pack. Unsupported resources remain flagged in the picker.

- The private Wayland run played and stopped a synthetic temporary video,
  checked Escape/outside clicks for 17 panels, and passed four scales and a
  rotated second-output geometry check. The private Hyprland run exercised
  migrated palettes, new-theme discovery, Foot overrides, shell colors,
  gradients, first wallpaper choice, restart and rollback. The video fixture
  was created only inside temporary test storage.
- On final source, 23 focused theme tests, the video playback/invalid-file
  test, and six Qt picker/layout checks passed. The pinned Omarchy revision's
  24 official palette directories still parse. These checks do not establish
  exact appearance of every third-party theme or codec.
- The full suite run during development reported 135 tests, four failures,
  two errors and three skips, matching previously recorded failures in
  capture, Island and Wi-Fi fixtures and missing ImageMagick `magick`. It
  overlapped subsequent edits; focused tests and private checks were repeated
  on the applicable final code. It does not establish a clean full suite.
- Deployed files match source. The live shell reported theme and notification
  services ready; theme and wallpaper settings matched the pre-deployment
  snapshot and Foot configuration passed `foot --check-config`. Originals and
  settings snapshots are under
  `~/.local/state/myarchlinux/backups/theme-compat-0N6esdgg/`.

Compatibility remains incomplete: exact Omarchy intro crossfades and login
intros, pausing video under ordinary covering windows or external lock screens,
exact Omarchy icon generation, full per-surface
shell styling, all template consumers and non-Foot application-specific theme
files are not implemented. Some colors are approximated, and physical-seat
video, multiple displays and real community themes still need acceptance. This
is an explicit remaining task, not a claim of 100% compatibility.

Recovery: compare and restore the seven previously installed files from the
snapshot under `/usr/local/share/myarchlinux/experiments/visual/straight-bar/`,
with `shell.qml` last. Added video/template helpers and packaged theme folders
can remain unused. Preserve later user settings before considering the private
settings snapshot. The two newly installed multimedia packages can be retained;
review other dependents before any later package removal. Do not delete user
themes or wallpapers.

Next: continue with remaining app-specific adapters and full template consumers,
then evaluate icon parity, exact intro crossfades and external-lock behavior using
isolated fixtures and real application acceptance. Do not mark full Omarchy
compatibility complete until the identified gaps are implemented and tested.

#### Video playback follow-up and verification

Direct video wallpapers now play audio only on the first output; previews and
still-image companions are muted. A private Hyprland fixture confirmed the
video pauses under true fullscreen and resumes after exiting fullscreen. The
MyArch screensaver also suspends the video. Matching `loops/` media for a still
are played on AC and fall back to the still on battery. Matching `intros/`
media play once for a new image selection, then hand off to the loop or still;
they are not replayed on a shell reload. Invalid media fall back to the still
or theme color and show an error. The exact upstream intro crossfade, fresh
login intro and detection of ordinary covering windows or external lock
screens remain open.

Three focused wallpaper helper tests, the Qt Multimedia playback, looping,
one-shot and invalid selection test, and 23 theme-focused tests passed. A
private Wayland test also exercised direct playback, fullscreen pause/resume,
invalid-video fallback, an intro-to-loop handoff, AC/battery fallback, panel
dismissal and four scales. Temporary test media were not installed. Repeated
live IPC checks confirmed the selected theme and wallpaper remained unchanged.
Additional intermediate shell snapshots are at
`~/.local/state/myarchlinux/backups/wallpaper-playback-iZmmYiaN/`,
`~/.local/state/myarchlinux/backups/wallpaper-loops-Q4ONifwA/`,
`~/.local/state/myarchlinux/backups/wallpaper-intros-Gpl7Bp6a/`, and
`~/.local/state/myarchlinux/backups/wallpaper-fallback-4kpWEWKu/`; the earlier
`theme-compat-0N6esdgg` snapshot remains the pre-continuation recovery point.

## Owner correction — fixed Colloid icons

> não precisamos da geração de ícones, eles serão sempre o colloid.

Use the existing `Colloid` icon theme for every applied palette, including
legacy and imported themes. Stop choosing variants from theme colors; preserve
legacy catalog data, existing icon files and personal themes. If Colloid is not
installed, retain the existing icon setting and report the applicable behavior.
Verify the fixed choice and missing-theme fallback in isolated tests, then make a
reversible live update. Remove icon generation from the remaining work while
keeping the other compatibility gaps visible. Publish this authorization and
plan before implementation.

### Result, review and recovery

The plan was published as `61e4b72`. Directory themes now use `Colloid`
regardless of their icon colors, and the theme helper selects only that base
icon theme for both directory and legacy palettes. Existing variant metadata
is still validated and preserved, but no longer selects a variant. If the base
theme is unavailable, the helper leaves the current desktop icon setting
unchanged. Theme icon data is intentionally ignored, not treated as a request
to generate icons. No existing icon files or personal themes were removed.

The 23 theme-focused tests passed, including legacy variant selection and the
missing-Colloid fallback. The private Hyprland integration passed theme
application, restart and rollback. The updated helper and catalog are deployed;
live IPC reported no application error and the desktop icon setting is
`Colloid`. The selected theme and wallpaper were preserved.

The original deployed helper and catalog, desktop settings and generated theme
data are in `~/.local/state/myarchlinux/backups/fixed-colloid-48SRMm11/`; the
previous desktop icon setting is recorded in its `icon-theme.txt`. To undo this
milestone, restore the two original files to the straight-bar installation and
restore that recorded setting with `gsettings` from the desktop session,
checking for subsequent changes first. Existing variants remain installed.

Icon generation is excluded from the remaining work by owner direction. Next:
continue app-specific adapters and template consumers, followed by the pending
video transition and external-lock work and physical acceptance. Complete
Omarchy compatibility has not yet been established.

## Owner authorization — three paired themes

> Todos nossos temas terão duas versões, clara e escura.
> Esses são meus temas atuais:
> https://github.com/PedroAugustoOK/omarchy-lula-light-theme
> https://github.com/PedroAugustoOK/omarchy-lula-theme
> https://github.com/PedroAugustoOK/omarchy-oraculo-theme
> https://github.com/PedroAugustoOK/omarchy-oraculo-light-theme
> https://github.com/PedroAugustoOK/omarchy-veredas-theme
> https://github.com/PedroAugustoOK/omarchy-veredas-dark-theme
>
> Eles serão nossos únicos temas do sistema por enquanto, delete os outros.
> Deve aparecer somente o nome EX: Oraculo, o quer irá mudar se é light ou dark é a opção já presente na janela.

Comparison base: `266195fc033cf9cd97afae2a57f67bf4a54ec7fc`. This request
authorizes replacing the selectable system themes and applying the new catalog.
Review the six owner-supplied repositories, their licenses, exact revisions,
palettes, previews and wallpaper assets; retain provenance. Implement three
display names with real light and dark selection using each corresponding
repository, preserving selected mode across theme changes and restart. Retain
the Colloid icon policy. Migrate the old selected theme safely to a new dark
theme when necessary and preserve old settings, catalogs and wallpapers in a
recovery snapshot. Remove previous themes from the selectable catalog; do not
delete unrelated user files or destroy recoverable prior data. Verify all six
variants, display names, mode switching and persistence, wallpaper behavior,
missing assets, theme application and rollback in isolated tests before a
reversible deployment. Publish this authorization and plan before code changes.
Record observations, limitations, review and recovery at delivery.

### Paired themes: result, review and recovery

The plan was published as `d865af6`. The catalog now exposes Lula, Oráculo
and Veredas, with a light and dark variant for each. The formerly decorative
mode control now selects the corresponding variant, and changing theme family
keeps the chosen mode. The persisted theme ID includes the mode, and wallpaper
choices are stored separately for each variant. A saved legacy theme migrates
to Oráculo dark, retaining the old wallpaper under its previous ID. Other user
catalogs and files remain on disk but are not selectable in this catalog.
Colloid remains the system icon theme.

The owner-supplied palettes and qualified artwork provenance, exact source
revisions, MIT notices, and local-only artwork instructions are in the
[paired theme guide](../visual/straight-bar/themes/paired-owner-themes.md).
The two repositories that warn about separate wallpaper rights are not
redistributed here; their supplied images are available in the local user data
directory. No upstream installer was run.

Twenty-four theme-focused tests passed. An isolated Qt test confirmed the three
names, both buttons and mode preservation when switching family. The private
Hyprland test passed all six theme captures, legacy migration, per-variant
wallpaper, application failure and retry, restart, and atomic deployment
recovery. The wider offscreen suite reported 72 passes and one pre-existing
Wi-Fi fixture height failure; it is not a clean full-suite result. The installed
Quickshell package warns that it was built against Qt 6.12.0 while the installed
runtime is 6.12.1. A physical visual and keyboard review is still required.

The deployed tree is `/usr/local/share/myarchlinux/experiments/visual/straight-bar/`.
The previous tree is retained beside it as `.straight-bar-paired-bSS3FJvJ`;
an additional snapshot and private settings copies are in
`~/.local/state/myarchlinux/backups/paired-themes-bSS3FJvJ/`. The live catalog
reported six valid variants with all six previews and background collections
available; IPC reported Oráculo dark applied without errors, Colloid remained
active, the old wallpaper was retained under its old ID, and Foot's config
check passed. To restore the previous installation, first compare and preserve
subsequent changes, restore the saved settings if appropriate, then atomically
exchange the two installed directories and touch the old watched `shell.qml`
in the exchanged-out directory to trigger the reload. Do not delete either
snapshot or unrelated personal themes without a separate review.

Next: the owner can use the theme window to inspect both modes and the
corresponding wallpaper collections. Remaining general Omarchy compatibility
gaps documented earlier remain separate from this catalog change.
