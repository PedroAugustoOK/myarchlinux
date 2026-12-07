# Active development round

- **Round** `straight-bar-arch-menu-launcher-pilot`
- **Roadmap item** [Isolated Quickshell runtime pilots](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `b8235f030c55733ff9ce44fce7bfab05559cb630`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes the experimental host handoff and [private Wayland evidence](../audits/2026-12-04-straight-bar-wayland-host.md#arch-menu-to-launcher-handoff).
- **Authorization** The owner accepted the proposed first integration milestone. This authorizes the menu and launcher pilot in private Hyprland, using a disposable desktop-entry catalog.
- **Next actor and action** On the next continuation, Codex prepares the reversible Omarchy pilot and checks the desktop prerequisites before launching anything there.

> Vamos fazer isso

## Plan

- Mount the centered Arch menu in the experimental Quickshell host. Open it
  from the Arch mark or host IPC. Offer routes backed by that host.
- Reuse the launcher surface and its existing disposable desktop-entry
  profile. Verify the menu-to-search handoff, safe sample activation,
  submenu Escape and restoration to the previously focused client.
- Verify the standalone preview and the existing host output recovery.
  Record how to reproduce the test. Keep the pilot in a private compositor.

## Result and review

- The Arch mark and `panel toggle archMenu` open the centered menu in
  Quickshell. **Aplicativos** moves keyboard input to the existing launcher
  search. The host menu lists the routes available in the native pilot.
- The private run clicked the Arch mark, exercised submenu Escape and root
  dismissal, and opened a filtered desktop entry under the disposable
  profile. A Kitty terminal received input again after dismissing the menu,
  activating the sample entry, and dismissing the launcher with Escape.

## Verification

- `qmllint` passed on the shared menu and `git diff --check` passed.
- Five targeted Python tests and 40 nested Qt checks passed. The wide and
  compact Qt cases exercise the same menu when some targets are unavailable.
- The private output-recovery probe passed with the menu and launcher before
  and after removal of the first output. The nested runtime also verified
  click, focus handoff, activation, and terminal input recovery.
