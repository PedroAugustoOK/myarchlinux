# Active development round

- **Round** `minimal-bar-hover`
- **Status** Authorized; implementation pending.
- **Comparison base** `5d17f999c0b206ea52dd46d9b529969fd50284ef`
- **Previous round** [Themed hover hints](https://github.com/PedroAugustoOK/myarchlinux/blob/5d17f99/docs/project/current-task.md).

> tente deixar mais minimalista, somente a % do voulme ou nome da rede. Além disso tire essas mesmas prévias dos workspaces

The owner requests concise Wi-Fi and volume hints and removal of workspace hover
previews. Preserve the other bar icons, workspace states and navigation, richer
accessible descriptions and disconnected or unavailable fallbacks. Do not
persist or publish real network names or window titles.

## Plan and acceptance

Display the connected network name in the Wi-Fi hint when known and only the
numeric volume percentage when an output reading is available. Preserve honest
fallbacks when a name or level is unavailable and keep remaining hints. Remove
workspace hover surfaces and their now-obsolete test hooks without changing
click, wheel or keyboard behavior. Verify synthetic status updates, plain-text
handling and workspace interactions, inspect a fixture preview, back up the
installed files, deploy directly and verify reload and IPC. Record recovery and
physical acceptance separately.

## Delivery and verification

Wi-Fi hints show the connected network name when the existing NetworkManager
model supplies it; volume hints show only the rounded output percentage when a
valid output value exists, including when muted. Disconnected, unavailable and
unknown conditions retain descriptive fallbacks. Other icon hints and richer
accessible descriptions remain unchanged. The network name is displayed as
plain text, not stored or logged by the feature. Quickshell 0.3.2 documents
[device networks](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/NetworkDevice/)
as available or connected networks, and [Network](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/Network/)
provides `name` and `connected`; runtime availability is still handled with a
fallback.

Removed the workspace hover handler, title model and non-interactive preview
surface. Workspace state, click, keyboard and wheel controls remain. The private
Wayland geometry and configuration probes no longer reference the deleted
surface; their old hover checks were replaced by a namespace-absence assertion,
without claiming physical-hover coverage. The [workspace guide](../visual/straight-bar/workspaces.md)
links to the prior recorded evidence.

`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed 60 Qt cases in offscreen software rendering, including name and percentage
hints, fallbacks, plain-text rendering, hover behavior and workspace controls.
`python -m py_compile tests/wayland/myarch_hyprland_config.py
 tests/wayland/straight_bar_scale_geometry.py` passed. The private compositor
probes were not rerun because the Labwc prerequisite was unavailable.

The pre-change installed `TopBar.qml` and `shell.qml` matched the comparison base
and were byte-copied to
`~/.local/state/myarchlinux/backups/minimal-bar-hover-before-CXK60zsm/`.
Codex also preserved a complete shell snapshot at
`/usr/local/share/myarchlinux/minimal-hover-12qbwm2j/straight-bar` and atomically
exchanged the reviewed shell. Installed files matched the reviewed source and
Quickshell logged configuration loaded at 21:40; panel, audio and launcher IPC
remained available. The native notification backend was disabled. Actual
network-name presentation, hovering and physical interaction remain to be
checked by the owner.

To recover, compare the current shell against the snapshot and preserve any
later changes. Follow the [snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with `backup` set to `/usr/local/share/myarchlinux/minimal-hover-12qbwm2j` and
`names = ('straight-bar',)`. The exchange swaps the snapshot and current shell;
verify the bar and IPC afterward.

The first complete-suite process exited with code 143 before a summary; the
cause was not established. A subsequent `python -m unittest discover -s tests
-v` ran 84 tests in 118.850 s with three failures, two errors and three skips.
It reproduced the documented missing `magick`, Island compact-focus and
notification geometry failures; the straight-bar suite passed all 60 cases.
`git diff --check` passed.

**Review:** The requested minimal strings and removal of the workspace preview
are covered by fixtures and source review. Real adapter values, compositor hover
and pointer behavior were not physically tested.

**Status:** Deployed; owner visual review pending. **Next action:** the owner
hovers Wi-Fi, volume and workspaces to verify the live presentation; Codex
investigates any discrepancy without recording the network name.
