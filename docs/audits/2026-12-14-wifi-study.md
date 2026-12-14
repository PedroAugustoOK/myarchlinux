# Wi-Fi study and connectivity pilot

The owner supplied `Omarchy-WiFi-Codex` with a guide for Omarchy v4.6.1 and a
standalone Arch implementation, a Python collector, a JavaScript state model
and a QML test. This round used the guide's inventory and delivery sequence.
The original files remain in Downloads. The pilot uses the public
NetworkManager D-Bus contract and the existing MyArch code. The source study
reports MediaTek hardware and disabled connectivity checks on the inspected
Omarchy machine. The observations below are from the MyArch notebook.

## Notebook observations

| Evidence | Observation |
| --- | --- |
| Running kernel and module trees | Arch `7.3.8-arch1-1` was running and was the only installed modules tree found. A separate recovery kernel's Wi-Fi boot was not demonstrated. |
| PCI, driver and station | Intel CNVi with Wireless-AC 9560 subsystem, `iwlwifi` and firmware `77.3cda2a2c.0`. NetworkManager reported the device managed and connected. |
| Network stack | NetworkManager 1.58.1, active `wpa_supplicant` and `systemd-resolved`, inactive `iwd`, configured `dns=systemd-resolved` and the resolved `resolv.conf` stub. |
| Existing checks | Available and enabled. The Arch check endpoint was configured, and NetworkManager reported `full` globally. A separate read through the pilot reported full IPv4 and local IPv6 for the tested Wi-Fi device. |
| Passive sampling | 30.01 s at 5220 MHz, VHT and 80 MHz at both endpoints, two spatial streams in the sampled rates, signal −52 to −49 dBm, power save on, and zero reported driver transmission failures or beacon losses during the interval. |
| Gateway sampling | 30 replies from 30 requests at 1 Hz, 0% loss, p50 2.65 ms, p95 5.64 ms, maximum 17.6 ms. The association, route and counter checks accepted the interval. |

The first collector invocation identified a missing `iw`. For both samples,
`iw` 6.17-1 was fetched from the configured Arch mirror, verified against the
Arch package signing keyring, and extracted to a temporary directory for use
on `PATH`. No package was installed. The supplied QML test passed on Qt 6.12.1.
A temporary copy with an intentionally wrong expected state exited with code 1.
The gateway probe sent traffic only to the configured local IPv4 gateway. No
SSID, BSSID, route address or raw diagnostic record is included here. PHY rates
are instantaneous driver readings. LAN throughput, latency under load and the
effect of tuning require separate measurements.

## Pilot behavior

At base `ee2fee9`, the Wi-Fi adapter already used Quickshell to select a managed
device, display cached APs, and handle connections and radio controls. Opening
network details started a separate Python request for addresses, gateways and
DNS. One shell-wide observer now provides those fields and the status for each
configured IP family. Quickshell selects the displayed device as before. The
observer uses NetworkManager's per-device results and configured routes. It
does not use the system-wide result to decide whether Wi-Fi needs login. The
panel distinguishes checking disabled, local-only connectivity, limited access
and a portal on one family even if another has internet. The details show
DNS reported for the link by NetworkManager. Effective DNS for an application
still depends on resolved's routing, VPN and application settings.

The initial display uses the daemon's cached per-device state while checks are
enabled. Changes to the daemon, connection, access point, route, IP configuration,
sleep state or check setup invalidate prior results. Later family events or an
explicit recheck supply fresh data for the current generation. A short grace
period suppresses transient limited results. The observer adds no periodic
scan, ping or connectivity probe. The existing Quickshell scanner remains tied
to panel visibility, and the daemon may continue its own scheduled checks.

The bar indicates a portal, and the panel offers **Abrir portal de acesso**.
The observer confirms the generation and configured HTTP(S) URL again when
the button is pressed. The operating system opens the default browser over its
current route. The check button asks NetworkManager for a single global probe,
then rereads the selected Wi-Fi generation without trusting the global result
for the display. Closing the panel or authenticating leaves the browser under
the user's control. The pilot uses the existing NetworkManager preference and
does not configure an endpoint, enable probes or manipulate VPN routes.

The [NetworkManager device API](https://networkmanager.dev/docs/api/latest/gdbus-org.freedesktop.NetworkManager.Device.html),
[manager API](https://networkmanager.dev/docs/api/latest/gdbus-org.freedesktop.NetworkManager.html)
and [Quickshell Wi-Fi device API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/WifiDevice/)
describe the applicable runtime contracts.

## Remaining acceptance

Use an operator-controlled guest network with a captive portal to validate the
default browser redirection, actual login, and transition to unrestricted
access without interrupting the normal SSH route. Repeat with Ethernet or a
VPN present, and check suspension, overlapping AP names with different
security, and a second Wi-Fi adapter. The current adapter still selects network
actions by the Quickshell entry name. Profile UUID selection, a desktop
SecretAgent, and scan completion via `LastScan` remain separate implementation
steps. Measure LAN throughput against a wired peer, then compare gateway and
external latency under controlled load before changing power, radio, DNS,
backend or kernel settings. No live shell files or network settings were
changed by this round.
