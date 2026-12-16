# Straight-bar runtime pilots

These commands reproduce previously evaluated Quickshell pilots. The
[design preview](../../../README.md#run-the-straight-bar-preview) is the
current visual-development entry point and opens a regular Qt window.
The runtime host can reserve space and connect to the services specified below.
[Design scope](../../decisions/0003-straight-bar-design-scope.md) ·
[Runtime evidence](../../audits/2026-12-04-straight-bar-wayland-host.md)

## Start the local runtime pilot

From a local Hyprland terminal at the repository root, start the bar in
the foreground. Ctrl+C ends it and releases its top reservation.

```sh
./experiments/visual/straight-bar/run_live.py --check
./experiments/visual/straight-bar/run_live.py
```

The launcher keeps the Gio application catalog in a resident helper and updates
it when desktop entries change. Existing results remain available during refresh
and helper recovery. Search includes display name, desktop ID, generic name,
comment and keywords. Gio launches eligible applications, including terminal
and D-Bus activated entries. Terminal entries depend on a working terminal
launcher in the session. The launcher uses the current session's XDG paths.
The bar
enables PipeWire, NetworkManager, BlueZ, Hyprland monitor status and the
StatusNotifier tray. It enables display brightness if `brightnessctl`
is installed. Clipboard history uses the live session; IA displays fixture data.
The live pilot uses the current desktop session and can be closed
independently of it.

The [standalone Hyprland configuration](../../project/arch-reinstall.md#try-the-myarch-hyprland-configuration)
launches the bar automatically for that session. Open the launcher with
Super+Space or **Aplicativos** in the Arch menu. The AppLauncher displays
icons declared by desktop entries. MyArch's Quickshell entry points select
Colloid for named icons. The icon theme uses its inherited themes, including
Hicolor. Desktop entries can also point directly to a local image. Rows
without a readable icon display the existing marker.

Colloid can be installed from the
[Arch User Repository package](https://aur.archlinux.org/packages/colloid-icon-theme)
or from [the upstream release](https://github.com/vinceliuice/Colloid-icon-theme/releases).
A per-user install uses `${XDG_DATA_HOME:-$HOME/.local/share}/icons`. Keep
the three directories `Colloid`, `Colloid-Light` and `Colloid-Dark` together,
since they share icon files through relative symlinks. Start a new Quickshell
process after changing the icon theme pragma. The Hyprland session can stay
running.

**Aparência** in the Arch menu opens separate **Temas** and **Papéis de
parede** windows.
Their shortcuts are Super+Ctrl+T and Super+Ctrl+Space, respectively.
Use the search and arrow keys to select a tile, then press Enter or use
the Apply action. The live wallpaper gallery lists the active theme’s packaged and personal
collections and shows the current wallpaper when it is outside them. See the
[theme collection guide](themes/theme-system.md#per-theme-wallpaper-collections).
Choose **Pastas** to browse local images and **Galeria** to return to the
built-in images. The two choices are stored in
`${XDG_CONFIG_HOME:-$HOME/.config}/myarchlinux/desktop.ini`.
**Usar cor do tema** clears the wallpaper and restores the theme background.

MyArch notifications start automatically when the session notification name is
free; another running daemon takes precedence. Pass `--no-notifications` to opt
out, or `--notifications` to require an available name. The [notification
guide](notifications/README.md) describes banners, shortcuts, persistent history,
privacy and fullscreen behavior. Send a sample with `notify-send 'MyArch'
'Teste da barra'` from a second terminal.

To read or adjust the backlight from a shortcut, call the brightness IPC
on the running bar. It shows the new reading after the command completes.
The `adjust` call takes percentage points and permits a nonzero hardware
minimum. The shell uses the session user's permissions. Existing Hyprland
hotkeys can be pointed at these calls when adopting the pilot.

```sh
bar="$PWD/experiments/visual/straight-bar/shell.qml"
quickshell ipc -p "$bar" call brightness report
quickshell ipc -p "$bar" call brightness adjust 5
quickshell ipc -p "$bar" call brightness adjust -5
```

[Runtime validation](../../audits/2026-12-04-straight-bar-wayland-host.md#local-runtime-pilot-with-notifications-and-backlight).

## Run the nested pilot on Omarchy

Open a **local terminal in the graphical session on the Omarchy desktop**.
The notebook remains the source checkout for development. From a local
checkout of this repository, run:

```sh
./experiments/visual/straight-bar/run_nested_pilot.py --check
./experiments/visual/straight-bar/run_nested_pilot.py
```

The first command checks the Wayland socket, installed tools, render node,
isolation setup and GioUnix. The second opens Hyprland in a separate window
on the local Wayland desktop. Click the Arch logo inside it, choose
**Aplicativos**, type `MyArch` and press Enter to open **MyArch Demo**.
Click the sample field and type to check keyboard input. Close the nested
window or press Ctrl+C in the launch terminal to end the pilot.

The runner expects Hyprland with Lua configuration support, Quickshell, Qt 6
Quick and Controls, Python PyGObject with GioUnix, Bubblewrap, and `unshare`.
The pilot and the seven DRM-based scripts in `tests/wayland` select the
only accessible render character device. With multiple accessible nodes,
supply `--render-node` on both commands for the intended device. With none,
check the driver and seat permissions. The [inventory](../../project/machine-handoff.md)
lists accessible nodes without opening a graphics context.

The runner uses the parent Wayland socket to display the nested window.
Within the namespace it uses a temporary home, its own Wayland and Hyprland
IPC sockets, a disposable application catalog, and no desktop D-Bus
endpoints. The repository is mounted read-only and the host adapters are
disabled. The current notebook SSH session can still show the standalone
Qt preview over X11 forwarding.
[Notebook verification](../../audits/2026-12-04-straight-bar-wayland-host.md#reversible-nested-desktop-pilot).

## Try the experimental bar in Hyprland

Run from the repository root in a Hyprland session with Quickshell. The bar
reserves 26 logical units at the top of the first output that Quickshell reports.
It uses the local clock and Hyprland workspaces. Clicking a workspace switches
to it. The launcher and status panels start with synthetic data by default.

```sh
bar="$PWD/experiments/visual/straight-bar/shell.qml"
quickshell -n -d -p "$bar"
```

With the bar running, toggle the launcher or a status panel from the same
terminal. Press Escape or repeat the command to close the overlay.

```sh
quickshell ipc -p "$bar" call launcher toggle
quickshell ipc -p "$bar" call panel toggle archMenu
quickshell ipc -p "$bar" call panel toggle calendar
quickshell ipc -p "$bar" call panel toggle clipboard
quickshell ipc -p "$bar" call panel toggle notifications
quickshell ipc -p "$bar" call panel toggle wifi
```

The panel names are `archMenu`, `calendar`, `clipboard`, `notifications`, `wifi`,
`bluetooth`, `volume`, `monitor`, `ai` and `systemTray`. To stop the bar and release its reservation, run
`quickshell kill -p "$bar"`.

The Arch mark also opens the centered menu. Choose **Aplicativos** to move
keyboard focus into the launcher search. Escape goes up one menu level
before closing the root. The menu lists destinations provided by this host.
For catalog testing, start the host with `MYARCH_LAUNCHER_TEST_PROFILE` set
to an absolute disposable profile path. [Disposable profile setup](../../audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile).

The OSD IPC calls display sample values through the experimental host.

```sh
quickshell ipc -p "$bar" call osd volume 72 false
quickshell ipc -p "$bar" call osd brightness 58
```

Set an adapter variable on the launch command to try the corresponding
service, for example `MYARCH_WIFI=networkmanager quickshell -n -d -p "$bar"`.
Stop the instance before relaunching with different settings.

| Variable | What the adapter does |
|---|---|
| `MYARCH_WIFI=networkmanager` | Controls Wi-Fi and shows connection details from [NetworkManager](../../audits/2026-12-04-straight-bar-wayland-host.md#live-network-and-bluetooth-controls). |
| `MYARCH_BLUETOOTH=bluez` | Controls Bluetooth discovery, pairing and connections through [BlueZ](../../audits/2026-12-04-straight-bar-wayland-host.md#live-network-and-bluetooth-controls). |
| `MYARCH_MONITORS=hyprland` | Reads the current output settings and uses the [Monitors panel](monitors/README.md) to apply a supported scale to the selected output with the Hyprland Lua configuration. |
| `MYARCH_AUDIO=pipewire` | Selects default devices and controls playback, microphone and application levels and mute through [PipeWire](../../audits/2026-12-04-straight-bar-wayland-host.md#notebook-audio-integration). |
| `MYARCH_TRAY=status-notifier` | Lists session tray items and can invoke their [primary and menu actions](../../audits/2026-12-04-straight-bar-wayland-host.md#native-statusnotifier-menus), tested on a private D-Bus. |
| `MYARCH_NOTIFICATIONS=native` | Receives application notifications when the session service name is free; history and quiet mode persist locally. |
| `MYARCH_BACKLIGHT=brightnessctl` | Enables the brightness OSD's hardware IPC through the display backlight class. |
| `MYARCH_LAUNCHER=session` | Uses the session's installed desktop application catalog in the bar's launcher. |
| `MYARCH_LAUNCHER_TEST_PROFILE=/absolute/path` | Launches apps from an [explicit disposable catalog](../../audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile). |

## Live network and Bluetooth controls

From a local Hyprland terminal, start the host with both adapters. The
wireless actions use Python with PyGObject on the system D-Bus. The session
needs the permissions that NetworkManager and BlueZ apply to local users.
NetworkManager can require a polkit authentication agent for some actions.

```sh
bar="$PWD/experiments/visual/straight-bar/shell.qml"
MYARCH_WIFI=networkmanager MYARCH_BLUETOOTH=bluez MYARCH_AUDIO=pipewire quickshell -n -d -p "$bar"
quickshell ipc -p "$bar" call panel toggle wifi
quickshell ipc -p "$bar" call panel toggle bluetooth
```

- **Network.** The Wi-Fi panel switches the radio, scans, reconnects using
  saved NetworkManager profiles and accepts credentials for personal Wi-Fi.
  The hidden-network form accepts an SSID and open, OWE or WPA Personal
  security. Select the active row for IP addresses, gateways and DNS. The
  header shows connected Ethernet interfaces. Forgetting a network requires
  confirmation and removes its matching saved profiles. Enterprise and
  legacy Wi-Fi can use profiles already configured in NetworkManager.
- **Bluetooth.** Switch adapter power, run a 20-second discovery or stop it
  early, and select a device to pair, connect, disconnect or forget it.
  Confirm a matching code or enter the device PIN when BlueZ requests it.
  The panel shows battery data when provided and lets you control trust
  explicitly. Closing the panel ends its discovery and cancels its pairing.

The two adapters are independent. The standalone preview uses sample data.
The runtime actions affect the selected local session's hardware and saved
profiles. Open the live host locally when testing disconnection or radio
power on a machine reached through Wi-Fi.

## Live audio controls

In a local Hyprland session, start the experimental host with the live audio
adapter. Stop a running host for the same configuration before relaunching.

```sh
bar="$PWD/experiments/visual/straight-bar/shell.qml"
MYARCH_AUDIO=pipewire quickshell -n -d -p "$bar"
quickshell ipc -p "$bar" call panel toggle volume
```

The Volume panel selects the default output and microphone and lists
individual playback streams as applications play audio. Panel actions
change the current session's audio settings. Existing Hyprland media
bindings can continue to control PipeWire through `wpctl`. Bind these IPC
calls if you want the MyArch OSD to accompany output shortcuts.

```sh
quickshell ipc -p "$bar" call audio adjustOutput 5
quickshell ipc -p "$bar" call audio adjustOutput -5
quickshell ipc -p "$bar" call audio toggleOutputMute
quickshell ipc -p "$bar" call audio toggleInputMute
```

The audio IPC returns false if the corresponding device is unavailable.
The standalone design preview uses sample audio controls.

## Try just the launcher in Hyprland

From the repository root in a Hyprland session with Quickshell and Python
PyGObject with GioUnix, use the launcher-only configuration:

```sh
launcher="$PWD/experiments/visual/straight-bar/launcher.qml"
quickshell -n -d -p "$launcher"
quickshell ipc -p "$launcher" call launcher toggle
```

Type to search applications from your session's XDG catalog. Use the arrow
keys and Enter to open an app, or Escape to close the launcher. To stop this
instance, run `quickshell kill -p "$launcher"`.
[Notebook validation and current catalog scope](../../audits/2026-12-04-straight-bar-wayland-host.md#launcher-only-pilot-on-the-notebook).
