# Straight-bar runtime pilots

These commands reproduce previously evaluated Quickshell pilots. The
[design preview](../../../README.md#run-the-straight-bar-preview) is the
current visual-development entry point and opens a regular Qt window.
The runtime host can reserve space and connect to the services specified below.
[Design scope](../../decisions/0003-straight-bar-design-scope.md) ·
[Runtime evidence](../../audits/2026-12-04-straight-bar-wayland-host.md)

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
It uses `/dev/dri/renderD128` by default. Use `--render-node` on both
commands if the parent compositor uses a different render node.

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
| `MYARCH_WIFI=networkmanager` | Reads Wi-Fi status and cached access points from [NetworkManager](../../audits/2026-12-04-straight-bar-wayland-host.md#read-only-networkmanager-wi-fi-pilot). |
| `MYARCH_BLUETOOTH=bluez` | Reads adapter and device state from [BlueZ](../../audits/2026-12-04-straight-bar-wayland-host.md#read-only-bluez-bluetooth-pilot). |
| `MYARCH_MONITORS=hyprland` | Reads output modes, scales and focus from [Hyprland](../../audits/2026-12-04-straight-bar-wayland-host.md#read-only-hyprland-monitors-pilot). |
| `MYARCH_AUDIO=pipewire` | Selects default devices and controls playback, microphone and application levels and mute through [PipeWire](../../audits/2026-12-04-straight-bar-wayland-host.md#notebook-audio-integration). |
| `MYARCH_TRAY=status-notifier` | Lists session tray items and can invoke their [primary and menu actions](../../audits/2026-12-04-straight-bar-wayland-host.md#native-statusnotifier-menus), tested on a private D-Bus. |
| `MYARCH_LAUNCHER_TEST_PROFILE=/absolute/path` | Launches apps from an [explicit disposable catalog](../../audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile). |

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

Type to search graphical apps from your session's XDG catalog. Use the arrow
keys and Enter to open an app, or Escape to close the launcher. To stop this
instance, run `quickshell kill -p "$launcher"`.
[Notebook validation and current catalog scope](../../audits/2026-12-04-straight-bar-wayland-host.md#launcher-only-pilot-on-the-notebook).
