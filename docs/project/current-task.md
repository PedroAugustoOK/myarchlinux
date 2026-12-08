# Active development round

- **Round** `myarch-clean-arch-first-inventory`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Blocked` on publication. The local inventory and review are complete.
- **Comparison base** `b30fe41c7a87b83ff43aa2fa293e235f4f367457`
- **Work branch** `main`
- **Next actor and action** The owner restores GitHub write authentication for
  this checkout. Codex then pushes local `main` without force, verifies the
  remote SHA, and prepares the DNS transition for explicit approval and
  execution from a local administrator terminal.
- **Authorization** The owner confirmed the fresh Arch checkout and asked to start building MyArchLinux. The [reinstall handoff](arch-reinstall.md#recover-and-resume-after-the-first-boot) sets a read-only inventory as the first round.

> estamos no arch puro minimal com o repositório clonado. Nosso objetivo é começar a construir o MyArchLinux aqui.
> Instalei o Hyprland e suas dependências inicias além do quickshell.

## Plan

- Confirm the published recovery point and compare the fresh install with the accepted system baseline.
- Check resolver readiness and pilot dependencies without modifying network, services or desktop settings.
- Run the isolated straight-bar preview suite if the Qt runner is available. Check the live entry point from the current session and record any prerequisite for local Hyprland validation.
- Publish sanitized observations, verification and the next bounded action. The round is complete when the current baseline and any remaining prerequisites are recorded.

## Result and review

- Arch boots the stock kernel. Hyprland 0.57.2, Quickshell 0.3.2, and
  Qt 6.12.1 are installed. The live launcher's PyGObject/GioUnix dependency
  imported successfully. The optional `brightnessctl` tool is absent.
- NetworkManager and SSH are active and enabled. NetworkManager reports
  full connectivity, `wpa_supplicant` is active, and the system resolver
  resolved a public hostname. `systemd-resolved` ships in the installed
  `systemd` package and is inactive and disabled. `/etc/resolv.conf` is
  a regular file. `bash tools/configure_resolved.sh --check` passed.
  See the [DNS procedure and rollback](notebook-dns.md).
- BlueZ is installed and its service is active. PipeWire, WirePlumber and
  the ALSA and PulseAudio compatibility packages are installed. PipeWire
  user sockets are active, with the PipeWire and WirePlumber services idle
  at inspection. Pairing, playback, and capture remain to be verified.
- `python -m unittest discover -s tests -p 'test_straight_bar_*.py' -v`
  passed all 10 unittest entries. The offscreen Qt suite reported 40
  passes, with zero failures or skips. The private notification check
  also passed.
- `./experiments/visual/straight-bar/run_live.py --check` stopped at
  the local Hyprland session requirement, as expected over this SSH
  connection. The [foreground pilot](../visual/straight-bar/runtime-pilots.md#start-the-local-runtime-pilot)
  remains available for a terminal inside Hyprland.
- Review confirmed the observations against the
  [accepted baseline](../decisions/0004-system-baseline.md).
  This round used read-only system checks and isolated tests. The DNS
  transition requires separate approval and a locally available recovery path.
- The owner requested a 15-action plan before configuration. The
  [initial configuration plan](arch-reinstall.md#initial-myarch-configuration-plan)
  records the sequence and acceptance criteria for later rounds.

## Publication

The recovery tag `pre-arch-reinstall-2026-12-08` resolves to `f301671`
on GitHub. The last confirmed remote `main` is the comparison base above.
The plan is in local commit `fc89b41`, and its child commit records this
inventory. HTTPS push could not obtain GitHub credentials. After
authentication is restored, verify that the remote has not advanced,
push the local commits in order, and confirm the remote tip.
