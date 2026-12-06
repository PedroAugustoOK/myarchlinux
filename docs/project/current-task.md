# Active development round

- **Round** `straight-bar-clipboard-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `1652020f9aa6e0a0dbd4f28c7912b3603ee06cd8`
- **Work branch** `main`
- **Delivery** A searchable clipboard design preview, verification and captures.
- **Next actor and action** The owner can review the clipboard captures and try F3 in the Qt preview.
- **Authorization** The owner asked to continue the design sequence. The clipboard is the next surface in the shared OSD and clipboard reference set.

> Vamos seguir

## Plan

- Build a centered square panel with a searchable list and a text, link
  or image preview. Use a switchable single pane in compact windows.
- Give the search field initial focus and support arrow selection, Enter
  to simulate copying, and removal of sample entries.
- Open with F3 in the Qt preview and IPC in the experimental host. Keep all
  clipboard data local to the sample and publish tested captures.

## Result and review

- Added the centered clipboard with image, text and link samples and a
  case-insensitive search. Up and Down move selection from the search field.
  Copy shows sample feedback and removal applies to the in-memory list.
- Reviewed [four captures](../visual/straight-bar/clipboard/README.md).
  The compact panel alternates between history and preview. The image copies
  a project-created GPLv3 fixture, and the new icon subset retains the 27
  prior glyph outlines.
- `qmllint` passed for the standalone QML files. The five straight-bar
  Python tests passed, including 32 Qt cases for focus, selection, filtering,
  removal, preview and overlay switching. Consulted the Quickshell MCP
  for [ListView](https://doc.qt.io/qt-6.12/qml-qtquick-listview.html).
- All 24 Python tests passed across three batches, with the straight-bar
  tests rerun after the final compact scroll fix. The nested Qt suites
  reported 391 passes and the existing offscreen skip for the Island shadow.
- A private nested Hyprland test confirmed the centered 704 × 334 surface
  at (288, 193), Escape dismissal, IPC reopening and switching to Wi-Fi.
  The bar retained its 26-unit reservation.
