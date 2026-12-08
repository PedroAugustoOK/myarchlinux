# Active development round

- **Round** `myarch-clean-arch-initial-configuration`
- **Roadmap item** [Initial MyArch configuration plan](arch-reinstall.md#initial-myarch-configuration-plan)
- **Status** `Ready for review` for the Omarchy comparison and restored Quickshell MCP. Physical mouse discovery remains open.
- **Comparison base** `8e6dc1b`
- **Work branch** `main`
- **Next actor and action** Compare the Omarchy desktop's actual controller, kernel and BlueZ versions with the notebook while the same mouse is in pairing mode. Retest the reported link transition with a connected peer.
- **Authorization** The owner authorized executing the remaining setup plan, including its system and session changes. Authentication material supplied separately is omitted.

> Fiz login no github.
> Execute os resto do plano de ação. Você tem permissão e acesso total a tudo.

## Plan

- Synchronize the existing local commits and set clone-local Git identity and authentication.
- Verify the local seat, stock boot and SSH recovery. Save private copies of existing configuration, then migrate DNS with the existing rollback procedure.
- Compare installed packages with the minimal base and exercise local audio and Bluetooth with available hardware.
- Prepare a standalone Hyprland candidate and validate its configuration, session and keyboard workflow. Exercise the MyArch bar in the foreground without making it a startup component.
- Record which physical checks were observed and publish the verified configuration and remaining checks.

## Checkpoint

GitHub CLI authentication worked. The clone now uses the authenticated
account's GitHub no-reply commit identity and a clone-local credential helper.
The initial plan and inventory reached remote `main` at `8e6dc1b`.
The [previous inventory](https://github.com/PedroAugustoOK/myarchlinux/blob/47eb2f5/docs/project/current-task.md)
contains the original preflight results.

## Result and review

| Plan items | Verified result | Pending acceptance |
| --- | --- | --- |
| 1 | Published the plan and set clone-local Git identity and authentication. | None. |
| 2–4 | Confirmed the running stock Arch kernel and an active local TTY login. Saved existing network settings in a private administrator backup. The existing DNS procedure ran in an independent systemd unit with its built-in rollback. NetworkManager reports `dns=systemd-resolved`, the stub symlink is in place, and system and resolved lookups passed. The active supplicant owns an interface. Wi-Fi remained connected and a new loopback SSH handshake passed. | Reconnect Wi-Fi and establish a fresh authenticated SSH session from the workstation. |
| 5 | Recorded the [minimal package set](arch-reinstall.md#minimal-package-baseline). Installed `ttf-dejavu` because no system font was available to Kitty. | None. |
| 6–7 | PipeWire played a short generated signal through the default speaker sink. Its mute state changed and was restored. The physical microphone stream delivered bytes, which were discarded. BlueZ is active, its controller is powered, and there was no paired target. | Confirm audible playback and microphone behavior at the notebook, then pair and reconnect a peripheral selected by the owner. |
| 8–11 | Added a [standalone Hyprland candidate](../../experiments/visual/hyprland/hyprland.lua). `Hyprland --verify-config` passed. A private nested session reported the intended bindings. Starting Kitty, switching workspaces, restoring focus and closing the window passed via Hyprland IPC. A virtual-keyboard attempt did not trigger the shortcuts in that nested session. | Check physical screen, scale, keyboard and touchpad. Exercise the shortcuts and return to the console. |
| 12–13 | The straight-bar unittest selection passed all 10 entries, including 40 offscreen Qt passes and the private notification check. The foreground entry point passed its live preflight on a private Hyprland output. It reserved the top edge, opened the Arch menu, launcher, volume, Wi-Fi and Bluetooth surfaces via IPC, and released the reservation on exit. | Run the foreground entry point on the physical session and verify its live service adapters. |
| 14–15 | Published the candidate, observed verification and local-session instructions as a checkpoint. | Perform the clean-login daily-use check and record acceptance before reviewing startup integration. |

The private runtime check used Labwc 0.20.3 and wlroots 0.20.2
from signed Arch archives, temporary configuration and runtime directories, a
private session bus, and an unavailable system D-Bus address. Labwc
used GLES2 with the render node, and the Qt bar used software rendering.
The diagnostic packages were extracted temporarily. The candidate was
started using an explicit path and the bar in the foreground.

The DNS change was applied during the SSH-driven round as a systemd job
independent of the SSH process, with the observed local TTY available for
recovery. The resolver script's rollback location is recorded in
`journalctl -u myarch-initial-dns`; see the
[rollback procedure](notebook-dns.md). The observed connection remained
active through migration.

## Physical acceptance plan

**Plan base** `f77a2a7`. The prepared plan was published in `0db81b5`.
This continues the physical checks from the initial configuration round.

> Por enquanto o notebook ainda está no tty.
>
> Vamos fazer o próximo plano de ação.

The owner then authorized executing the plan.

> Execute

Use the [existing standalone candidate and foreground commands](arch-reinstall.md#try-the-myarch-hyprland-configuration).
Record each result as passed, failed, or pending with the missing prerequisite.

1. **Confirm recovery from the local TTY.** Check that the owner can use
   the console and that a second local TTY is available if the graphical
   session stops responding. Keep the current SSH session available while
   starting the desktop.
2. **Start the standalone Hyprland candidate manually.** Confirm an image
   on the internal display and open Kitty with Super+Enter. If either
   fails, return to the TTY and collect the relevant error before testing
   the bar.
3. **Check the physical input and display.** Verify legibility and scale,
   the keyboard layout used by the owner, touchpad behavior, workspace
   switching, directional focus, window move and close. Record specific
   gaps for a private local override or an update to the candidate.
4. **Run the MyArch bar in the foreground.** Run the preflight in Kitty,
   then open the Arch menu and use the launcher to start an installed
   application. Verify that opening and dismissing the launcher restores
   typing to Kitty and that the bar reserves the top edge.
5. **Validate the live panels with the notebook hardware.** Confirm
   audible playback, mute and microphone behavior, and check that the
   Wi-Fi panel shows the active connection. Test pairing and reconnection
   only with a peripheral selected by the owner. If one is unavailable,
   record Bluetooth as pending and continue the session checks.
6. **Verify shutdown and repeat from the TTY.** Stop the foreground bar,
   confirm that it releases the top edge, and exit Hyprland back to the
   console. Start again from the TTY and repeat the terminal, launcher,
   and workspace flow.
7. **Reconnect Wi-Fi from the local console.** With a local recovery path
   available, reconnect the existing network profile, verify DNS and
   establish a fresh authenticated SSH session from the workstation.
8. **Publish the acceptance checkpoint.** Record the observed results and
   any reproducible defects, then publish the exact next action. Review
   automatic startup in a separate round after physical acceptance.

### Physical acceptance results

| Steps | Observed result | Pending |
| --- | --- | --- |
| 1–3 | Preserved the logged-in `tty1` and active SSH connection. Hyprland ran twice as the normal user in a transient logind session on a spare VT on `seat0`. It enabled the internal display at 1920 × 1080, 60 Hz and scale 1.5 and enumerated keyboards and pointing devices. A temporary Linux input device on that seat exercised the real keybindings for opening Kitty, switching workspaces, directional focus, moving a window and closing it. | Owner checks image, scale, keyboard layout and touchpad on the physical hardware. |
| 4 | The foreground preflight passed on both runs. The bar reserved the top edge; the Arch menu opened and closed; the launcher found and started the installed Kitty desktop entry. Dismissing the launcher restored focus to the previous window. | Owner checks the visible workflow at the notebook. |
| 5 | Wi-Fi, Bluetooth and volume panels opened and dismissed on the physical session. The previous PipeWire checks established playback, recording transport and mute restoration. BlueZ had a powered controller and no paired target. | Confirm audible playback and microphone behavior. Pair and reconnect a selected Bluetooth peripheral when available. |
| 6 | Both runs stopped the foreground bar, verified its reservation was released, and exercised the compositor exit shortcut. The original TTY became active each time, and the transient graphical unit stopped. The second run repeated the Kitty, launcher and workspace flow. | None for the automated check. |
| 7 | A transient systemd job performed a controlled disconnect and reconnected the existing Wi-Fi profile while the original TTY was active. The journal confirmed both operations, system and resolved DNS queries, and a fresh loopback SSH handshake. NetworkManager reported full connectivity afterward. | Authenticate a new connection from the workstation. |
| 8 | The observed results and remaining checks are recorded in this checkpoint. | Record owner observations before reviewing startup integration. |

The initial `openvt` attempt returned to the recovery TTY after
Aquamarine failed to create a backend. Both successful runs used a transient
systemd unit with a PAM login session attached to the test VT, followed by
an explicit return to the original VT. The local candidate configuration
was unchanged and no automatic startup was installed. The keyboard
test used the kernel input path to the real seat, while the physical
keyboard and touchpad remain owner acceptance checks.

### Bluetooth keyboard authorization

> estou conversando contigo pelo desktop via ssh. O notebook segue no tty.
> Vamos se conectar no meu teclado para testar o bluetooth, apenas enviar esse prompt vou colocar para parear.

Pair the owner's keyboard, check that BlueZ connects it, and verify that
the notebook registers a keyboard input device. Keep Bluetooth addresses
and any pairing passkey out of the repository.

The notebook remained at `tty1`. BlueZ was active, the controller was
powered, and neither software nor hardware rfkill was set. Discovery
started in Bluetooth LE, BR/EDR, and automatic modes. One transient
advertisement appeared without enough information to identify the
keyboard, and a subsequent scan produced no named keyboard. Discovery
ended without pairing a device.

The owner identified the peripheral as the 8BitDo Retro 87 Mechanical
Keyboard Mecha BREAK and confirmed the fast pairing indicator with the
Bluetooth mode selected. Its expected advertisement is
`8BitDo Retro Keyboard X`. [Manufacturer manual](https://download.8bitdo.cn/Manual/PC-Peripherals/Retro-87-Mechanical-Keyboard-MechaBREAK-cn.pdf#page=6)

Automatic discovery returned zero devices both before and after a
controlled adapter power cycle. The controller was powered again before
the second discovery. A short HCI capture during the retry saw zero
advertising or inquiry reports and none of the checked HCI error events.
The source of the missing advertisement is unresolved. A second nearby
scanner is the next comparison. No keyboard was paired.

The owner completed the independent discovery control.

> Sim apareceu. No celular e no desktop.

Check scanning while holding the notebook's Bluetooth USB device awake.
Compare LE and BR/EDR receive events, restore its original power policy,
and keep the current Wi-Fi connection available.

With the USB device held awake, HCI reported 69 LE advertising events
and zero BR/EDR inquiry results. BlueZ saw five devices with no named
8BitDo match. The temporary power policy was restored. The adapter is
Intel USB `8087:0aaa`. A proposed Linux patch for that ID describes a
controller that can stop delivering advertisements during active
discovery. This is a lead for testing, with no root cause confirmed for
this notebook. The next controlled check rebinds only the Bluetooth USB
interface, then starts discovery immediately. [Linux Bluetooth patch discussion](https://lists.openwall.net/netdev/2026/11/17/761)

The USB interface rebound successfully and BlueZ again reported a powered
controller. Automatic, BR/EDR, and LE discovery detected four devices
without a named 8BitDo match. No device was paired. Wi-Fi and SSH remained
available. The 8BitDo was visible on two other scanners, and the notebook
received some LE traffic during the awake test. Matching the target by
its address would distinguish an unnamed advertisement from a missing
target report.

The owner supplied the target address privately. None of the automatic,
LE, or BR/EDR BlueZ discovery passes exposed a matching device object.
A directed management pairing attempt failed to establish a BR/EDR
connection. Directed pairing with LE public and random address types
ended without a pairing result or passkey prompt. BlueZ reported no
paired devices afterward. Wi-Fi and the original TTY remained available.
The target address was kept out of the project record.

### Bluetooth mouse comparison

> Vamos testar com o mouse

Use the notebook's existing controller to discover and pair the owner's
mouse. Check the connected state, the resulting pointer device and
reconnection. Keep device addresses out of the repository.

Automatic discovery received one advertisement with no mouse candidate.
Separate LE and BR/EDR scans produced four advertisements without a
named device or mouse identifier. No device was paired.

### Manual notebook session

> É mais fácil testar manualmente. Vamos inciar o hyprland e o quickshell e faço esses testes.

Start the existing Hyprland candidate in a transient login session on a
spare VT, keeping the original console and SSH available. Run the
MyArch bar's live preflight and start the bar as a foreground process
inside the session. Confirm that its layer is mapped on the internal
display and leave the session running for the owner. The owner can exit
back to the original VT with the candidate's existing exit shortcut.

The transient `myarch-manual-desktop.service` is active on `tty2` and
the original `tty1` remains available. The preflight passed in the
physical session. Quickshell mapped the MyArch bar and reserved 26
logical pixels on the internal 1920 × 1080 display. Bluetooth and SSH
remain active. The bar uses the existing live adapters and is launched
as a foreground child of the graphical session. The session has no
automatic shutdown deadline, so the owner can test and exit at their
own pace. No automatic desktop startup was configured.

### Desktop adjustments after manual testing

> Consegui conectar no teclado, mas conseguir notar alguns problemas.
>
> 1- Precisamos adicionar uma opção da para modificar a escala na UI do monitor (Atualmente está 150%)
> 2- O mouse não aparece de nenhuma forma para lista de disponíveis
> 3- Após terminar a busca de dispositivos os dispositivos desconectam e conectam de novo.
> 4- Toda janela nova aberta do Hyprland abre em foco. Deixe as configurações padrão do hyprland na versão atual dele. Deixe apenas para abrir o terminal com super enter

- Keep the Hyprland 0.57.2 compositor defaults, with Super+Enter as the
  only project binding. Verify the configuration and update the console
  recovery instructions.
- Add live, per-output scale choices to the monitor panel and verify
  the scale on a private compositor output. Keep preview edits simulated.
- Make discoverable BlueZ devices selectable even without a reported
  name. Check the discovery lifecycle for connection actions and record
  whether the physical mouse and disconnect/reconnect report reproduce.

#### Desktop adjustment results

- The running notebook session reloaded the minimal Hyprland configuration.
  Its only binding is Super+Enter for Kitty. The isolated Hyprland 0.57.2
  check also confirmed the built-in focus-on-activation setting. To exit
  from Kitty, use `hyprctl dispatch 'hl.dsp.exit()'`; Ctrl+Alt+F1 switches
  to the original console.
- The monitor panel offers scale changes for each active output in the
  current session. In private Hyprland, the same QML action applied 125%
  and restored the previous scale, preserving mode, position, and rotation.
  The notebook remained at 150% during the live reload. The isolated
  straight-bar suite passed all 10 unittest entries and all 40 Qt cases.
- The Bluetooth panel now includes BlueZ devices without a name and
  identifies a reported mouse or keyboard by its icon. The scan uses an
  explicit automatic transport, with duplicate advertising data disabled.
  The scan helper only requests the filter and starts and stops its own
  discovery. A live discovery finished successfully without a paired-device
  connection transition. The keyboard was disconnected at the start,
  as confirmed by the owner, so this does not validate behavior with an
  active link. Mouse availability and the reported disconnect/reconnect
  remain unverified on physical devices.

### Omarchy Bluetooth comparison and Quickshell MCP recovery

> O mouse ainda não aparece no notebook. Mas aparece no desktop com Omarhcy.
> Veja no repositório do Omarchy como que ele configura o bluetooth e pesquise na internet a melhor forma de configurar.
> Também arrume o quickshell mcp.

- Inspect the official Omarchy revision and compare its BlueZ packages,
  service, power policy, discovery and optional settings with the notebook.
  Verify the recommendation against upstream documentation and keep
  findings distinct from untested driver hypotheses.
- Confirm the configured Quickshell MCP is visible to Codex, restore its
  missing pinned cache environment, and verify real tool calls and the
  existing project allowlist.

#### Omarchy and notebook Bluetooth findings

The official Omarchy default branch was `quattro` at
`d10a20835bf00ea3b1ad68135ab534b06b1261a7`. The comparison used that
source checkout read-only. The desktop's installed revision and
controller are still unknown.

| Area | Omarchy source | Fresh Arch notebook |
| --- | --- | --- |
| Service and power | Installs `bluez`, `bluez-utils` and `bluez-tools`, enables `bluetooth.service`, keeps the BlueZ `AutoEnable` default and persists power choice with an rfkill soft block. [Packages](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/install/omarchy-base.packages#L12-L14) · [Service](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/install/hardware/bluetooth.sh#L1-L17) · [Power](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/bin/omarchy-bluetooth-power#L7-L17) | BlueZ 5.88 is enabled and active. The powered Intel `8087:0aaa` controller is unblocked. The standard BlueZ dual transport and automatic power defaults apply. |
| Discovery | The Quickshell panel maintains discovery while open and releases its request on close. The CLI uses a bounded `bluetoothctl` scan. [Panel](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/shell/plugins/panels/bluetooth/Panel.qml#L491-L539) · [CLI](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/bin/omarchy-bluetooth#L565-L569) | The panel and the equivalent bounded CLI scan both use the same BlueZ stack. The CLI scan reported no mouse without involving Quickshell. |
| Privacy and reconnection | Enables `Privacy=device` on fresh setups with no pairings, motivated by Bluetooth LE controllers retaining their bonds. Its device launcher trusts selected peers after pairing or before connecting. [Privacy](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/install/hardware/bluetooth-privacy.sh#L1-L7) · [Device actions](https://github.com/omacom/omarchy/blob/d10a20835bf00ea3b1ad68135ab534b06b1261a7/bin/omarchy-bluetooth-device#L28-L42) | The notebook uses the default privacy setting. Its existing paired peer was disconnected and untrusted at inspection. Trust is a reconnection policy for a paired peer. |

Keep the stock BlueZ dual-mode setup for this comparison. Treat the
privacy override as a separate, reversible experiment for an established
LE bonding problem. The same Intel USB ID appears in a Linux proposal
for dropped LE advertising reports; the notebook's prior capture also
received some LE traffic, so this remains a diagnostic lead. Comparing
the desktop's controller ID, kernel and BlueZ version against the
notebook is more informative than replacing the panel.
[Arch Bluetooth guidance](https://wiki.archlinux.org/title/Bluetooth) ·
[BlueZ defaults](https://github.com/bluez/bluez/blob/5.88/src/main.conf) ·
[Linux patch discussion](https://lists.openwall.net/netdev/2026/11/17/761)

The owner identified the mouse as Redragon King 1K and reported the
advertised name as approximately `BT 5.1 Mouse`. A targeted LE and
automatic discovery observed one other address and no Redragon match.
Pairing shortcuts differ between the Standard and Lite product variants.
[M916-STD-1K manual](https://m.media-amazon.com/images/I/A19y0%2BUhgSL.pdf#page=1) ·
[M916-LIT-1K manual](https://redragon.pl/wp-content/uploads/2025/05/M916-LIT-1K-Instrukcja.pdf#page=3)

#### Quickshell MCP recovery results

`codex mcp get quickshell` already found the project configuration on
Codex CLI 0.174.0. The configured server executable was absent after
reinstalling Arch. Restored `quickshell-mcp==2.17.0` in its user-cache venv.
`pip check` and the stdio smoke test passed. The probe also passed in
both the temporary trusted project and a fresh ephemeral thread in the
actual checkout, with exactly nine allowed tools and real PanelWindow
and QML validation calls. The probe's stream limit was raised for the
larger app-server replies in the actual profile. The project's server
definition and user trust settings were unchanged. The current running
conversation does not expose the new tools.
[Restore procedure](arch-reinstall.md#restore-the-quickshell-mcp) ·
[Codex MCP guide](https://learn.chatgpt.com/docs/extend/mcp?surface=cli)
