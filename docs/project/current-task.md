# Active development round

- **Round** `straight-bar-agent-header-icons`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `fffced03946985b07adaeeb713eea58068edea53`
- **Work branch** `main`
- **Delivery** Two icon-only IA header controls, verification and updated captures.
- **Next actor and action** The owner can review the icon placement in the IA captures.
- **Authorization** The owner requested icon-only controls on the right of the existing IA header.

> esses dois botões podem ser apenas dois ícones na mesma layer que está o ícone e nome IA, mas do lado direito

## Plan

- Put the two actions on the right side of the IA title row. Preserve
  accessible names, keyboard activation and simulated feedback.
- Move the standalone example toggle below the content so the header has
  only the two requested actions on the right. Verify both window sizes
  and publish updated captures.

## Result and review

- Put play and pencil icons in the title row, aligned at the right. Play
  receives initial focus, then Tab reaches the edit icon. Both actions
  retain their accessible names and simulated destinations, with hover
  tooltips.
- Moved the example toggle into the footer. Reviewed the three updated
  [captures](../visual/straight-bar/agent/README.md), including the compact
  view with both icons and wrapped destination feedback.
- `qmllint` passed on AgentPanel. All five straight-bar Python tests and
  28 Qt cases passed. The tests cover header order, accessible names and
  keyboard activation at wide and compact sizes.
- Rebuilt the licensed Material Symbols Rounded subset with two additional
  glyphs from the pinned source. All 24 existing glyph outlines matched.
- A private nested Hyprland run showed the right-aligned 384 × 191 panel
  and verified Escape dismissal, IPC reopening and switching to Wi-Fi.
- All 24 Python tests passed across three batches. The nested Qt suites
  reported 387 passes and the existing offscreen skip for the Island shadow.
