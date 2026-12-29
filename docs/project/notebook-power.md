# Notebook power and session protection

Open **Super+Ctrl+P**, the battery icon or **Configuração → Energia e bateria**.
The panel reads UPower and the PowerProfiles D-Bus interface. The inspected
notebook uses TuneD with tuned-ppd. Use one profile provider. MyArch keeps the
current profile until a choice is saved for the current source. It uses
UPower OnBattery for power source and the battery state for charging status.
With several system batteries it uses the aggregate and omits charge controls.
A desktop without a battery keeps available profiles in the keyboard and menu panel.
Use Left and Right to focus an available profile and Enter or Space to apply it.

## Moving between machines

Start with fresh local state. Keep the old `power.json` in the private
backup. The current adapter scopes a one-time request to its controller
and battery slot (or the system UPower fallback). This cannot distinguish
two machines with the same controller and slot. A legacy boolean has no
controller identity and cannot authorize a one-time restoration. End any
pending full-charge override and verify the intended limit before upgrading
or rolling back. The Samsung slider still restores a saved percentage per
slot. A saved profile unavailable from the new provider leaves its current
profile unchanged. An explicit unsupported selection reports an error.

On the ThinkPad, inspect the [hardware inventory](machine-handoff.md) and
UPower capabilities first. Leave the optional Samsung helper uninstalled.

## Charge controls

- On an adjustable battery, drag the slider or press Tab and use the arrow keys. Changes settle for 200 ms after input. At 100% the cap is off. The shell reads back the driver value and stores confirmed choices per battery slot in the power state file. The adapter restores the choice on startup. It does not continuously override other power tools.
- The first adjustable backend recognizes the [Samsung Galaxy Book battery extension](https://docs.kernel.org/admin-guide/laptops/samsung-galaxybook.html#battery-charge-control-end-threshold) on a single BAT-numbered system battery. MyArch uses 30–100% in one-point steps because some devices disable the threshold below 30%. The kernel documents 50, 60, 70, 80, 90 and 100 for Windows Samsung Settings compatibility. Firmware acceptance varies.
- Other drivers or missing optional components fall back to the advertised UPower switch. Click the row or focus it with Tab and press Space. Without reported support the panel omits the control. A writable-looking sysfs attribute alone does not establish a valid range.

The one-time full charge requests restoration on full or unplug, including on
the next adapter start if the condition is still present. Restoration requires
the adapter and a working UPower service. Check the actual hardware after any
change. Use the three-dot menu to restore the previous limit early.

The panel reports the limit reached when AC is connected, the enabled threshold
below 100% is reached, the rate is zero and the battery reports charging, full
or pending charge. A brief USB-C interruption must persist for two seconds
before the one-time charge is cancelled on unplug.

Use the three dots, right-click the panel or press Shift+F10
to open additional actions for stay awake and one-time full charge. The menu
shows battery health and up to the eight most recent history samples.

The bar samples on changes and every 30 seconds. A 10-second banner warns
once at or below 10% during discharge. Charging, full or above 12% rearms it.
The local state file `$XDG_STATE_HOME/myarchlinux/power.json` stores preferences,
alert status and up to 288 five-minute samples over 24 hours. The secondary menu shows recent percentages. Power and time estimates appear only for positive values.

### Optional adjustable backend installation

Install only reviewed, root-owned copies from the repository root. Check for existing local changes before replacing either file. The [pkexec policy](https://polkit.pages.freedesktop.org/polkit/pkexec.1.html) allows processes in the active local session to invoke this specific isolated Python helper without an administrator prompt. The helper validates the device, extension and range again. It accepts no arbitrary paths. It changes a machine-wide firmware setting.

```sh
sudo install -D -m 0755 tools/myarch-charge /usr/local/libexec/myarch-charge
sudo install -m 0644 config/polkit/org.myarchlinux.charge.policy /usr/share/polkit-1/actions/
pkaction -a org.myarchlinux.charge.set --verbose
```

Start the live bar from the graphical seat. Check `power status` for `chargeMinimum` and `end`. To retire this integration, restore the intended hardware threshold before removing the policy and helper, preserve the power state backup and restart the bar. UPower may report a different configured preset when a driver value was set directly.

## Session

- **Super+Ctrl+L** requests a PAM lock with swaylock.
- **Super+Ctrl+I** toggles stay awake. Manual actions remain available. A coffee icon appears to the left of the clock while stay awake is active.
- **Sistema** provides screen saver, lock and supported sleep actions. The
  session menu opens with **Super+Escape** and confirms logout, restart and
  poweroff; see the [menu guide](../visual/straight-bar/central-menu.md).
  Moving the pointer or pressing a key dismisses the clock overlay. Only
  swaylock authenticates. The hibernation deadline starts on the locked screen.
- Application dependencies include python-dbus, python-gobject, UPower,
  swayidle, swaylock, PAM, logind, libnotify and the existing shell and
  brightness controls. Keyboard illumination uses UPower where available.
  The live process starts the sleep guard and adapter. Isolated test launches
  must set `MYARCH_POWER=disabled` to suppress both.
- [Swayidle](https://man.archlinux.org/man/swayidle.1.en) waits for
  [swaylock](https://man.archlinux.org/man/swaylock.1.en) before sleep and
  handles logind lock requests. The menu checks lock acquisition before
  requesting sleep. The delay inhibitor for external requests has a finite
  deadline and cannot guarantee protection after a locker failure.
  Logind retains lid sleep policy. On lid closure with a physical external
  display active, the adapter withdraws the internal panel. Reopening or
  undocking reloads the saved monitor configuration if MyArch withdrew it.
  This can reset unsaved compositor settings.

### Screen saver and idle settings

Open **Super+Ctrl+P → Proteção de tela**. The section is inside the
scrolling energy panel. Use Tab to reach the rows, Up and Down to move
between them and Left and Right or the chevrons to adjust a time.
Space or Enter toggles a switch. **Pré-visualizar** starts the real saver
even during stay awake. Press a key, click, scroll or move the pointer to
dismiss it before lock. After lock, authenticate with swaylock.
[Screen captures and design](../visual/straight-bar/power/README.md#screen-protection)

| Setting | Default | Effect |
| --- | --- | --- |
| Ativar após | 2 min 30 s | Cover all outputs with a clock, local weekday and date. |
| Bloquear após | 5 min | Request a lock and keep the cover until acquisition completes. |
| Apagar telas após | 10 min | Turn displays off with Hyprland DPMS. Mouse movement or a key wakes them. |
| Hibernar após bloqueio | 30 min | Count idle time while locked on a resume-capable system. |
| Mover relógio | On | Move the clock every 45 seconds when global animations are enabled. |
| Exibir bateria | On | Show the percentage when a battery is present. |

Deadlines are measured from activity. **Nunca** disables only the selected
stage. **Bloquear após → Nunca** allows the displays to turn off without
locking. When automatic locking is enabled, the display-off helper first
checks the compositor lock. The controls constrain active deadlines to
saver, lock, then off. To extend an earlier time, extend the later deadline
first. The adapter preserves an existing lock deadline by disabling
conflicting saver or display deadlines.

The optional `${XDG_CONFIG_HOME:-$HOME/.config}/myarchlinux/idle.json` uses
seconds (0 through 86400) and two booleans. Example defaults follow.

```json
{"saver":150,"lock":300,"off":600,"lockedHibernate":1800,"motion":true,"battery":true}
```

Panel changes apply immediately and preserve other keys, including the
hibernate opt-in. Manual edits are read on the next adapter refresh.
Wayland idle notifications respect compositor inhibitors. When it can own
the ScreenSaver D-Bus name, the adapter also honors Inhibit and UnInhibit
and releases cookies for disconnected clients. Applications must request
inhibition for playback or presentations. **Super+Ctrl+I** is the manual
override. It pauses all automatic stages. Manual lock and the sleep
guard remain available.

`PowerService.qml` owns one Wayland deadline per enabled stage and one
`ScreenSaver.qml` per screen. The first output takes exclusive keyboard
focus. Wallpaper video and notification banners pause while covered.
The shortcut, menus, idle action and swayidle sleep guard use the same
`power.py lock` path and validated `theme-colors.json` palette. Swaylock
retains password handling. The display defaults in `layers.lua` enable
wake input even if Quickshell restarts.
[Hyprland dispatchers](https://wiki.hypr.land/0.57.0/configuring/core/dispatchers/) ·
[swaylock manual](https://man.archlinux.org/man/swaylock.1.en)

## Hibernation

On prepared systems select **Super+Escape → Hibernar** or **Sistema →
Hibernar**. The adapter checks capability again, obtains the lock if
needed and checks the compositor immediately before requesting sleep.
It uses noninteractive systemctl with inhibitor checks enabled.
If the request fails, the screen stays locked. Sign back in to check
the notification and the system journal.

In **Super+Ctrl+P → Proteção de tela**, set **Hibernar após bloqueio**.
The interval is independent of display power. With default times, the
session locks after five idle minutes, the displays turn off after ten,
and hibernation follows around minute 35. With a manual lock the same
30-minute interval begins at lock. Activity on the lock screen resets
the interval. **Nunca** disables automatic hibernation only. The timer
requires an awake computer and a running shell. Closing the lid still
follows logind policy. Time spent suspended has no scheduled wake alarm.

The shell registers a separate Wayland idle monitor after it observes a
locked session. It refreshes immediately after its own lock requests and
on regular adapter updates (every 30 seconds for an external lock without
other events). The helper checks the lock again and cancels an obsolete
timeout without relocking the desktop. One idle event issues at most one
request. Inspect `hibernateReason`, `lockedHibernate` and `hibernateArmed`
in the `power status` IPC response. A paused or unavailable timer retains
its configured duration.

### Preparing a machine

Hibernation writes a snapshot of memory that can contain credentials.
A screen lock and file permissions do not protect an unencrypted drive
against offline access. The owner selected
[LUKS2 for the ThinkPad](../audits/2026-12-29-encrypted-resume.md).
Keep hibernation disabled on the existing plaintext installation.
Keep a working kernel, initramfs, recovery entry and external recovery
option before modifying startup. Never mount or modify a hibernated
system's filesystems from a second boot. Resume before mounting root.
[Linux kernel sleep warnings](https://docs.kernel.org/power/swsusp.html)

The ThinkPad inspected at `f89586f` uses systemd-boot, a single-device
unencrypted Btrfs root, a udev mkinitcpio image and only 4 GiB of zram.
The old Limine notes refer to a different machine. For this layout:

1. Keep zram first. Reserve a lower-priority, mode 0600 swap file in a
   dedicated subvolume excluded from snapshots. For this host the plan
   reserves 32 GiB. Verify available space, the single data profile and
   the impact on scrub and balance. Use `btrfs filesystem mkswapfile`
   and `btrfs inspect-internal map-swapfile -r`. Record the active
   mapping and configure persistent swap. Recheck after any recreation.
   [Btrfs swap files](https://btrfs.readthedocs.io/en/latest/Swapfile.html)
2. In the udev image place encrypt after block device discovery,
   followed by resume before filesystems. Verify the generated image using `lsinitcpio`.
   Use the unlocked LUKS mapper for `resume=` and the page offset above for
   `resume_offset=`. Keep a tested LUKS-capable kernel and image bootable
   with `noresume` for cold boot recovery. Avoid changing entries while a
   saved session exists. [Resume parameters](https://man.archlinux.org/man/systemd-hibernate-resume-generator.8.en)
3. Boot normally into the prepared entry. Check the command line,
   `/sys/power/resume`, `/sys/power/resume_offset`, `swapon --show` and
   logind's `CanHibernate`. Explicitly opt in with `"hibernate": true`
   in the existing idle JSON. This adapter targets an explicit resume
   device. It checks the active swap kind and delegates swap file mapping
   and memory checks to logind. An EFI-only setup is outside this path.
   A missing Arch kernel image under the running modules directory also
   disables hibernation until the current kernel is booted.
4. Save work first. Verify one manual cycle from the physical seat,
   including the password prompt, original applications, displays, audio
   and network. Then check automatic hibernation. To roll back, disable
   the opt-in, ensure a normal running session with sufficient memory,
   deactivate only the added swap, restore the saved startup configuration
   and fstab, and verify a cold boot before retiring recovery files.

## Recovery

The pre-deployment copies are in
`~/.local/state/myarchlinux/backups/power-before-46n2rf_s/`. Preserve later
edits first. If a one-time charge is active, restore the desired charge limit.
Open the lid and restore any desired profile. Restore the saved TopBar,
ArchMenu and shell QML and Hyprland bindings under the matching paths in
`/usr/local/share/myarchlinux/experiments/visual/` using staged mode 0644
files and atomic renames. Reload Hyprland and verify the panel IPC, monitor
configuration and binding inventory. Reverting the shell also removes its
sleep guard and idle lock. Keep another lock available for recovery. The new
helper and components can remain unused. No startup unit or boot file changed.
