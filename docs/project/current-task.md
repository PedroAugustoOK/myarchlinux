# Active development round

- **Round** `straight-bar-resource-monitor-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `7df6e48bd1c0f442823dc3bc95876664afe738eb`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes the System Resource Monitor preview and [five captures](../visual/straight-bar/resources/README.md).
- **Next actor and action** On the next continuation, Codex reviews the [application and package installer sketches](../visual/straight-bar/README.md#application-and-package-installer) for a fixture-only design round.
- **Authorization** The owner asked to continue the approved design track. The preceding round identified the System Resource Monitor as the next bounded item.

> Siga

## Plan

- Adapt the owner's sharp resource monitor sketch into a centered square
  panel with CPU and GPU history, RAM, storage and network readings.
- Provide a keyboard-focused process search and sort against a read-only
  fixture catalog. Use separate compact views for metrics and processes.
- Open from a standalone preview shortcut. Verify keyboard interaction,
  numeric sorting, empty results, compact geometry and preview handoff.
- Publish captures of the wide panel and both compact views.

## Result and review

- `F7` opens the centered preview with synthetic CPU and GPU histories,
  temperature readings, RAM and storage meters, network rates, and a
  read-only process table.
- The table supports search by name or PID, keyboard selection and reversible
  sorting by Process, PID, CPU and RAM. Compact windows split metrics and
  processes into separate views, with Ctrl+Tab switching between them.
- Reviewed five software-rendered captures. The 320 × 220 overview shows
  all metric groups, and the compact process table scrolls the last selected
  row fully into view.

## Verification

- `qmllint` passed for the Resource Monitor and preview entry point.
- The straight-bar suite covers wide and compact geometry, handoff from the
  Emoji Picker, keyboard selection and scrolling, name and PID filters,
  numeric sorting, compact switching, and dismissal.
- All 24 repository Python tests and 397 nested Qt checks passed in the
  batched suite, with the existing Island shadow raster skip.
