# Clipboard history and universal shortcuts

[Clipboard preview in light and compact dark](refinement.png) ·
[Clear confirmation with synthetic data](confirmation.png)

The redesigned history uses the shared search field and selected-row marker.
Live refreshes preserve a selected item by ID while it remains in the filtered
list. Search folds accents, and compact windows keep the preview and copy
controls below the list. **Limpar** or **Shift+Delete** opens an explicit
choice with focus on **Manter**. **Esc** cancels the confirmation and returns
to search.

The standalone **F3** preview uses the same clear confirmation with its
sample history. Copy and removal act on the fixture, and a cleared history
has its own empty state. [Compact actions, confirmation and empty history](preview-clear.png)

The current MyArch session opens clipboard history with **Super+Ctrl+V**
or **Acionar → Área de transferência** in the central menu. The panel lists
recent text and PNG images, filters while typing, and supports arrow navigation.
The centered window prefers 768 × 500 logical pixels and fits smaller screens;
the history list scrolls when its contents exceed the available height.
Enter restores and attempts to paste the selected item. Shift+Enter and the
**Copiar** button restore it without pasting. Delete or **Remover** deletes
one item. Shift+Delete or **Limpar**, followed by the confirmation's **Limpar**,
removes all entries. Escape closes the panel.

Universal shortcuts use Super+C and Super+V. The Hyprland Lua module sends
Ctrl+Shift+C/V to known terminal window classes and Ctrl+C/V to other
applications. Super+A and Super+X send Ctrl+A and Ctrl+X. These combinations
retain their application's meaning, which can differ in a terminal.
Native shortcuts remain available. Add a terminal class in the personal
`~/.config/hypr/bindings.lua` file using its exact Hyprland class:

```lua
MyArch.terminal_classes["my-terminal-class"] = true
```

A terminal embedded in an editor has the editor's window class and may require
its native shortcut. Focused layer surfaces, XWayland, unusual keymaps and
physical key repeat still need acceptance checks. The automatic paste uses
the same universal dispatcher after closing the panel. It cannot guarantee that
the target accepted the paste. If needed, use Shift+Enter and the target's
native paste command. Foot maps Shift+Insert to the primary selection, so the
history does not use that shortcut.

## Data and privacy

Two `wl-paste --watch` listeners save text and PNG data through the
[project adapter](../../../../experiments/visual/straight-bar/clipboard_history.py)
and the Arch `cliphist` package. They run with the shell. The history uses
`$XDG_STATE_HOME/myarchlinux/clipboard/history.db`, defaulting under
`~/.local/state`. The directory is mode 0700 and the database is 0600.
It is **not encrypted**. The maximum is 500 entries, with duplicate search
across the last 500. The panel displays at most 50 matches. A resident helper
watches the history database and refreshes the in-memory list after changes;
it retains the last valid snapshot during recovery. The list can contain private
clipboard data in memory while the panel is closed. Inputs over
20 MiB are discarded. Previews and history can contain private data. Deletion
is logical and is not a promise of secure erasure from the database or disk.

The adapter rejects watcher events marked `sensitive`, `nil` or `clear`.
The [wl-clipboard manual](https://man.archlinux.org/man/wl-paste.1.en) explains
that sensitive detection depends on the source advertising a compatible hint.
A password or secret that is not marked can be recorded. This does not provide
automatic detection of confidential content. Locking coordinates concurrent
MyArch history operations. Watcher failures are retried while the shell runs.

The panel restores stored text and PNG images, not arbitrary MIME metadata.
Rich text, file-manager cut/move semantics and other image formats are not
guaranteed. If the original application exits, an item can be restored
manually from the history. Automatic reoffering of the last clipboard item is
not implemented, because replacing a newer clipboard selection or retaining
sensitive content would be harmful. Alt+Enter opening an item is not implemented.
The preview limits text to 100,000 characters; copying uses the full entry.
Preview requests begin when selection changes. Up to four recent image previews
with a combined encoded size of 8 MiB are retained by the controller while the
panel is open. The controller releases its references on close or history change;
Qt may retain its own image cache. Larger previews are loaded without this cache.

## Verification and recovery

The owner's reference document SHA-256 is recorded in the
[clipboard integration round](https://github.com/PedroAugustoOK/myarchlinux/blob/d0170e4/docs/project/current-task.md). The Qt preview retains fixture
entries outside the live session. Tests use an isolated state directory and
synthetic data. A private Hyprland test covered a text and PNG copy, sensitive
hint, selection and paste from the panel into Foot, and Ctrl+C/V versus
Ctrl+Shift+C/V dispatch. Physical keyboard and clipboard workflows require
owner acceptance.

The previous binding module is
`/var/backups/myarch-hyprland/clipboard-ou3suzm5/bindings.lua` and the previous
shell snapshot is
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-7l0blqqw/straight-bar`.
Compare and preserve later changes first. Stage and rename the old binding
module into the installed Hyprland defaults directory. Reverse the shell using
the [snapshot exchange procedure](../themes/theme-system.md#validation-and-recovery)
with `names = ('straight-bar',)`, then check the shell watcher, Hyprland
configuration errors, bindings and monitor scale. The previous snapshot uses
fixture clipboard data. This rollback does not delete the private history.
