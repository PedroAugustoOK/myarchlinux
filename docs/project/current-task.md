# Active development round

- **Round** `clipboard-image-preview-delay`
- **Comparison base** `eeb4717`
- **Status** Authorized for implementation

> ainda tem um delay para carregar as imagens

## Plan and authorization

Remove the 500 ms polling delay from clipboard previews and investigate remaining decode and rendering costs using synthetic PNG data. Respond to the current selection immediately, handle rapid selection changes and stale results correctly, and retain a bounded in-memory cache while the panel is open if useful. Preserve clipboard storage, privacy and existing design. Test with isolated histories and private Wayland fixtures, compare installed files, back up, deploy and verify without inspecting the owner's clipboard. Record measured limits and recovery.
