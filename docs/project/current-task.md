# Active development round

- **Round** `clipboard-responsiveness`
- **Comparison base** `080a1c1`
- **Status** Deployed, physical acceptance pending

> Podemos fazer algo parecido com a menu de transferênci?

## Plan and authorization

Interpret this as applying the recent resident-catalog responsiveness improvement to the clipboard history menu. Preserve the current design and private history. Maintain the last valid history snapshot and refresh it on real database changes with bounded event coalescing and automatic recovery, avoiding repeated list processes while the panel is open. Test with disposable histories and GUI fixtures, compare installed files, back up, deploy and verify the live service without inspecting or modifying private clipboard entries. Record limitations and recovery.

## Result and review

The plan was published as `b5616e0`. The history adapter offers a resident `watch` mode using a Gio directory monitor and 150 ms event coalescing. It publishes an initial snapshot and refreshes when `history.db` changes, or after an explicit completed clipboard action. The shell retains the last good snapshot on read failure and restarts the helper after an exit. Existing text and PNG watchers, storage, privacy rules, preview, copy and paste handling remain in place. The existing preview still uses a 500 ms check and remains a separate possible optimization.

## Verification

- `python -m unittest discover -s tests -p test_clipboard_history.py` passed two tests using a disposable XDG state directory and real cliphist. They cover sensitive events, deduplication, copy, delete, clear, permissions, initial watch, idle, store and delete updates, explicit refresh and clean watcher shutdown.
- The Qt wide and compact clipboard tests passed. The private Wayland geometry suite passed scales 1, 1.25, 1.5 and 2 with the system clipboard and hardware isolated. No real history entries were read or modified during verification.
- The installed shell and adapter matched the comparison base and the deployed files matched the reviewed source. Relaunched the shell from Hyprland, verified that the clipboard surface opens, and confirmed that an intentionally terminated watcher restarted. Power status stayed healthy. The watcher used approximately 31 MB RSS, including shared pages, per active clipboard surface. The snapshot may contain private text and remains in shell memory while closed. The history database was not exported or committed. The Qt build mismatch warning remains.
- End-to-end opening and typing latency were not measured. Physical copy and paste, images and live updates still need user acceptance. The update preserves the previously configured storage and its lack of encryption.

## Recovery and next action

Previous installed files are in `~/.local/state/myarchlinux/backups/clipboard-performance-h6yNyLZf/` and the previous complete directory remains at `/usr/local/share/myarchlinux/experiments/visual/.clipboard-performance-sFUKRS9i/`. Compare local edits, restore `shell.qml` and `clipboard_history.py` from the backup and restart `run_live.py` through Hyprland. Do not delete the clipboard history during recovery. Next verify real copy, paste and updates from the physical seat, then measure end-to-end latency before claiming a speedup.
