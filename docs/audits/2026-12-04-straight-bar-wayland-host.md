# Straight bar in a private Hyprland session

## Implementation and scope

The [experimental shell](../../experiments/visual/straight-bar/shell.qml)
uses the existing `TopBar` as the content of one Quickshell `PanelWindow`.
The first screen supplies the output. The panel anchors to the top, left and
right, uses the bar's 26-unit implicit height as its exclusive zone and
explicitly requests no keyboard interactivity. Its namespace is
`myarch-straight-bar`. The bar data is synthetic. The existing Qt preview
launcher remains the entry point for the launcher and wireless panel designs.

## Environment and controls

The notebook packages were Hyprland 0.57.2-2 and Quickshell 0.3.2-1 with Qt
6.12.1. The test used Hyprland nested in a private headless Labwc 0.20.3
parent. Labwc, wlroots 0.20.2 and their required libraries came from signed
Arch package archives extracted into a temporary directory. The earlier
standalone Hyprland attempt could not initialize Aquamarine with just the
render node. Sway 1.12 provided a headless parent but advertised xdg-shell 5,
whereas the tested Aquamarine binds version 6. Labwc provided the required
protocol. [Aquamarine protocol binding](https://github.com/hyprwm/aquamarine/blob/v0.16.0/src/backend/Wayland.cpp),
[Labwc xdg-shell](https://github.com/labwc/labwc/blob/0.20.3/src/xdg.c).

A user/network namespace and bubblewrap isolated the processes and filesystem.
The clients used temporary HOME and XDG paths, private Wayland and Hyprland IPC
sockets, and unavailable session/system D-Bus endpoints. The sandbox exposed
only the GPU render node, with no DRM primary node, host Wayland socket or input
nodes. Labwc used GLES2 on the render node, while the Qt clients used their
software backend. The private Hyprland output was 1280 × 720 at scale 1 with
zero window gaps. The experiment did not run an installer or change startup
files. The temporary runner terminated and waited for its own processes.

## Observations

Three independent sessions passed the same assertions. Within each session,
`hyprctl -j monitors`, `hyprctl -j layers` and `hyprctl -j activewindow` were
read using the private instance signature.

| Observation | Before host | Host running | After `SIGTERM` |
| --- | --- | --- | --- |
| `myarch-straight-bar` surfaces | 0 | 1 on `Top`, at (0, 0), 1280 × 26 | 0 |
| Top reservation in logical units | 0 | 26 | 0 |
| Test window top in logical units | 0 | 26 | 0 |

A single `wtype` virtual keyboard sent `a`, waited while a virtual pointer
clicked the clock at (640, 10), then sent `b`. The bar's Wayland trace recorded
both left-button events and its clock switched to the 12-hour fixture. The
test client retained the same active-window identity and its Wayland trace
recorded key events on both sides of the click. Its Qt `TextInput` displayed
`ab` and changed the window fill from `#343a52` to `#295341` only for that text.
A `grim` capture from the private server provided the pixel control. The
[final run capture](../../experiments/visual/straight-bar/preview-wayland-host.png)
shows the fixture and Hyprland's direct-launch debugging warning. No test
process remained after teardown.

The focus and reservation observations are for this nested single-output
session. Fullscreen, hotplug, fractional scale, restart policies, physical
input and production startup remain pending. Quickshell warned that it was
built against Qt 6.12.0 and ran with 6.12.1. The installed QML metadata also
marks the `PanelWindow` interface uncreatable, so strict `qmllint` flags it.
Quickshell itself loaded the host and emitted the expected Wayland requests.
The existing offscreen preview suite passed eight checks, with no failures or
skips, and strict lint passed for `TopBar.qml` and the Qt preview entry point.

## Read-only workspace state

The [host binding](../../experiments/visual/straight-bar/shell.qml) reads the
focused workspace for the single output and collects positive workspace IDs
with at least one toplevel. The bar retains its first five cells, numeric
ordering and active, occupied and empty colors. The Quickshell bindings read
its existing models. Workspace changes and window moves in the test were
issued by the fixture against the private Hyprland instance. The graphical
Qt preview still uses fixture data for its workspaces.
[Quickshell Hyprland model](https://quickshell.org/docs/v0.3.2/types/Quickshell.Hyprland/Hyprland/),
[workspace toplevels](https://quickshell.org/docs/v0.3.2/types/Quickshell.Hyprland/HyprlandWorkspace/).

Three new sessions cross-checked `hyprctl -j activeworkspace` and
`hyprctl -j workspaces` against the glyph colors in private `grim` captures.
The first five cells remained visible throughout. In each run:

| Private session operation | Observed bar |
| --- | --- |
| Start with one window in workspace 1 | 1 active, 2–5 empty. |
| Switch to empty workspace 7 | 7 active and visible, 1 occupied. |
| Open a window on 7 and return to 1 | 1 active, 7 occupied and visible. |
| Return to 7 and move its only window to 9 without following | 7 stays active and 9 appears occupied. |
| Return to 1 | 7 disappears and 9 remains occupied. |
| Close the only window in 9 | 9 disappears. |

The [runtime capture](../../experiments/visual/straight-bar/preview-live-workspaces.png)
shows workspace 7 active and workspace 9 occupied. The baseline 26-unit
reservation and input check passed in each new session. The preview suite
reported eight passes with no failures or skips. The desktop session and its
configuration were outside the test bounds. The Qt version and `PanelWindow`
metadata warnings described above remain. Multi-output, named workspace
presentation and workspace activation from the bar are future scope.

## Local clock

The [Wayland host](../../experiments/visual/straight-bar/shell.qml) supplies
the `SystemClock.date` binding to the existing bar at minute precision. The
standalone Qt preview still uses its fixed date. The runtime uses local time,
and the existing display uses a Portuguese date before either 24-hour time
or 12-hour time with AM/PM. The clock click changes only the display format
for the running bar. [Quickshell SystemClock](https://quickshell.org/docs/v0.3.2/types/Quickshell/SystemClock/).

In one private Hyprland session with `TZ=America/Porto_Velho`, `grim` captures
matched the separately sampled system time. The bar showed `19:31` and then
`07:31 PM` after a click. The same surface advanced to `07:32 PM` without a
reload. The Portuguese date was `sex. 4 dez`. The 26-unit reservation and
keyboard focus checks also passed. Eight offscreen preview checks passed,
including the date rollover and `12:00 PM`, `12:00 AM` and `00:00` controls.

## Launcher surface and keyboard focus

The [Wayland launcher surface](../../experiments/visual/straight-bar/LauncherSurface.qml)
reuses the existing centered Qt popup on a transparent `Overlay` layer. It
requests exclusive keyboard input while mapped, with no exclusive screen zone.
The test drove `quickshell ipc --pid <private-host-pid> call launcher toggle`
against that instance. Opening the native surface before its Qt popup avoids a
visibility dependency on a popup whose parent is still hidden. The result
actions remain synthetic. [Quickshell IpcHandler](https://quickshell.org/docs/v0.3.2/types/Quickshell.Io/IpcHandler/).

Three private sessions at 1280 × 720 verified a 340 × 139 panel at physical
center and a top reservation of 26 before and during launcher use. A click
outside the search left the popup and its focus intact. A single virtual
keyboard typed `a` in the original client, then searched for `jail` and
selected Firejail with Enter. The text and result were visible in the
[capture](../../experiments/visual/straight-bar/preview-wayland-launcher.png).
The overlay disappeared, the original client was the only application on
the test output, and the next key extended its Qt input to `ab`. Wayland traces
showed the original surface lose and recover keyboard focus. Escape and a
second IPC toggle also closed the overlay on separate openings. No test
process remained after teardown. All eight offscreen preview checks passed.

## Wireless panel surfaces

The Wi-Fi and Bluetooth icons now open separate, bounded right-aligned overlay
surfaces in the private host. Each uses on-demand keyboard interaction and
its existing Qt panel. Opening one closes the other, and opening the launcher
closes either wireless panel. The active application kept focus when the
Wi-Fi icon opened the panel. Radio state, network metrics and device actions
remain fixtures.

Three private runs measured a 384-unit panel width and top position 34 on the
1280 × 720 output. Wi-Fi opened at height 510 and showed details for the
fixture connection after a click. Bluetooth took its place at height 505 and
collapsed to 172 when toggled off. The bar remained a single 26-unit
reservation throughout. Direct switching, closing via the bar and closing
when the launcher opened passed. No test process remained and all eight
offscreen preview checks passed.

## Volume panel

The [Volume preview](../../experiments/visual/straight-bar/preview-volume.png)
has output and input device selectors, a reversible mute toggle and independent
sliders for playback, capture and the three fixture applications. Its layout
uses the owner's rounded Volume sketch as a visual reference. The Qt preview
and Wayland host both open it from the same bar icon.

Three isolated Hyprland runs at 1280 × 720 measured a 384 × 400 panel at
(888, 34). A pointer click toggled mute, Wi-Fi replaced the panel, and the
Volume icon reopened and closed it. The output reservation went from 0 to 26
while the host ran and returned to 0 after exit. The audio devices and
levels were simulated inside the panel. All ten offscreen Qt checks passed,
including keyboard device selection, independent adjustments, mute retaining
the previous level, compact scrolling and Escape.

## Monitors panel

The [Monitors preview](../../experiments/visual/straight-bar/preview-monitors.png)
uses the numbered display layout in the owner's sketch. Each output has an
independent draft for brightness, resolution, refresh rate, scale and
orientation. Available refresh rates follow the selected resolution. Identify
marks the display tiles inside the preview. Apply commits the selected
output's draft to the in-memory model for the current run.

All twelve offscreen checks passed in three runs. They cover keyboard editing,
switching between drafts, applying only to the selected output, focus-driven
scrolling in a 320 × 220 preview, closing and reopening. Qt lint passed for the
standalone entry point and the changed controls. Three isolated Hyprland runs
measured a 384 × 448 surface at (888, 34) on the 1280 × 720 output. They verified
selecting the second fictitious screen, setting its brightness to 42%,
applying, switching to Volume, reopening Monitors and closing it from the
launcher. The bar reservation measured 0, 26 and 0 across startup and exit.
These actions used the two display fixtures in the panel process.

## IA panel

The [IA preview](../../experiments/visual/straight-bar/preview-agent.png) uses
two read-only cards for the agent and subscription. The initial copy reflects
the preview's disconnected state. It has no provider, session, account or
quota source. The bar's IA icon opens an independent overlay.

Fourteen offscreen checks passed, including compact bounds, keyboard opening,
Escape, panel switching and F2 replacing the IA panel with the centered
launcher. Three isolated Hyprland runs measured a 384 × 182 surface at
(888, 34) on the 1280 × 720 output. The previous app remained active when
the panel opened. A click inside made Escape dismiss it, Wi-Fi switched
directly to it, and the launcher IPC dismissed it. The 26-unit bar reservation
returned to zero after host exit.

## System tray disclosure

The [tray preview](../../experiments/visual/straight-bar/preview-tray.png)
keeps the single `<` glyph and its three-unit leftward hover motion. It opens
an independent panel by pointer, keyboard or accessible press. The panel
shows the empty state of the preview session and does not register a
StatusNotifier watcher.

All sixteen offscreen Qt checks passed, including hover, keyboard and pointer
activation, compact bounds, Escape and switching between panels. Three private
Hyprland runs on a 1280 × 720 output measured a 264 × 91 surface at (1008, 34).
They verified the empty state, Escape after clicking inside the panel, direct
switching with IA, and closing from the bar. The 26-unit bar reservation was
released after host exit.

## Repository regression checks

The repository regression command `python -m unittest discover -s tests -v`
completed with 19 Python passes. Its nested Qt suites reported 165
differential, 148 integrated and 22 compact passes. The differential run
skipped the known Island shadow raster case because the offscreen fixture
showed no shadow. The existing WidgetLoader property-cache warning was
present. The straight-bar suite ran separately with 16 passes and no skips.

## Desktop-entry launcher in a disposable profile

The Wayland launcher uses desktop entries when its host receives
`MYARCH_LAUNCHER_TEST_PROFILE` with an absolute disposable profile path. The
[helper](../../experiments/visual/straight-bar/desktop_entries.py) sets GIO's
data roots to the profile's `user` and `system` directories and enumerates
their `applications` subdirectories. The standalone Qt preview and the Wayland
host without this variable still use the original fixtures. The test helper
requires Python 3 and PyGObject with the GioUnix namespace.

GIO resolves desktop IDs and their XDG precedence. The helper applies
`should_show()`, checks the resolved source against the profile roots, and
omits terminal and D-Bus-activated entries for this round. The launcher passes
the selected desktop ID back to the helper and leaves command parsing to GIO.
A direct GUI launch could lose its inherited output pipes when the helper
exited. The manager spawn now gives stdout and stderr independent
`/dev/null` destinations. The helper can still report spawn errors via its
own stderr. [GIO application discovery](https://docs.gtk.org/gio/type_func.AppInfo.get_all.html).
[GioUnix manager launch](https://docs.gtk.org/gio-unix/method.DesktopAppInfo.launch_uris_as_manager.html).

Three private Hyprland runs used the environment and IPC toggle described
above. The profile included a visible graphical app, a visible app with a
missing working directory, an unrelated search control, a hidden entry, an
unavailable `TryExec` and a lower-priority duplicate. Typing `Focus` excluded
the unrelated entry. Entering the broken entry preserved the query and
keyboard focus. The Down key selected the graphical entry and two consecutive
Enter events produced exactly one new window, titled `MyArch Launcher Test App`.
The test launched the QML app directly from the entry, including its quoted,
space-containing argument. Escape after reopening restored focus to the test
window. After host shutdown the test window remained open and the bar released
its 26-unit reservation. The private session teardown removed the test clients.
The warning at the top of the captures comes from the private compositor's
direct-launch debugging mode.

- [Keyboard recovery after the failed entry](../../experiments/visual/straight-bar/preview-wayland-desktop-launcher.png)
- [The test app open in private Hyprland](../../experiments/visual/straight-bar/preview-wayland-desktop-app.png)

All 17 straight-bar Qt checks and the three targeted Python checks passed.
The Python tests cover catalog precedence and visibility, launch failures,
and a launched process surviving after the helper's pipes close. A separate
Wayland run with the profile setting absent verified the original fixture-only
launcher and keyboard focus restoration. The profile setting enables the
desktop-entry adapter; the private compositor, process and filesystem
isolation come from the test environment described above.

The repository regression rerun completed in separate batches. The Python
batch excluding the integrated Qt wrapper passed 21 checks, with 165
differential and 22 compact Qt passes. The differential suite retained its
known offscreen Island shadow skip. Running the integrated Qt command
directly with its temporary profile and software backend passed 148 checks.

## Launcher-only pilot on the notebook

The [standalone Wayland entry point](../../experiments/visual/straight-bar/launcher.qml)
enables the session's GIO catalog, with native XDG directory order and desktop
visibility rules. It creates the launcher overlay on the first output and
does not reserve a bar area. The pilot lists graphical spawn-based entries;
terminal and D-Bus-activated apps remain outside the adapter's current scope.

The reachable notebook session was Hyprland 0.57.2 with its existing Quickshell
configuration. The unmodified session XDG environment yielded 19 eligible
entries. A second process used the same session environment and search paths
plus one temporary XDG entry for a small graphical test app. A keyboard
search and Enter launched exactly one app. The launcher mapped only while
requested. The bar reservation, existing surface namespaces and previous
window focus matched their original values after removing the test process
and launcher host. The notebook's Quickshell/Qt version warning remained.
The separate Omarchy workstation was outside this run.

The 17 straight-bar Qt checks and four targeted catalog tests passed. The
catalog tests cover the disposable and inherited XDG search paths. The
disposable-profile Hyprland launcher also passed after the helper gained the
explicit source options.

## Workspace activation

The numbered cells emit a workspace request by click. The Qt preview also
supports keyboard focus, Return, Space and the accessible press action. It
updates its fixture locally. The Wayland bar sends the Hyprland dispatcher
request and derives the selected style from the compositor's response.
Requesting the active workspace is a no-op. [Quickshell Hyprland dispatch](https://quickshell.org/docs/v0.3.2/types/Quickshell.Hyprland/Hyprland/#func-dispatch).

In three private Hyprland 0.57.2 runs, clicking empty workspace 3 activated
it while the original app remained in workspace 1. Workspace 7 appeared
while occupied and switched when clicked. After its only window closed,
it remained visible while active and disappeared after clicking 2.
The control returned to 1. Each step matched the reported workspace ID,
window counts and captured number colors. The bar reservation measured
0, 26 and 0 across startup and exit. The separate launcher focus check
continued to pass. The tested compositor loaded Lua configuration.
The compatibility branch for older Hyprland configuration was not exercised.

The 18-test standalone Qt suite passed, including mouse activation,
Space, accessible press and the compact visibility contract.

## Private PipeWire Volume pilot

Starting the experimental Wayland host with `MYARCH_AUDIO=pipewire` enables
the [PipeWire adapter](../../experiments/visual/straight-bar/PipeWireAudio.qml).
The adapter binds the default input and output nodes and lists the non-stream
audio nodes by direction. The panel displays observed default devices and
requests new preferences through PipeWire. The level controls write to the
current nodes, and the output mute is independent from its level. The sliders
accept levels through 100% and can display external levels above that value.
The opt-in mode exposes output and input controls. Per-app levels remain in
the standalone fixture. [Quickshell PipeWire defaults](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Pipewire/Pipewire/).
[Tracked audio node levels](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Pipewire/PwNodeAudio/).

Three private Hyprland/PipeWire runs used two virtual outputs and two virtual
inputs on PipeWire 1.6.12. The user audio server, physical devices and bus
endpoints were outside the isolated environment. Commands sent through
`wpctl` changed the visible output and input to 72% and 53%.
The mute button retained 72% on the selected output. The independent sliders
then wrote 37% for output and 85% for input. Changing both selectors switched
the server's default nodes. Removing both sources disabled the input controls
and displayed the missing-input state. There were no QML type errors in the
verified runs. The overlay was 384 × 262 at (888, 34) and the bar reservation
remained 26. [Private volume capture](../../experiments/visual/straight-bar/preview-wayland-pipewire-volume.png).

Qt lint passed for the changed Volume controls and adapter. All 19 offscreen
Qt checks passed. The added case verifies that external changes update the
panel without replayed writes, a keyboard change issues one write, and loss
of the input device disables its picker and slider.

### PipeWire adapter import failure

Against `f6d44d4`, a private Wayland host requested `MYARCH_AUDIO=pipewire`
with the service import renamed to `Quickshell.Services.PipewireMissing`
in a disposable copy. The Volume panel showed the enabled demo headphones,
microphone and application rows. The same host with the real module and
no private PipeWire server showed both device lists empty and disabled.

The host now passes its explicit adapter selection to the Volume panel.
With the import unavailable, the panel displays `PipeWire indisponível`,
disables the device pickers, mute and level controls, and omits the demo
application rows. The installed module with no server retains its empty
device states. With the opt-in unset, the interactive demo still opens.
The same three cases were inspected using temporary QML instrumentation
inside the private Wayland host. All released the 26-unit reservation.

The isolated Qt case covered unavailable controls followed by a usable
audio model. The original private PipeWire server probe also passed with
two virtual outputs and two virtual inputs, checking external level updates,
mute, independent volume writes, default-device selection and source removal.
No user audio server or hardware device was involved in these checks.

## Private StatusNotifier tray pilot

Starting the experimental Wayland host with `MYARCH_TRAY=status-notifier`
enables the [StatusNotifier adapter](../../experiments/visual/straight-bar/StatusNotifierTray.qml).
The existing `<` button opens the independent panel, which shows registered
items with the title and icon reported through the native service. Activatable
entries run their primary action. Menu-only items remain visible and have
their activation disabled. [Quickshell tray item API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.SystemTray/SystemTrayItem/).

Three private Wayland runs used a new session D-Bus and two generated
StatusNotifier entries. Registration grew the open panel from 264 × 91 to
264 × 149 at (1008, 34). The item names and protocol-provided pixmap appeared
in the [capture](../../experiments/visual/straight-bar/preview-wayland-status-tray.png).
A click on the menu-only row sent no calls. The primary item received exactly
one `Activate` call and the panel closed. After both services disconnected,
the open tray returned to its empty state and original size. The host kept
a 26-unit bar reservation and released it at exit. The notebook's main
session D-Bus remained outside the test.

The standalone Qt suite passed all 20 checks, including recovery to the empty
state, the native model contract, keyboard activation and the original
three-unit glyph hover motion.

## Native StatusNotifier menus

Menu-only rows now open their app's native menu when available. Regular rows
retain primary activation and open the same menu on right click or the
keyboard context action. The shell anchors it below the activated row.
Quickshell runs the bar host in QApplication mode for platform menus. The
menu follows the Qt widget theme, which was light in the isolated profile.
[Quickshell menu anchor](https://quickshell.org/docs/v0.3.2/types/Quickshell/QsMenuAnchor/).

Three private Wayland and session-bus runs opened a menu-only row and clicked
its action. The service received exactly one `clicked` event for the selected
menu action, with no stray primary activation. Right clicking a regular row
opened its menu, and Escape dismissed it while the tray stayed open. Toggling
the launcher dismissed the open tray menu. Disconnecting the registered apps
while a menu was open removed the menu and returned the tray to its empty
state. The Wayland trace contained four popup creations and corresponding
destructions. The bar reservation remained 26 and returned to zero at exit.
[Native menu capture](../../experiments/visual/straight-bar/preview-wayland-status-menu.png).

The 20-test Qt suite passed, including simulated menu-only activation, right
click, Shift+F10, ordinary activation and the empty state.

### StatusNotifier adapter import failure

Against `99f1fb5`, a private host on an empty session bus showed the default
preview message when `MYARCH_TRAY=status-notifier` selected a disposable
adapter copy with its import renamed to `Quickshell.Services.SystemTrayMissing`.
With the real module, the empty list showed the native empty message.

The host now forwards the explicit Loader error to the tray panel. Three
private controls read the visible label after opening the layer by IPC.
The default preview showed `Nenhum item nesta prévia`, the loaded adapter
with no registered items showed `Nenhum aplicativo na bandeja`, and the
failed import showed `Bandeja do sistema indisponível` alongside the loader's
import diagnostic. Stopping each host released the bar reservation in all
three cases. This diagnostic concerns
QML adapter loading. The installed Quickshell 0.3.2 SystemTray QML metadata
exposes an item model and registration signals without a bus readiness property.

The private native-menu regression also passed with its own generated
items, including event dispatch, Escape, tray switching and owner removal.

## Read-only NetworkManager Wi-Fi pilot

Starting the experimental host with `MYARCH_WIFI=networkmanager` enables the
[NetworkManager adapter](../../experiments/visual/straight-bar/NetworkManagerWifi.qml).
It prefers a connected Wi-Fi adapter, falling back to the first available
one, and reports the software and hardware radio state, current connection,
and cached entries with signal and security type. The existing panel displays
observed fields and uses a non-editable radio indicator. The adapter neither
starts a scan nor calls network, DNS or connection mutation methods.
[Quickshell NetworkManager backend](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/).

A private offscreen Quickshell process opened the panel against the notebook's
NetworkManager. It agreed with `nmcli` on an enabled radio, one cached entry
and one active connection, with a signal within the expected range. The
`nmcli --rescan no` before/after observations matched. The probe recorded
counts and booleans without network names or addresses. With an unreachable
system bus, the same probe showed the unavailable state and no cache.
A private Wayland run confirmed the 384 × 172 unavailable panel, direct
switching to Bluetooth and the unchanged 26-unit bar reservation.

Qt lint passed for the adapter and Wi-Fi controls. All 21 offscreen Qt checks
passed, including the read-only radio, connected and cached fixture rows,
and removing a selected entry while the panel is open. Network changes and
Bluetooth integration have separate test scopes.

### Adapter import failure

In a disposable copy, replacing the adapter's `Quickshell.Networking`
import with an unavailable fixture module reproduced a misleading state:
with `MYARCH_WIFI=networkmanager`, the failed loader previously opened the
384 × 510 synthetic panel and displayed fictitious networks. The loader now
passes a read-only unavailable state whenever the explicit opt-in has no
adapter object. An import error displays an integration error. A loaded
adapter with no available device displays the unavailable-device message.

Private Wayland checks confirmed the 384 × 172 panel for both the missing
module and unreachable-system-bus cases, with no fixture rows. In the
default path, the same invalid fixture module stayed unloaded and the
384 × 510 preview still showed fixture data. All three retained the bar's
26-unit reservation. The offscreen notebook probe agreed with `nmcli
--rescan no` on one cached and active network and an enabled radio. Its
before/after aggregate comparison matched. Qt lint passed for the adapter
and Wi-Fi panel, and all 23 straight-bar Qt checks passed.

## Read-only BlueZ Bluetooth pilot

`MYARCH_BLUETOOTH=bluez` enables the [Bluetooth adapter](../../experiments/visual/straight-bar/BluezBluetooth.qml)
in the experimental host. The [panel](../../experiments/visual/straight-bar/BluetoothPanel.qml)
shows the default adapter's power, connected devices and disconnected paired
or bonded devices. The radio and device rows are read-only and the discovery
row is hidden. An empty powered adapter, a powered-off adapter and an
unavailable adapter have distinct panel states. Unset `MYARCH_BLUETOOTH` and
restart the experimental host to return to fixture data. The regular Qt
preview always uses the fixtures.
[Quickshell Bluetooth 0.3.2 API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Bluetooth/).

An offscreen Quickshell probe with private HOME, XDG and session-bus paths
observed the notebook's BlueZ 5.88 service through its system bus. It agreed
with an aggregate interpretation of `busctl --system --json=short call
org.bluez / org.freedesktop.DBus.ObjectManager GetManagedObjects`: one powered
adapter, no connected or known devices, and no discovery in progress. The
probe logged counts and booleans. With an unreachable system bus, it reported
unavailable while the panel opened with its read-only indicator.

A private D-Bus ObjectManager fixture substituted for BlueZ. It supplied a
connected paired device, a disconnected bonded device and an unpaired device.
The first two appeared in separate groups. The unpaired device appeared only
after receiving a connected signal. A former connected device moved to the
known group, an external power change unchecked the radio indicator, and
removing the adapter and devices cleared the model. The fixture received one
`GetManagedObjects` call. Physical device transitions remain untested.

The private Wayland host showed the 384 × 172 unavailable Bluetooth surface,
switched from the fixture Wi-Fi panel, and dismissed it on a second click.
The top reservation was 0 before startup, 26 while running, and 0 after exit.
The 22-check offscreen straight-bar Qt suite passed, including a disabled
radio interaction and live-style group, empty, disabled and unavailable
states. `qmllint` passed for `BluetoothPanel.qml`. Qt's linter could not
resolve the type of `Bluetooth.defaultAdapter` from Quickshell's metadata.
The offscreen and Wayland runtime probes successfully loaded that binding.
Quickshell reported its installed Qt build/runtime patch-level mismatch in
the probes.

## Two virtual outputs and fullscreen

The private nested Labwc/Hyprland setup ran the experimental host at source
revision `50808d3`. The original nested output was 1280 × 720 at scale 1.
`hyprctl output create headless MYARCH-PROBE-2` added a 1920 × 1080 output
at scale 2 (960 × 540 logical). The test used the nested compositor's private
IPC socket. `hyprctl -j monitors`, `layers` and `activewindow` recorded
reservations, surface geometry and the client monitor and fullscreen state.
[Hyprland virtual output commands](https://wiki.hypr.land/0.57.0/configuring/core/advanced-configuration/using-hyprctl/#output).

- With two outputs, the original output had one 1280 × 26 bar and a top
  reservation of 26. The second output reserved zero. Opening and closing
  the 384 × 505 fixture Bluetooth panel left both reservations intact, and
  the panel appeared on the bar output.
- A private Qt client went fullscreen on the bar output. A `grim` sample
  at x=320, y=9 changed from the bar color to the client's solid color
  even though the bar layer remained registered. The launcher still opened
  as a 1280 × 720 overlay above the fullscreen client. A continuous `wtype`
  sequence exercised typing and Escape. The client title, bound to its
  text field, confirmed that the key after Escape reached the fullscreen
  client. Exiting fullscreen restored the bar at the same sampled point.
- Moving the client to the second output left the launcher on the bar
  output. Escape returned keyboard input to the client on the second
  output. Removing that output moved the client back to the original
  output. Recreating it and removing the original output with the launcher
  open dismissed the launcher and placed a 960 × 26 bar on the remaining
  output. The launcher could then open as a 960 × 540 overlay and close
  through the existing IPC command. Stopping the host cleared its reservation.

The transition between bar outputs emitted a duplicate `launcher` IPC
handler warning. Both the old and new output delegates instantiate the
handler in `LauncherSurface.qml`. Commands succeeded after the replacement
settled. Delivery during the overlap was unverified. The affected scope is
the experimental host's launcher command during output turnover. The next
round addresses the handler lifetime and repeats the private controls.
This evidence covers virtual outputs and the straight-bar host. Physical
output behavior, the Island host and production output policy remain open.

## Launcher command across output replacement

The [straight-bar configuration](../../experiments/visual/straight-bar/shell.qml)
registers `launcher toggle` once and forwards it to the delegate for the
current bar output, when present. The [launcher-only configuration](../../experiments/visual/straight-bar/launcher.qml)
registers the same command on its own instance. The shared
[surface](../../experiments/visual/straight-bar/LauncherSurface.qml) handles
opening, closing and focus for both entry points.

Three repeats of the two-output probe passed original-output removal with
the launcher open, command reuse on the successor output, keyboard focus
restoration and reservation cleanup. No duplicate handler or QML runtime
error appeared in the host logs. The launcher-only configuration reported
one `launcher` target through `quickshell ipc --pid <private-pid> show`,
opened a graphical fixture from a disposable XDG catalog, and toggled open
and closed with zero reservation. All four desktop-entry Python checks
passed. The package's Qt patch-level warning remained. Qt's linter still
reports `PanelWindow` as uncreatable when checking the source outside the
Quickshell runtime.

### Repeat the output-recovery check

On Arch with Labwc 0.20.3, Hyprland 0.57, Quickshell 0.3.2, Python,
`unshare` and `bwrap` available, run from the repository root:

```sh
python tests/wayland/straight_bar_output_recovery.py
```

If Labwc is in an extracted package tree, use `--labwc-root "$labwc_root"`.
The root must contain `usr/bin/labwc` and its extracted libraries in
`usr/lib`. The default render node is `/dev/dri/renderD128`. Use
`--render-node` to select another accessible DRM render node. The probe
creates private user, network and process namespaces, exposes the
selected render node and starts separate compositor sockets. The probe
uses the current checkout read-only and automatically closes its processes.

The versioned probe checks the one-output reservation, opening the launcher,
removing its output, reopening and closing on the successor output, one
launcher IPC registration, and reservation removal at host shutdown. Three
runs passed on the notebook using the previously extracted signed Arch
packages. A separate disposable copy of `21cfcc5` failed on the specific
duplicate-registration assertion. Passing `/dev/null` instead of a render
node failed the prerequisite check. This executable check complements the
earlier fullscreen and keyboard-focus evidence.

## Keyboard entry for status panels

In the experimental straight-bar host, an external keyboard shortcut can
call the same configuration-lifetime command as this CLI example:

```sh
quickshell ipc -p "$PWD/experiments/visual/straight-bar/shell.qml" call panel toggle wifi
```

The accepted targets are `wifi`, `bluetooth`, `volume`, `monitor`, `ai` and
`systemTray`. The call reports `true` when it handles a toggle and `false`
when the name is unknown or the bar output has no delegate. An IPC-opened
panel requests exclusive keyboard input while mapped and closes with
Escape or another toggle. Opening it closes the previous panel or launcher.
Opening the launcher closes the panel. Pointer-opened panels use on-demand
keyboard interactivity. The command does not install a desktop shortcut.

Three private runs toggled all six surfaces, exercised panel and launcher
switching in both directions, and checked that an unknown name left the
current panel open. A continuous virtual keyboard typed an initial marker
into the Qt client, closed the IPC-opened Wi-Fi panel with Escape, then
extended the marker in the original client. The Wayland trace reported
exclusive interactivity for each IPC-opened panel and on-demand interactivity
for pointer-opened Wi-Fi. The bar reservation stayed at 26. The 23 straight-bar
Qt checks and the private output recovery probe passed.

## Read-only Hyprland Monitors pilot

`MYARCH_MONITORS=hyprland` enables the read-only Monitors panel in
[`shell.qml`](../../experiments/visual/straight-bar/shell.qml). It displays
active output names, current pixel dimensions, scale as a percentage, and
keyboard focus. It waits for a positive mode width and height before listing
an output. The [panel](../../experiments/visual/straight-bar/MonitorPanel.qml)
can be scrolled with the arrow keys when focused and has an empty state.
The sample configuration uses the simulated editor unless explicitly opted
in. The pilot sends no monitor configuration or brightness commands.

In the private two-output compositor, the open panel matched `hyprctl -j
monitors` before a virtual add, after the add, after transferring focus to
the new output, and after its removal. `grim` captures at each step showed
1280 × 720 at 100% and, while present, 1920 × 1080 at 200%. The focus marker
followed the reference output and returned to the original output. The
bar retained its 26-unit reservation. No hardware settings were changed.

An earlier implementation used each monitor's `focused` property and
omitted the marker for the original output. The Quickshell 0.3.2 source
installs the per-output focus binding in `updateInitial`, whereas the
initial JSON refresh can construct outputs via `updateFromObject` alone.
Comparing the monitor object with `Hyprland.focusedMonitor` matched all four
runtime observations. [Monitor binding](https://github.com/quickshell-mirror/quickshell/blob/4f508be500dea6e5732cc3d50382a0048b17e7b1/src/wayland/hyprland/ipc/monitor.cpp#L20-L30),
[initial refresh](https://github.com/quickshell-mirror/quickshell/blob/4f508be500dea6e5732cc3d50382a0048b17e7b1/src/wayland/hyprland/ipc/connection.cpp#L820-L855).

`qmllint` passed for `MonitorPanel.qml`. The 23-check offscreen straight-bar
suite passed, including the default editor, the compact read-only list,
keyboard scrolling, focus marker, scale text and empty state.

## Straight-bar Qt suite discovery

`python -m unittest discover -s tests -v` now includes the existing
straight-bar QML tests. The [runner](../../tests/test_straight_bar_preview.py)
uses Qt offscreen software rendering, private HOME and XDG directories,
unreachable D-Bus endpoints and the repository's 15-second subprocess
deadline for this suite. The runner uses the synthetic preview and injected
test statuses. Quickshell and the compositor are outside this test.

The isolated run reported 23 Qt passes in 1.69 seconds. Setting invalid
Qt platform and scene backend values in the parent environment produced
23 passes under the runner's explicit environment. Substituting an absent
runner path produced the expected Python skip. Runtime probes still need
their separate Wayland or service fixtures.

The complete repository run reported 24 Python passes in 127.1 seconds.
Its nested Qt suites reported 165 differential passes and one software-shadow
skip, 22 compact passes, 148 integrated passes, and 23 straight-bar passes.
The straight-bar suite took 1.66 seconds inside the complete run.

## Run guide command validation

Two private nested Hyprland sessions used Quickshell 0.3.2 to exercise the
[runtime pilot commands](../visual/straight-bar/runtime-pilots.md#try-the-experimental-bar-in-hyprland).
The detached host reserved 26 units on the first output. Selecting the
instance by its absolute QML path found the launcher and panel IPC targets.
The launcher and Wi-Fi opened and closed with Escape, and the existing Qt
client received a new character after each dismissal. The other five panel
commands opened and closed their named layers when repeated. Killing the
instance by config path released its reservation. Relaunching with the
explicit NetworkManager setting opened Wi-Fi again and stopped cleanly,
with unavailable D-Bus endpoints as in the original private fixture.

For the keyboard checks the same virtual keyboard was present before either
overlay opened. Earlier attempts that attached or replaced the keyboard
after mapping gave inconsistent Escape delivery or focus restoration in
the fixture. These results cover the private Wayland session and service
opt-ins retain their individual evidence above.

## Arch menu to launcher handoff

The [experimental host](../../experiments/visual/straight-bar/shell.qml)
mounts the shared Arch menu in a centered overlay with exclusive keyboard
focus while open. The bar keeps its 26-unit reservation. The overlay opens
from the Arch mark or `quickshell ipc -p "$bar" call panel toggle archMenu`.
The menu lists destinations available in the host. The standalone preview
provides the three simulated installer windows.

In private 1280 × 720 Hyprland 0.57.2-3 nested in headless Labwc 0.20.3-2,
a virtual pointer clicked the Arch mark. The centered menu measured
308 × 162 logical units. A virtual keyboard opened a submenu. The first
Escape moved back to the root and the second closed it. A private Kitty
terminal received another line of input. A later click opened the same menu.
Enter on **Aplicativos** focused search in the launcher. Typing `focus`
selected the disposable profile's matching entry. Enter ran its harmless
marker action. The other entry's marker was absent and Kitty received
typing again. Escape after a separate launcher opening also restored typing.

The left crop shows the centered menu. The right crop shows the focused
launcher and filtered fixture result.

![Arch menu and launcher in private Hyprland](../visual/straight-bar/arch-menu-launcher-pilot.png)

The [output-recovery probe](../../tests/wayland/straight_bar_output_recovery.py)
also mapped the menu from IPC before and after replacing the output. Opening
the launcher released the menu overlay. Host exit restored the output's
top reservation to zero. The straight-bar suite passed 40 Qt cases,
including wide and compact tests of the shared menu with a limited set
of targets. [Pilot commands](../visual/straight-bar/runtime-pilots.md#try-the-experimental-bar-in-hyprland).

## Reversible nested desktop pilot

The [local pilot runner](../../experiments/visual/straight-bar/run_nested_pilot.py)
binds the explicitly selected parent Wayland socket and render node into a
temporary user, network and process environment. Hyprland and Quickshell
use a private home, configuration and IPC sockets. The only launcher entry
in this pilot is a local Qt demo in a writable temporary profile.

The notebook used the same runner from a private 1280 × 720 Labwc parent.
The preflight and live run passed with Hyprland 0.57.2-3, Quickshell 0.3.2-1
and Qt 6.12.1. A virtual pointer on the parent clicked the Arch logo.
A keyboard attached to the nested Wayland socket searched the launcher
and opened **MyArch Demo**. A click and typing populated its input field.

![Text input in the nested pilot](../visual/straight-bar/nested-pilot-demo.png)

Closing the nested window caused Hyprland to replace the Wayland output
with its headless fallback. The runner detected the missing Wayland output
and closed its own shell and compositor. A separate run verified Ctrl+C.
Both runs left the parent responsive and returned its screenshot to the
pre-launch image byte for byte. The isolated process inventory showed no
pilot compositor, shell or demo after exit.

The notebook's forwarded X11 session produced the local-Wayland diagnostic
before starting the pilot. The Omarchy workstation itself remains to be
checked from its local terminal.
[Run the pilot](../visual/straight-bar/runtime-pilots.md#run-the-nested-pilot-on-omarchy).

## Local notebook pilot

The preflight passed directly on the notebook's active Wayland session,
using baseline `0c80303`. Its first live startup reached the private IPC
socket before the nested compositor could answer the layer query and hit the
two-second timeout. The [runner](../../experiments/visual/straight-bar/run_nested_pilot.py)
now waits for a live Wayland output before starting Quickshell and treats
a timed-out query as a pending response during startup.

The corrected runner mapped the bar on a 940 × 1016 nested output. Input
directed to that private socket opened the Arch menu, entered **Aplicativos**,
searched for `MyArch`, launched **MyArch Demo**, and typed into its field.
The captured launcher and demo showed the search and typed text.
Interrupting the runner removed its nested compositor and preserved the
original Wayland socket. The Omarchy workstation remains a separate check.

## Notebook audio integration

The notebook was already using the accepted audio stack. The user services
for PipeWire and WirePlumber were running and the PulseAudio compatibility
socket was active. The PipeWire ALSA, PulseAudio and JACK compatibility
packages and the SOF firmware were installed. The integrated ALSA speaker
and digital microphone were the default devices. PipeWire routed a silent
PCM stream to the live speaker sink. The existing Hyprland media bindings
for output volume and both mutes use `wpctl`. The check preserved the user's
service configuration, defaults, volume and mute settings.

Private PipeWire and WirePlumber verified the live adapter's initial device
levels, edits in both directions, output and microphone mute, selection of
both defaults, output removal and fallback, and availability of a newly
attached output. A silent playback stream appeared in the application
list. Its volume and mute could change independently of the default output,
and its row disappeared when playback stopped.

The experimental host ran under Hyprland nested in a private Wayland
compositor with the same private audio graph. IPC adjusted output volume,
opened the OSD and toggled both mutes. The volume panel opened through IPC
and closed with Escape. The shared Qt tests cover live state binding,
including application volume, mute and removal. The OSD and bar mute icon
were exercised in wide and compact layouts.
Acoustic speaker output, microphone recording and external audio hardware
require local equipment or listening to verify.
[Run the live adapter](../visual/straight-bar/runtime-pilots.md#live-audio-controls).

## Live network and Bluetooth controls

The notebook had active NetworkManager, wpa_supplicant, systemd-resolved and
BlueZ services. The Wi-Fi adapter showed the existing connection. A read-only
probe returned its IPv4 address, gateway, DNS and IPv6 address. BlueZ
reported one available adapter with power off. Tests against the notebook's
services preserved its radio state, profiles and SSH connection.

The adapters use the Quickshell device models. Opening the Wi-Fi panel
enables its scanner so unconfigured access points appear. Closing the
panel releases it. The NetworkManager helper sends hidden-network
credentials through process stdin and then D-Bus. It starts the profile as
volatile and persists it after activation. The BlueZ helper registers an
agent for the initiated pairing and releases it when the operation ends.
Discovery holds a separate D-Bus connection with a 20-second deadline.
[Quickshell networking API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/) ·
[NetworkManager activation API](https://networkmanager.pages.freedesktop.org/NetworkManager/NetworkManager/gdbus-org.freedesktop.NetworkManager.html#gdbus-method-org-freedesktop-NetworkManager.AddAndActivateConnection2) ·
[BlueZ Agent API](https://github.com/bluez/bluez/blob/master/doc/org.bluez.Agent.rst).

A private D-Bus fixture received Wi-Fi radio, scan, open-network activation,
disconnection, saved-profile activation and profile deletion requests.
Its hidden-network cases checked validation, successful persistence and
failed-activation cleanup. BlueZ cases covered radio,
discovery and stop, device connection and disconnection, trust, removal,
and pairing confirmation, rejection and cancellation. Quickshell loaded
both models, requested scan and open-network activation, carried a BlueZ
confirmation to the shell and reflected an external power update. Under
private nested Hyprland, both live panels opened via IPC and closed with
Escape. The Qt suite exercises password entry by keyboard, credential
clearing, unavailable states and pairing by device ID when names collide.

Joining a physical access point and pairing with physical peripherals
remain local hardware checks. The notebook's connection stayed up
throughout validation.
[Run both adapters](../visual/straight-bar/runtime-pilots.md#live-network-and-bluetooth-controls).

## Local runtime pilot with notifications and backlight

The notification service received real D-Bus messages on a private bus.
The regression test sent a replacement with the same ID and checked the
updated text and single row. It observed the external `ActionInvoked`
signal, transient expiry, a client close, DND and archive-all. Notification
text uses plain text. Quickshell 0.3.2 assigns the D-Bus expiry value directly
to `expireTimeout`, so the banner consumes milliseconds.
[Notification API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Notifications/NotificationServer/) ·
[Pinned Quickshell implementation](https://github.com/quickshell-mirror/quickshell/blob/v0.3.2/src/services/notifications/notification.cpp).

The foreground launcher passed preflight under Hyprland 0.57.2 nested in
private headless Labwc 0.20.3. It accepted a free notification name and declined a second
request once the service had registered. An incoming test notice mapped a
banner. Opening the notification center hid the banner, and Escape closed
the center. The launcher found a desktop entry in the disposable session
catalog and activated its harmless marker command by keyboard.

The same host read and adjusted a mock backlight using the real brightness
IPC and displayed the OSD. Two queued changes moved the fixture from 40%
to 50%. A separate private PipeWire graph moved a null output from 30%
to 35%. Wi-Fi, Bluetooth, monitor and volume surfaces each opened. The
Wayland test provided no system D-Bus, so wireless hardware transitions
remain covered by the previous round's isolated service tests and local
hardware checks. The 26-unit reservation disappeared after the bar exited.
The existing output recovery probe also passed a separate run.

The physical notebook backlight was identified and read without a write.
Physical brightness changes and the local Omarchy session remain to be
checked. No privileged commands were needed for the implementation or
verification.
[Kernel backlight interface](https://docs.kernel.org/gpu/backlight.html) ·
[Start the pilot](../visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot).
