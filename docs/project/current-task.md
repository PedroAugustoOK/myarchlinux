# Active development round

- **Round** `bar-surfaces-density`
- **Status** Authorized; implementation pending.
- **Comparison base** `6c9c5a2`
- **Previous round** [Compact wireless delivery](https://github.com/PedroAugustoOK/myarchlinux/blob/6c9c5a2/docs/project/current-task.md).

> ficou bom, sem mudar o design the nada refaça as janelas da bar

The owner approves the wireless appearance and requests matching proportions
across the bar's windows without redesigning them. This authorizes the relevant
visual adjustment and live deployment for testing, preserving layouts, colors,
actions, themes and keyboard flows. Already compact or content-specific windows
must be assessed individually; do not force all widths to 320 px.

## Plan and acceptance

Inventory bar-invoked windows and their existing sizes and typography. Adjust
oversized controls and spacing to match the wireless density without changing
content or composition; preserve widths needed for tables, galleries, lists and
other specialized content. Check compact layouts, scrolling, focus and service
fixtures in the isolated Qt suite and private compositor where available. Review
the diff, save and verify a restorable installed snapshot, deploy reviewed files
and verify the live shell. Record physical testing, evidence and recovery. If
administrative authentication is unavailable, publish the ready checkpoint and
provide a tested installation procedure without claiming deployment.

## Checkpoint and review

The installed wireless files matched the reviewed delivery, and the owner
reported that it looked good. The bar's Volume, Monitors, Notifications and IA
panels now use 320 px wide surfaces and more compact text. Tray, resource,
appearance-gallery and recording headings or oversized text were reduced. Colors,
content, panel composition and actions remain in place. Calendar, the launcher,
central menu, clipboard, shortcuts and other already compact or specialized
surfaces were assessed without forcing their widths to 320 px.

The installed ResourcePanel differed from the repository because its selection
lifecycle refinement had not been deployed. The deployment procedure checks its
installed digest and applies only the reviewed font substitutions to the installed
file, preserving the installed selection behavior; the repository retains the
previous refinement. A byte-verified copy of all nine original affected files is
at `~/.local/state/myarchlinux/backups/bar-before-density-96pt7gj1/`.

The offscreen Qt suite `python -m unittest discover -s tests -p
 test_straight_bar_preview.py -v` passed 58 cases on Qt 6.12.1, including the
new width check and existing compact, keyboard, audio and monitor fixtures.
Four synthetic panel captures were visually reviewed in isolation. The deployment
script passed a disposable filesystem exchange and retained the originals; it
checks installed hashes before swapping. The Labwc private compositor was not
available, so runtime layer geometry, reload and physical interaction are not yet
verified. Diff review and `git diff --check` passed.

Administrative authentication is still required (`sudo -n true` failed). No live
files were changed in this round. The owner already authorized the change; the
next action is to run `sudo python3 /home/dev/myarchlinux/scripts/deploy-bar-density.py`
on the notebook, then Codex should check the live shell and record physical
feedback. The script prints the complete prior snapshot path. For recovery,
compare and preserve later work, then use the [snapshot exchange procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery)
with that snapshot directory and `names = ('straight-bar',)`; the exchange swaps
current and backup directories.

- **Status** Blocked on administrative authentication and live verification.

## Live deployment

The owner provided administrative authentication and requested direct execution.
Codex ran the reviewed deployment procedure. It created the complete previous
shell snapshot at
`/usr/local/share/myarchlinux/bar-density-backups/density-rr5v35jo/straight-bar`.
The eight directly replaced QML files match the reviewed repository source;
ResourcePanel received only the reviewed substitutions on its installed base.
The script checked the resulting file. At 20:20 local time the existing
Quickshell process logged `Reloading configuration...` followed by
`Configuration Loaded`, and its IPC targets remained responsive. No new QML
error appeared in that short log. These checks do not establish physical
readability, interaction or multi-output behavior. The startup log also contains
a pre-existing Quickshell/Qt patch-version mismatch warning from 19:44.

**Status:** Deployed; owner physical acceptance pending. **Next action:** owner
checks each bar window; Codex investigates any reported visual or interaction
issue, preserving the snapshot and later changes.
