# Experimental Foot scrolling frame

This patch is an isolated proof of concept for Foot 1.28.0 at upstream commit
`ab33c9a19d626f8d0ac0bd1adfdba21946ada948`. The upstream MIT license and
copyright notice are retained in [LICENSE.foot](LICENSE.foot). The patch adds
MyArch's experimental code and temporary diagnostic messages to `render.c` and
`commands.c`. The [source study](../../docs/audits/foot-renderer-animation-study.md)
records the source provenance and test environment.

The experiment inserts one halfway frame before the final frame for a one-line,
full-height scroll in the normal screen when there is no selection. It covers
both incoming output and history view damage. It schedules a full repaint
and does not intentionally delay the PTY stream. Multi-line bursts, partial
scroll regions, alternate screens and text that does not scroll do not receive
the effect. A single intermediate frame is a proof of concept, not an adjustable
animation. It allocates and copies a screen-sized buffer and forces a repaint.
No performance or power claims follow from this experiment.

The patch has not been reviewed for production. It does not address rapid
updates, accessibility, IME, all selection and sixel cases, frame timing,
resize or multi-output correctness. The final-frame test covers one synthetic case only. Earlier comparisons
sometimes captured different scroll positions after a virtual key failed to
reach the first window. The revised test waits for the scrollback indicator
before comparing and still fails on any pixel difference. Never apply it to the installed system Foot as part of these tests.

For an isolated clone of the exact upstream tag, inspect the patch and its MIT
license. Run `patch --dry-run -p1 < path/to/scroll-prototype.patch`, then apply
it inside the disposable clone and compile using the upstream build system.
The tests require an independently extracted Labwc root, a DRM render node,
`wtype`, `grim` and `ffmpeg`. Point `tests/wayland/foot_animation_probe.py` and
`tests/wayland/foot_animation_final_frame.py` at the disposable binary and
compositor using their `--help` arguments. They create a private runtime and
use synthetic output. Do not run the probe against an ordinary live desktop.
