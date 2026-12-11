# Active development round

- **Round** `clipboard-integration`
- **Status** Partially completed and deployed. Automatic reoffering, opening items and physical acceptance remain open.
- **Comparison base** `c347bb2445e9a1e2b12e7e8cd69dc37ff7e1e32e`
- **Previous round** [Capture stdin correction](https://github.com/PedroAugustoOK/myarchlinux/blob/c347bb2/docs/project/current-task.md).

> Agora vamos implementar o copiar e colar. Deixei um documento na pasta Downloads

## Plan

Implement the requested Omarchy-inspired universal copy and paste keys and
clipboard history, using the supplied document as a behavioral reference.
Inspect the actual Hyprland API and use a privately stored history backend
with sensitive-source handling, limits and reversible controls. Integrate the
existing clipboard panel, preserve native shortcuts and personal overrides,
and expose the requested history shortcut. Test with synthetic clipboard data,
a private Wayland compositor, application and terminal targets, cancellation,
privacy, restart and failure cases. Deploy with backup and verify the live
session without reading or publishing private clipboard contents. Record
limitations and physical acceptance separately.

## Delivery and verification

Implemented universal copy, paste, cut and select-all bindings, with a
user-configurable set of terminal window classes. Super+Ctrl+V opens the
existing clipboard panel. The live panel reads a private cliphist database,
searches entries, restores text and PNG, can attempt paste, and deletes one
item or clears history after confirmation. The library preview retains fixture
data. Two wl-paste watchers start with the shell and restart after failure.
The adapter skips watcher states marked sensitive, nil or clear. Such hints are
not universally present and unmarked secrets can be saved. The database is
private on disk but unencrypted. Limits, supported MIME types and logical
deletion are documented in the [clipboard guide](../visual/straight-bar/clipboard/README.md).

The owner's document SHA-256 is
`35e3639aabb3606640a7f4a2452a81c696a6563636e2ebc834732ec4b97bdea8`.
Installed Arch packages cliphist 0.7.0 and wtype 0.4. The latter was used for
isolated virtual-keyboard testing. The history paste uses the Hyprland Lua
dispatcher instead of Shift+Insert, since Foot maps that combination to the
primary selection. No third-party source was imported.

The Python tests passed for isolated store, sensitive exclusion, deduplication,
preview, copy, removal, clear and restrictive permissions. The Qt suite passed
55 cases. In private Hyprland, text and PNG watchers stored synthetic content,
a sensitive-marked item was skipped, a PNG round-tripped, and the dispatcher
sent Ctrl+C/V to an application and Ctrl+Shift+C/V to Foot. The history panel
restored and pasted synthetic text into Foot. The test used a virtual keyboard
and IPC, not the physical seat. The full integration probe passed 68 bindings,
gaps, theme and personal precedence. An earlier Shift+Insert paste test failed
because it targeted the primary selection, and was replaced with the verified
universal dispatcher.

After deployment the live compositor reported 68 distinct bindings and no
configuration errors, monitor scale 1 and reserved area 44. Both text and PNG
watchers are running once. The clipboard panel opened and closed through IPC.
Actual clipboard contents were not inspected in the report or tests.

Remaining work: opening items with Alt+Enter and automatic reoffering after an
application closes are not implemented. Automatic reoffering needs a race and
sensitive-state design so a newer selection or secret cannot be overwritten or
reintroduced. Physical keyboard operation, copy/paste across applications,
PNG paste, XWayland, uncommon terminal classes and selection lifecycle remain
open. History data is persistent and unencrypted; sensitive hints depend on the
source. See the guide for recovery and privacy.

Backups are `/var/backups/myarch-hyprland/clipboard-ou3suzm5/bindings.lua`
and `/usr/local/share/myarchlinux/resource-backups/shortcut-window-7l0blqqw/straight-bar`.
Rollback is documented in the clipboard guide. Do not delete the user's
history when rolling back.
