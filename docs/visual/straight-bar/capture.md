# Screenshot and screen recording

The MyArch Hyprland configuration binds Print to Omasnap and Alt+Print to
the recording control in the straight-bar runtime. These bindings and the
Quickshell files must be deployed together. The notebook's installed
runtime is `/usr/local/share/myarchlinux/experiments/visual/`.

## Use

- Press **Print**, then drag a region or select a window in Omasnap. Its
  preview/editor provides annotation and editing. Screenshots default to
  `~/Pictures/Screenshots`; `OMASNAP_SCREENSHOT_DIR` overrides that location.
- Press **Alt+Print** and choose a region or the focused monitor. System
  audio is selected by default and can be disabled in the panel. Escape
  cancels region selection. Press **Alt+Print** again while selecting or
  recording to cancel selection or finish the video. The shell reports the
  outcome. Videos go to `~/Videos/Screenrecordings` with unique names.

The controller owns a single recorder process and asks it to finish with
SIGINT, allowing the MP4 to be finalized. It does not stop unrelated
recorder processes. State and the private control socket live under
`$XDG_RUNTIME_DIR/myarchlinux`; recording continues if Quickshell reloads.
Hardware encoding is preferred with CPU fallback. Audio uses the default
system output, not the microphone. A selection crossing outputs or unusual
GPU configurations still needs hardware-specific validation.

## Dependencies and sources

On the notebook, `gpu-screen-recorder` 6.2.1-1, `slurp` 1.5.0-2,
`layer-shell-qt`, `wl-clipboard`, `grim` and `intel-media-driver` were
installed from the Arch repositories. Intel's media driver supports the
notebook's Alder Lake GPU. The built and pacman-managed Omasnap 1.27.0-3
uses the upstream [Omarchy package recipe](https://github.com/omacom/omarchy-pkgs/blob/master/pkgbuilds/omasnap/PKGBUILD)
and the [Omasnap v1.27.0 source](https://github.com/omacom/omasnap/tree/v1.27.0),
with source archive SHA-256
`9e5000be952a8204328c470f20c1309d501eb995ea04c9d1f9508ee978d58540`.
It is a locally built package, so future updates require rebuilding a
trusted recipe; it is not tracked by yay as an AUR package. Omasnap's own
license and packaged font notices are retained in the installed package.

The behavior was compared with Omarchy revision
`e828d50c00739abde15ceeb8d783971447ce324f`, especially its capture scripts,
and the [GPU Screen Recorder manual](https://man.archlinux.org/man/extra/gpu-screen-recorder/gpu-screen-recorder.1.en).
No Omarchy source was copied into this implementation.

## Verification and recovery

Automated controller tests use fake external tools to check paths, stop,
cancellation, concurrency and failures. The Qt preview tests exercise the
recording panel. A private Hyprland session verified both bindings, the
panel, the feedback surface and Omasnap's mapped selection overlay. Omasnap's
upstream CTest suite also passed in isolation.

On the live notebook, a private test video of the focused monitor was
finalized and inspected as H.264 with AAC system audio using Intel VA-API.
A second test supplied a 320×240 logical region without pointer interaction;
on the 150% display the video measured 480×360. Temporary test videos were
removed after inspection. Physical pointer selection, window selection and
annotation remain owner acceptance checks.

The project sources are in `experiments/visual/hyprland/` and
`experiments/visual/straight-bar/`. If the installed copy needs recovery,
restore those runtime files from a reviewed repository revision and reload
Hyprland and Quickshell; do not replace unrelated user configuration. If
the shell is unavailable, the installed `omasnap` command can be started
directly, and an active MyArch recording can be finalized with
`screenrecord.py toggle` from its installed straight-bar directory.

When updating a configuration watched by the running compositor, prepare a
readable root-owned temporary file in the destination directory, then rename
it over the target atomically instead of installing directly over the target.
Reload with `hyprctl reload` from the active Hyprland session and check the
screen for errors. A prior direct installation produced a transient
`Permission denied` error overlay; after the installed file was confirmed
readable, a reload cleared the overlay. A read during installation is the
likely cause, but the timing was not independently traced.
