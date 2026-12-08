# Active development round

- **Round** `myarch-clean-arch-initial-configuration`
- **Roadmap item** [Initial MyArch configuration plan](arch-reinstall.md#initial-myarch-configuration-plan)
- **Status** `Blocked` on physical notebook acceptance.
- **Comparison base** `8e6dc1b`
- **Work branch** `main`
- **Next actor and action** The owner confirms console availability and identifies a Bluetooth peripheral. Codex then coordinates the [local Hyprland and foreground bar check](arch-reinstall.md#try-the-myarch-hyprland-configuration), pairing, and Wi-Fi reconnect followed by a new workstation SSH login.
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
