# Active development round

- **Round** `straight-bar-hyprland-monitor-observation`
- **Roadmap item** [Arch Linux environment and integration](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex publishes a bounded plan to verify and correct the Wi-Fi panel's unavailable state when its opt-in backend fails to load.
- **Comparison base** `777af4c534e99aefd3aced0b82f0629f73a5bd25`
- **Work branch** `main`
- **Delivery** `b85c687cdf4874189da6dfb6a6e25ce99a334670` on `origin/main`.
- **Authorization** Continued experimental panel integration with private, reversible verification.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Use the existing Quickshell Hyprland monitor model with
   `MYARCH_MONITORS=hyprland` in the experimental host. Display each active
   output's connector, current pixel dimensions, scale and focus. Keep the
   synthetic Monitors panel and its draft controls as the default.
2. Show a read-only list with an empty state. Leave monitor settings and
   brightness control to a separate round. Verify the regular preview,
   read-only rendering, compact scrolling and updates to the list.
3. Compare with `hyprctl -j monitors` in the
   [private two-output setup](../audits/2026-12-04-straight-bar-wayland-host.md#two-virtual-outputs-and-fullscreen)
   during output add, focus change and output removal. Keep physical
   devices and the active desktop session outside this test.

## Last completed round

The launcher IPC lifetime fix was published in `d2b2e33` and reviewed
in `777af4c`.

## Result

The opt-in [Hyprland Monitors pilot](../audits/2026-12-04-straight-bar-wayland-host.md#read-only-hyprland-monitors-pilot)
matched the private compositor during output add, focus transfer and output
removal. The default preview keeps the synthetic monitor editor. The 23-check
offscreen straight-bar suite passed, including compact keyboard scrolling.

## Review

Compared `b85c687` with `777af4c`. The experimental host reads four monitor
properties and compares the result with Hyprland's focused monitor. No
compositor dispatch is introduced by the Monitors pilot. The fixture path
retains its keyboard-reachable editor and per-display drafts. The separate
read-only list passed key scrolling, scale formatting and empty-state checks.
The private comparison included four snapshots while the panel stayed open.

`python -m unittest discover -s tests -v` passed 23 Python tests with 165
differential Qt passes and one software-shadow skip, 148 integrated preview
passes, and 22 compact passes. The 23 straight-bar Qt checks ran separately.
`git diff --check` passed.
