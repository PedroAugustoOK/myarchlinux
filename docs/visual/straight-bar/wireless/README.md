# Wi-Fi and Bluetooth panel designs

Both panels use square corners, a fixed header and a separate surface under
their respective bar buttons. The layout is based on the supplied
[Wi-Fi and Bluetooth sketches](../README.md#wi-fi-and-bluetooth).
The table preserves the original captures. The current Wi-Fi preview appears below.

| Panel | Overview | Details | Radio off |
| --- | --- | --- | --- |
| Wi-Fi | [Connection summary and networks](wifi-overview.png) | [Connection metrics and DNS](wifi-details.png) | [Disabled state](wifi-off.png) |
| Bluetooth | [Device groups](bluetooth-overview.png) | [Device information](bluetooth-details.png) | [Disabled state](bluetooth-off.png) |

Wi-Fi shows the connected network's signal and frequency above the available
networks. Open the connected network for link speed, latency, packet loss and
the DNS selector. Use **Adicionar rede** to enter a sample network name.
Bluetooth gives connected devices and their battery values more emphasis.
**Tentar novamente** appears beside the failed device and simulates a
successful retry. Both panels include empty states and scroll beneath the
fixed header on shorter windows.

[Compare with the first design pass](https://github.com/PedroAugustoOK/myarchlinux/blob/4598070bf939b41ea805de96c7fe11faefc531ca/docs/visual/straight-bar/wireless/README.md).

Run `./experiments/visual/straight-bar/run.sh` from the repository root. Open
either panel and use `Tab` or `Shift+Tab` to move between controls, `Space` to
activate a focused button, and `Esc` to close the panel. The back arrow restores
focus to the row that opened the details when that row is still available.
The default preview uses in-memory sample data. The opt-in service adapters
send connection and radio actions to NetworkManager and BlueZ.

## Redesigned Wi-Fi window

[Current bar and Wi-Fi refinement](../bar-and-wifi/README.md)

The owner verified the installed design on household Wi-Fi. Guest sign-in
and institutional profiles still need physical network acceptance.

[Overview, guest portal and connection details](wifi-redesign-overview.png) ·
[Institutional Wi-Fi, hidden network and password retry](wifi-redesign-actions.png)

The 320 px window keeps the radio control in the header and hidden-network
and institutional access in a fixed footer. The network list scrolls between
them. Rows show security, saved status and signal when available. The connected
row opens the details. A guest portal gives the browser action priority, with
an explicit recheck and per-family connectivity in details. At compact
height, the sign-in status sits in the header and the portal action starts
the scrolling body. The action remains readable on hover and press. Addresses, gateways
and link DNS wrap and can be selected. The short disconnected, disabled and
hardware-blocked states explain the next available action in context.

| Task | Preview behavior |
| --- | --- |
| Power and discovery | The radio control follows the adapter. Refresh asks for one scan and the list updates from backend events. |
| Open or saved network | Select the row and connect. Stable row keys preserve focus during signal updates. The selected interface, SSID and security key identify the action. An ambiguous key is rejected. |
| Personal network | New secured networks prompt for a masked password. The reveal control, inline retry, submission clearing and byte limits apply to supported security modes. |
| Hidden network | Enter the exact SSID and choose WPA/WPA2 Personal, WPA3 Personal, open or OWE. The standalone form saves an inert sample row with its selected security and clears the password. |
| Hotel or guest Wi-Fi | Open the confirmed portal and recheck access. The standalone preview lets reviewers connect to **Visitantes Demo** and simulate completing the login. |
| University or enterprise Wi-Fi | An existing institutional profile connects through NetworkManager. First-time eduroam setup links to CAT in the native shell and displays its address in the preview. Other 802.1X rows direct users to their institution's IT team. |
| Connected and saved profiles | Disconnect from details. Forget presents separate keep and remove actions, with focus on keep. |

Use `Tab` and `Shift+Tab` to move between controls, `Up` and `Down` to move in
the network list, `Enter` or `Space` to activate the focused action, `Alt+Left`
to go back, and `Esc` to close the window. The fixed footer
remains available while the list scrolls. When the selected row remains in the
list, returning to the overview restores its focus. The screenshots are Qt
renders of synthetic data using the Oráculo light and dark themes.

Run `./experiments/visual/straight-bar/run.sh` and open Wi-Fi to review the
demo. The repository preview covers the existing NetworkManager controls. An
institutional profile comes from the institution, and profiles outside the
device's available-network model need separate management. Real captive portal
sign-in and institutional association remain acceptance tasks.
[Compact hidden-network and eduroam fixtures](hidden-eduroam-preview.png) ·
[Guest portal before and after at compact height](portal-compact-refinement.png)
[Quickshell network device model](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/NetworkDevice/)

## Radio preferences at startup

NetworkManager saves the Wi-Fi switch in its persistent state and restores
it when the service starts. Saved Wi-Fi connections retain their own
autoconnect settings. The hardware switch can still block the radio.
[NetworkManager radio state](https://networkmanager.dev/docs/rfkill/)

The Bluetooth switch in the MyArch panel saves the adapter's confirmed
power state under `${XDG_STATE_HOME:-$HOME/.local/state}/myarchlinux/bluetooth-power.json`.
MyArch restores it when that adapter is ready in the desktop session.
The preference belongs to the adapter's address so it follows the device
if BlueZ changes its object path. A disconnected or blocked adapter keeps
its saved preference and applies it when available. The saved setting
covers adapter power. Pairing and reconnection use the BlueZ device settings.
[BlueZ Adapter API](https://man.archlinux.org/man/org.bluez.Adapter.5.en)

## Connectivity pilot

The repository's NetworkManager adapter includes the
[Wi-Fi study pilot](../../../audits/2026-12-14-wifi-study.md). Connected Wi-Fi
shows access by IP family in the network details. A captive portal adds a
marker to the bar and a button to open the configured check URL in the default
browser. Use **Verificar acesso à internet** to ask NetworkManager to check
again when its existing connectivity preference is enabled.

## Where to edit

- [WifiPanel.qml](../../../../experiments/visual/straight-bar/WifiPanel.qml)
  contains the sample networks, DNS options and Wi-Fi layouts.
- [BluetoothPanel.qml](../../../../experiments/visual/straight-bar/BluetoothPanel.qml)
  contains the sample devices, grouping and Bluetooth layouts.
- [RadioPanel.qml](../../../../experiments/visual/straight-bar/RadioPanel.qml)
  owns header, switch and scrolling behavior. [RadioRow.qml](../../../../experiments/visual/straight-bar/RadioRow.qml)
  defines the selectable list rows, and [RadioDetails.qml](../../../../experiments/visual/straight-bar/RadioDetails.qml)
  defines the label and value layout used in details.

## Bluetooth refinement

[Connected devices, details and removal confirmation](bluetooth-redesign.png)

The device list uses the Wi-Fi row measurements, shared focus outline and
connected marker. It shows battery percentage when BlueZ reports it.
Up and Down move through both device groups. Opening details uses the
device name as the heading. Returning restores focus by device ID, even
when that device moved between known and nearby. Search and retry are
reachable from the device list.

The details keep pair, connect, disconnect, trust and forget controls.
Pairing shows the message for the current prompt. A numeric passkey field
uses the same input limits as the existing adapter. Code-entry prompts
focus the field and consent prompts focus **Recusar**. Forget starts on
**Manter**, and **Esquecer** applies the removal. Escape or the back action
also cancels that confirmation. The screenshots use synthetic devices.
Long device headings use two lines at compact width, with the back button
beside the heading. Device facts and feedback use literal text. A pairing
prompt follows its device ID, so another device with the same name cannot
show the first device's code. After consent, refusal or code entry, focus
returns to the device action or to Back. A display-only code keeps the
cancel action available.
[Compact pairing consent in light and dark](pairing-compact.png)

Physical pairing, reconnection and adapter behavior remain open.

## Compact proposal for review

The [compact Wi-Fi and Bluetooth proposal](compact-proposal.png) is a static,
synthetic visual mockup based on the owner's latest screenshot. Its panels are
320 px wide, with 17 px headings, 14 px primary text, 16 px interior margins
and example-dependent heights. Wi-Fi illustrates an empty available-network
list; Bluetooth shows two fictitious devices. The preview has no live data,
interaction, scrolling or keyboard behavior. It is a design proposal, not the
installed shell; its colors illustrate the screenshot's palette rather than
following the active theme.

Recreate the image with
`experiments/visual/straight-bar/compact-wireless-preview/render.sh` from the
repository root. It uses Qt Quick Test with offscreen software rendering and
isolated HOME, XDG and D-Bus paths. The image is rendered at scale 1. Actual
font readability, long content, dynamic sizing, all states, input behavior and
physical display acceptance remain to be checked if the proposal is adopted.

## Compact implementation and recovery

The repository now contains a compact implementation for owner testing: 320 px
surfaces, 17 px headings, 14 px primary rows and content-dependent height
bounded at 560 px, with scrolling. The Qt fixture suite verifies selection,
keyboard flows and synthetic short and long lists. The installed QML files matched the implementation when checked after the
owner reported the result looked good. IPC was responsive; comprehensive
physical interaction and private compositor testing remain open.

Before the attempted deployment, the five installed files were copied and
byte-compared at
`~/.local/state/myarchlinux/backups/wireless-before-compact-igVlUfXM/`.
The prepared `scripts/deploy-compact-wireless.py` checks the original installed
file hashes, makes a complete snapshot, exchanges directories atomically and
triggers the previous shell watcher. It was tested only with an isolated
filesystem fixture. After deployment it prints the full snapshot path. For
recovery, compare current files and preserve subsequent changes, then follow
the [snapshot exchange procedure](../themes/theme-system.md#validation-and-recovery)
with the printed backup directory and `names = ('straight-bar',)`. The
exchange swaps the backup and current directory; verify the shell and the
wireless panels afterward. Do not overwrite later work blindly.

## Wi-Fi detail and password states

The Wi-Fi detail panel shows a password field immediately for a new supported
secured network; saved networks keep their connect and forget actions. The
connection action and field are disabled while connecting, with progress in the
divider. On a retryable authentication failure, the empty masked field contains
**Confira a senha. Tente novamente.** in the error color instead of a separate
status row. The field height is unchanged between entering and retrying; typing
clears the inline indication. The eye control can temporarily reveal input and
returns to masking when the field is cleared. Passwords are cleared after
submission and when the field closes. NetworkManager's retry reasons include a
missing secret and authentication timeout, so the message asks the user to check
the password rather than asserting a particular cause. Other backend messages
remain separate. The hidden-network workflow remains available.

The owner's local visual reference was inspected read-only; its SHA-256 is
`d2ff4837f8572e107d9d2ef1bf98b407b4781ea56443359ea448d36ac67160c6`.
It includes a personal network identifier and is not published here. The
reference depicts known, new, failed and connecting states; the owner explicitly
requested the failure message inside the field. The text-entry and retry flow is
verified with synthetic backends; real network authentication and physical
review remain pending.

The previous installed `WifiPanel.qml` is saved at
`~/.local/state/myarchlinux/backups/wifi-detail-before-Vf5GjwlH/WifiPanel.qml`.
Before recovery compare the installed file and preserve later changes. Restore
only that file with administrative access, then touch the installed `shell.qml`
to trigger a reload and verify the shell and Wi-Fi panel.
