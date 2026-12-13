> Historical study. The owner rejected the terminal appearance and animation work; the preview and implementation were removed. See the [current baseline](../project/terminal.md).

# Foot renderer animation study

## Scope and provenance

The owner chose animation for as much command output as possible and smooth
scrolling for both new output and navigation through history. The owner agreed
to studying a Foot modification. The installed package is Arch `foot`
`1.28.0-2`. The [upstream 1.28.0 tag](https://codeberg.org/dnkl/foot/src/tag/1.28.0)
resolves to commit `ab33c9a19d626f8d0ac0bd1adfdba21946ada948`. Foot is MIT
licensed, with its copyright and license in the upstream `LICENSE` file. No
upstream source was copied into the repository or installed.

Downloaded the tag archive into a temporary directory, SHA-256
`4296be402b5684d049534598e69db92b918f92beac9dab76b585207045f0b037`.
Compared the inspected unmodified source files with a separate shallow clone
of the tag. The archive and clone share the checked contents. `render.c` and
`commands.c` were also instrumented locally for the runtime probe below.

## Findings from source

- The [terminal grid](https://codeberg.org/dnkl/foot/src/commit/ab33c9a19d626f8d0ac0bd1adfdba21946ada948/terminal.c#L3065)
  changes its logical rows and records damage for scrolling caused by output.
  It also adjusts selection and sixel images. Reverse scroll has a separate path.
- [History navigation](https://codeberg.org/dnkl/foot/src/commit/ab33c9a19d626f8d0ac0bd1adfdba21946ada948/commands.c#L14)
  moves the view in whole rows and records damage. The
  [pointer code](https://codeberg.org/dnkl/foot/src/commit/ab33c9a19d626f8d0ac0bd1adfdba21946ada948/input.c#L3379)
  accumulates high-resolution input into row-sized movements.
- The [renderer](https://codeberg.org/dnkl/foot/src/commit/ab33c9a19d626f8d0ac0bd1adfdba21946ada948/render.c#L1319)
  applies scroll damage with shared-memory operations or `memmove`, then paints
  damaged cells. It submits the image to Wayland using frame callbacks in
  `grid_render` and `frame_callback`. These are logical and rendering paths,
  not evidence that animated scrolling already exists.
- VT output contains cursor movement, regions, terminal modes and synchronized
  updates as well as printable text. A blanket typewriter filter would change
  timing and potentially terminal control semantics. A render-only animation
  is a candidate for preserving the application's input/output stream.

## Isolated verification

Meson and tllist were extracted to a temporary directory from Arch packages
whose SHA-256 values matched the local pacman database. Built the tagged Foot
with local GCC, Meson and Ninja without installation, using IME and grapheme
clustering, assertions, no PGO, no utmp helper, and disabled documentation and
terminfo installation. `meson test` passed the one upstream configuration
suite. This is not the Arch package's complete build configuration or a broad
compatibility test.

Added two temporary diagnostic log statements to the build only. A private
headless Labwc session ran synthetic numbered output and used a virtual keyboard
for Shift+Page Up. The probe recorded 36 calls to the render-scroll path and
one scrollback-up request. No personal terminal content was inspected, and the
installed `/usr/bin/foot` was not changed. This validates the paths were reached,
not an animation or its performance.

## Isolated prototype

A [temporary one-frame scroll patch](https://github.com/PedroAugustoOK/myarchlinux/blob/0e85b7f/experiments/foot-animation/README.md)
was built against the same tagged source. It produces one intermediate frame
for a one-line full-height scroll in the normal screen, for both history and
incoming output, followed by a full repaint. A private probe reached 28 output
frames and one history frame, and the upstream configuration test passed. The
reusable private Wayland probes and original MIT notice are kept with the
experiment. The installed Foot remains unchanged.

An initial final screenshot comparison against the system Foot sometimes
differed by 2,553 RGB bytes. Saved synthetic captures showed that the baseline
window had not scrolled while the prototype had, indicating the virtual key
was missed in the baseline run. The revised test checks the scrollback indicator
before comparison. Five consecutive runs then matched all 2,764,800 RGB bytes.
This resolves the observed comparison setup issue, not every possible rendering
defect. The prototype has not been validated visually at the physical seat and
its intermediate frame has not been compared against a pixel-accurate expected
result. It animates neither text that appears without
scrolling nor all scroll cases. It is not suitable for deployment.

## Candidate design and remaining work

Maintain the terminal grid and PTY parsing in real time. Introduce per-window
animation state between the completed logical frame and Wayland presentation.
Use a bounded pixel offset and compositor frame callbacks to interpolate the
visible movement for `DAMAGE_SCROLL` and `DAMAGE_SCROLL_IN_VIEW`, and their
reverse counterparts. Coalesce rapid changes and catch up immediately when
frames fall behind. Respect scroll regions and preserve text and selection
semantics. For text that appears without scrolling, investigate short-lived
per-row or per-cell visual transitions separately; test full-screen programs
and synchronized updates before applying this to all possible output.

The design requires experiments around dirty regions, shared-buffer lifetime,
multithreaded rendering, partial scrolling regions, high-DPI scales, resizing,
sixel, mouse hit testing, selection, IME, cursor and the alternate screen.
Animations must stop scheduling frames when idle. Measure frame time, input
latency, memory and battery/CPU under sustained output and interactive programs.
Provide configuration and a fast recovery path before any production deployment.
The one-frame experiment demonstrates a possible insertion point and needs
frame-by-frame verification, actual timed interpolation and broader compatibility
tests. The proposed mechanism is
not benchmarked. Then evaluate how to package and update the modified Foot
alongside Arch.


## Timed preview follow-up

The [timed prototype](https://github.com/PedroAugustoOK/myarchlinux/blob/0e85b7f/experiments/foot-animation/README.md#timed-preview)
adds elapsed-time scroll frames and a whole-frame text crossfade. It is installed
as a separate user preview, not as the Arch Foot package. The standard terminal
selection remains unchanged. It temporarily stops transitions for rapid bursts,
keeps the alternate screen and active selection unanimated, and still quantizes
touchpad input to whole rows. It does not cover all requested cases.

Against an unmodified Foot built from the same source with identical non-PGO
options, three alternating trials each used 400 synthetic lines at 3 ms
intervals in a private headless compositor. CPU time including the child was
362–395 ms for the baseline and 386–394 ms for the optimized preview. Wall
time was 1,900–1,924 ms and 1,910–1,917 ms respectively. These are narrow tests,
not battery or input-latency measurements. Before burst suppression, three
preview trials used 678–689 ms CPU, compared with 364–379 ms baseline. A
repeat using the checked-in benchmark measured 362–378 ms baseline and
390–407 ms preview.

A separate 500 ms test observed distinct intermediate and final screenshots
for text and scroll. A private nested Hyprland kept the preview running while
scales changed through 1, 1.25, 1.5 and 2. A virtual mouse selected synthetic
text and drove a history scroll. Synthetic Neovim edit/save, Unicode/control
output, alternate screens, scroll regions, sustained output and a sixel request
completed. These are smoke checks, not comprehensive validation of pixel
accuracy, IME, physical touchpad, long sessions or power use. The preview's
final-frame test matched the same-options baseline in one run.
