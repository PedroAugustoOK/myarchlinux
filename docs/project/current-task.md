# Active development round

- **Round** `straight-bar-status-panel-keyboard-entry`
- **Roadmap item** [V32-04 runtime host and input focus](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Next actor and action** Codex publishes the next bounded visual round for V23-05, measuring the wide Dashboard composition against the pinned reference.
- **Comparison base** `f01a5496afb57a5cc7f61a68f74b304cd4aabaa4`
- **Work branch** `main`
- **Delivery** `3ed3b3d07618559ecf5d5a9bdb328d58fffa3c7a` on `origin/main`.
- **Authorization** Continued integration of the keyboard-focused experimental host in a private compositor.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Add one configuration-lifetime IPC command to toggle the existing
   Wi-Fi, Bluetooth, Volume, Monitors, IA and tray surfaces. Reuse the
   single-active-surface behavior and give IPC-opened panels keyboard
   focus until dismissal. Retain pointer focus behavior for clicks.
2. Verify that invoking the command does not require a click, Escape
   returns input to the previous Qt client, and panel and launcher
   switching keeps only one overlay open. Check all accepted names, an
   unknown name, and the unchanged bar reservation in private Hyprland.
3. Record the command and confirmed behavior. This round leaves the
   choice of desktop shortcuts and live compositor configuration outside
   the experimental implementation.

## Last completed round

The launcher output recovery regression probe was published in `46dd94d`
and reviewed in `f01a549`.

## Result

The [keyboard entry audit](../audits/2026-12-04-straight-bar-wayland-host.md#keyboard-entry-for-status-panels)
records command syntax, all panel names, launcher and panel switching,
pointer and IPC focus policies, and the return of keyboard input after
Escape. The three private runs, the output recovery probe and 23
straight-bar Qt checks passed.

## Review

Compared the published delivery with `f01a549`. Both entry paths share
panel switching and reject unknown names before changing overlay state.
The keyboard policy is selected before mapping, and the existing pointer
path retains on-demand focus. The IPC target is registered at configuration
lifetime and routes through the bar delegate for the current output.
Verified the private Qt client's before and after text markers and the
Wayland keyboard interactivity for both paths. `git diff --check` passed.
