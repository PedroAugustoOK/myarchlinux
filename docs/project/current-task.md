# Active development round

- **Round** `straight-bar-emoji-picker-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `637149a3efd14b24f5a369276e44d688c99464bd`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes the centered Emoji Picker and [five preview captures](../visual/straight-bar/emoji/README.md).
- **Next actor and action** On the next continuation, Codex can design the [System Resource Monitor](../visual/straight-bar/README.md#system-resource-monitor) with fixture data.
- **Authorization** The owner asked to continue the approved design track. The preceding round identified the Emoji Picker as the next bounded item.

> Podemos seguir.

## Plan

- Adapt the owner's emoji sketch into a square panel with a category rail,
  a search field and a responsive grid.
- Use a small local sample catalog with Portuguese names and common search
  terms. Simulate copying and keep recent choices in preview memory.
- Open from the standalone preview with a shortcut. Verify keyboard search,
  grid selection, category switching, recent items, and compact geometry.
- Publish captures of the default, search and compact states.

## Result and review

- `F6` opens the standalone preview with focus on search. Search matches
  Portuguese names and aliases across a local catalog of 76 examples.
  Category icons sit in their own rail beside the responsive grid.
- Selection supports arrows, Tab, Page Up and Page Down. Simulated copying
  adds a unique entry to the in-memory Recents category. The session clipboard
  and production host are outside the delivery.
- Reviewed the default, search, empty, recent, and 320 × 220 captures using
  Qt's offscreen software renderer with Noto Color Emoji available.

## Verification

- `qmllint` passed for the Emoji Picker and the Qt preview entry point.
- The isolated straight-bar suite passed both new wide and compact flows,
  covering launcher handoff, grid operations, category switching, search,
  duplicate-free Recents, empty results, and keyboard dismissal.
- All 24 repository Python tests and 395 nested Qt checks passed in the
  batched suite, with the existing Island shadow raster skip.
- The Material Symbols Rounded subset preserves the previous 39 codepoints
  and adds the nine documented icons from the pinned upstream font.
