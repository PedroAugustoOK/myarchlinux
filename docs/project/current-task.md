# Active development round

- **Round** `clipboard-image-preview-delay`
- **Comparison base** `eeb4717`
- **Status** Deployed, physical acceptance pending

> ainda tem um delay para carregar as imagens

## Plan and authorization

Remove the 500 ms polling delay from clipboard previews and investigate remaining decode and rendering costs using synthetic PNG data. Respond to the current selection immediately, handle rapid selection changes and stale results correctly, and retain a bounded in-memory cache while the panel is open if useful. Preserve clipboard storage, privacy and existing design. Test with isolated histories and private Wayland fixtures, compare installed files, back up, deploy and verify without inspecting the owner's clipboard. Record measured limits and recovery.

## Result and review

The plan was published as `b48ee43`. The old preview timer polled selection at 500 ms intervals and could wait almost a full interval before starting a helper. Requests now begin on selection or panel visibility change. A controller handles in-flight requests, discards stale replies and retains up to four images capped at 8 MiB of encoded data while the panel remains open. History updates invalidate the cache. Closing the panel drops controller and current-preview references. Qt can have a separate image cache. Storage, formats, focus and design remain unchanged.

## Verification

- The actual cliphist adapter decoded a disposable 124,396-byte PNG in a 20-run process benchmark with 84.5 ms median and 93.1 ms maximum while other work was running. This excludes display/rendering and is not an end-to-end latency measurement. Large images may take longer and do not fit the bounded cache.
- Offscreen Qt tests passed wide and compact clipboard cases, selection changes during an in-flight request, cache reuse and eviction, history invalidation and panel close. Two existing isolated clipboard history tests passed.
- A private Wayland test stored a synthetic PNG in a disposable history, opened the live surface and verified a decoded image reached the selected item. The full geometry run passed scales 1, 1.25, 1.5 and 2. No real history contents were examined or changed as part of testing.
- The installed shell matched `eeb4717`; the new controller path was unoccupied. Verified installed source after an atomic exchange, restarted the shell from Hyprland and verified the real clipboard surface opens and power remains healthy. Existing Quickshell and Qt version warning remains. A physical review with the owner's images and real click-to-render measurements remain open.

## Recovery and next action

The verified previous shell is in `~/.local/state/myarchlinux/backups/clipboard-preview-ZSu30kkQ/shell.qml`, and the complete preceding directory is retained at `/usr/local/share/myarchlinux/experiments/visual/.clipboard-preview-X5GtZHNZ/`. Compare current edits before restoring shell.qml, retire the added controller if unused and restart the shell through Hyprland. Do not delete the clipboard database. Next verify the owner's image sizes and repeated navigation at the physical seat.
