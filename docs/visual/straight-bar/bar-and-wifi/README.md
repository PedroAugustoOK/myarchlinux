# Bar and Wi-Fi redesign pass

[Bar focus and compact panel state](bar-states.png) ·
[Wi-Fi overview and guest sign-in](wifi-states.png)

The 34 px bar keeps the workspace group, clock and status group on a single
line. The clock stays centered while space permits. A quiet tint follows
pointer hover. Keyboard focus has an outline. An open panel has a tinted
control and a lower marker, while the current workspace keeps its animated
underline. The Arch button is in the keyboard path alongside the clock,
workspace and status controls. The Wi-Fi status follows the fixture
connection, including its signal and guest-login marker.

Wi-Fi uses the launcher’s 44 px two-line row and 40 px compact row for the
current connection and nearby networks. The current connection has a leading
marker and stronger text. The focus outline remains visible as a separate
state. Guest login focuses the portal button when available, including after
connecting to the demo guest network. The radio header and footer controls
keep their previous positions in the layout. See the
[wireless action inventory](../wireless/README.md#redesigned-wi-fi-window) for
scan, passwords, hidden and institutional networks, details and saved profiles.

## Reproduce

Run `./experiments/visual/straight-bar/run.sh` from the repository root and
review at viewport widths of 1100 and 320 logical px. Press `Tab` to move
focus, `Enter` to open the focused control and `Esc` to return to the bar.
Open Wi-Fi, choose **Visitantes Demo**, then connect to see the portal state.
Use the [theme review command](../../../design/themes.md#preview-and-review)
with copies of the Oráculo variant directories to reproduce the source
captures. The image sheets assemble these synthetic, offscreen Qt renders
in light and dark. The two wide bar rows show keyboard focus on Wi-Fi.
The compact bars show the open Wi-Fi panel and guest-login marker. The
lower Wi-Fi captures show the 304 px panel in the compact viewport.

The comparison base is `00e1d1fddce674528d1214a51fffcde4b94cd840`. The
[earlier compact renders](../wireless/wifi-mono-compact.png) and
[wireless redesign](../wireless/wifi-redesign-overview.png) preserve the
previous visual treatment. The current round and checks are recorded in
the [published handoff](../../../project/current-task.md).

## Notebook rollout

The installed bar, launcher and Wi-Fi use IBM Plex Mono with a Sans fallback.
The installed shell uses the real desktop catalog and NetworkManager adapter.
The [rollout record](../../../project/current-task.md) lists the checks,
backup, and pending physical acceptance.
