# Active development round

- **Round** `straight-bar-clipboard-minimal-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `76aeb00fc86e08974095791d3b10069390fdde15`
- **Work branch** `main`
- **Delivery** A quieter clipboard design and wide and compact comparison captures.
- **Next actor and action** The owner can review the before and after clipboard captures as the first example of the quieter visual direction.
- **Authorization** The owner requested more minimalist windows with personality and supplied a clipboard reference.

> Será que podemos fazer as janelas um pouco mais minimalista mas ainda com personalidade? Deixei uma screenshot de como o Omarchy faz

## Plan

- Use fewer filled surfaces and redundant labels in the clipboard window.
  Use a thin divider, a lavender selection indicator and direct controls.
- Preserve search, selection, preview and sample actions. Verify the wide and
  compact views, and publish the new captures with a link to the baseline.

## Result and review

- Used the owner-provided Omarchy screenshot as a local visual reference.
  The clipboard now starts with the search field and uses plain rows, a thin
  pane divider and lavender accents for focus, selection and copying.
  The standard height changed from 334 to 306 px.
- Reviewed [four captures and the baseline comparison](../visual/straight-bar/clipboard/README.md).
  The compact view retains the list and preview switch. Monospace is used
  for the sample code, while the main UI keeps IBM Plex Sans.
- `qmllint` and all five straight-bar Python tests passed. The Qt suite
  reported 32 passes, including keyboard selection, filtering, preview,
  removal and overlay switching.
- A private nested Hyprland test confirmed the centered 704 × 306 panel,
  Escape dismissal and switching to Wi-Fi. The bar retained its reservation.
- All 24 Python tests passed across separate batches. The compact Island
  module passed on retry after its initial process was interrupted. The
  nested Qt suites reported 391 passes and the existing Island shadow skip.
