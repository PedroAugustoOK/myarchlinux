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

## Timed preview

[timed-prototype.patch](timed-prototype.patch) is a separate experimental patch
against the same Foot 1.28.0 tag. It adds elapsed-time scroll interpolation and
a crossfade for newly printed text in the normal screen. The default duration
is 90 ms for each effect. `MYARCH_FOOT_SCROLL_MS` and `MYARCH_FOOT_TEXT_MS`
set durations from 0 to 500 ms, with 0 disabling the corresponding effect. A
trace flag, `MYARCH_FOOT_TRACE`, enables diagnostic messages. Output bursts
suspend effects temporarily so the display can catch up. The experiment keeps
PTY parsing active and stops scheduling animation frames when idle.

The alternate screen and active selections bypass the effects. High-resolution
pointer events still accumulate to a logical line before a transition. The
text effect blends complete old and new frames, so it can affect the cursor and
other changed cells. These are implementation limits, not a claim of full
compatibility or the final design. Assertions are enabled in the test build,
and the source is not built with the distribution's PGO settings.

The side-by-side user preview binary lives under
`~/.local/share/myarchlinux/foot-animated-preview/foot`, with its upstream MIT
license next to it. Its launcher entry is
`~/.local/share/applications/myarch-foot-animated-preview.desktop`; the
[desktop entry template](animated-foot.desktop.in) documents its contents. The
normal `foot.desktop` remains selected. Both preview files were new at
installation. To recover, first compare those paths against the recorded
checksums and user edits. Retire only this preview entry and directory, leaving
the Arch Foot package and personal configuration untouched.

The `tests/wayland/foot_timed_*.py` probes use a private Labwc session and
synthetic data. They require a candidate binary, an extracted Labwc root, and
in some cases a same-options unmodified baseline. The scale probe starts a
nested private Hyprland. The pointer test compiles a small virtual pointer
client using [the wlr protocol XML](../../tests/wayland/protocols/wlr-virtual-pointer-unstable-v1.xml).
The XML is MIT licensed by Josef Gajdusek, contains its copyright and license,
and matches [wlr-protocols revision b010a03](https://github.com/swaywm/wlr-protocols/blob/b010a03648b88d143236de193bddbfea0c08bc84/unstable/wlr-virtual-pointer-unstable-v1.xml),
SHA-256 `3ff6d540be0bc5228195bf072bde42117ea17945a5c2061add5d3cf97d6bb524`.
The program and its generated protocol files stay in a disposable directory.
