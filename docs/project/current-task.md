# Active development round

- **Round** `bar-status-tooltips`
- **Status** Authorized; implementation pending.
- **Comparison base** `56569b1b859e49dc2f71712f0f4500528f744bd6`
- **Previous round** [Clock and launcher feedback](https://github.com/PedroAugustoOK/myarchlinux/blob/56569b1/docs/project/current-task.md).

> observe na última print que eu tirei que ao passar o mouse em cima dis ícones ele mostra um informação breve.
> Refina essa janela, atualemtne não segue nosso design. Além disso ele precisa aparecer em baixo da bar.

The owner authorizes refinement and live deployment of the status icon hover
hints. The latest screenshot shows the Qt default light tooltip over the bar.
It can contain private screen data and will not be published.

## Plan and acceptance

Replace the default bar status tooltips with a small project-themed surface
below the bar, following the active theme and frame geometry. Keep the existing
status descriptions, hover delay and accessible names; avoid stealing focus or
intercepting input. Keep the surface within the current output at narrow widths
and hide it when the pointer leaves or a panel is open. Test hover transitions,
text updates, placement and fixture rendering, then save verified installed
originals, deploy directly and verify reload. Record physical and compositor
limitations and recovery.

## Delivery and verification

Replaced the tray and status icon default Qt tooltips with a shared themed
`StatusTooltip` surface. It uses the current frame, accent border and font,
positions eight logical pixels below the bar and clamps horizontally to the
output. Existing status descriptions and a 600 ms delay are retained. The
layer does not take keyboard focus or pointer input; it hides on pointer leave
and while a bar panel is open. The standalone preview uses the same component.
The owner's screenshot was inspected privately and not published.

`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed 60 Qt cases with offscreen software rendering. The new test checks
hover delay, changing icons, dynamic status text, unchanged keyboard focus,
320 px clamping, panel-open hiding and pointer exit. A synthetic preview image
was visually inspected below the bar. The first independent capture attempt did
not reproduce hover in its temporary harness; the repository hover test passed,
and the design capture used an explicitly assigned synthetic hovered item.
A separate isolated headless Cage attempt loaded the configuration but could
not initialize Quickshell layer-shell integration, and the capture was black;
it does not validate placement in a compositor.

Before deployment the two installed QML files matched the comparison base;
their byte-verified copies are in
`~/.local/state/myarchlinux/backups/status-tooltip-before-lfJSbwhW/`. Codex
installed `StatusTooltip.qml`, `TopBar.qml` and `shell.qml` directly. All three
installed files matched the reviewed source. The live Quickshell process logged
configuration loaded at 21:30 and its IPC targets remained available; the bar
layer remained at y=10, height 34. The actual hint was not open during the
read-only layer check, so physical hover and output-edge behavior remain open.
The native notification backend was disabled in this session.
[Recovery](../visual/straight-bar/status-icons.md#hover-hints).

The first full-suite process ended with signal-derived exit 143 before a test
summary; its cause was not established. A repeat of
`python -m unittest discover -s tests -v` ran 84 tests in 118.962 s with three
failures, two errors and three skips. It reproduced the previously recorded
missing `magick`, Island compact-focus and notification geometry failures; the
straight-bar suite passed all 60 cases. `git diff --check` passed.

**Review:** The design, delay, dynamic text and preview bounds meet the fixture
scope. Actual compositor placement, physical pointer interaction and edge
behavior have not been established by the isolated Cage attempt or the live
read-only layer check.

**Status:** Deployed; physical review pending. **Next action:** the owner hovers
bar status icons and checks the position and theme, including near the edge;
Codex investigates any observed discrepancy.
