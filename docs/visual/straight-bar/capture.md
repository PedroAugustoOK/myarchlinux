# Screenshot and screen recording

The MyArch Hyprland configuration binds Print to Omasnap and Alt+Print to
the recording control in the straight-bar runtime. These bindings and the
Quickshell files must be deployed together. The notebook's installed
runtime is `/usr/local/share/myarchlinux/experiments/visual/`.

## Capture and recording refinement

In the standalone preview, press **F12** or open **Acionar → Captura**.
The four actions show their destinations. Image capture, text recognition
and color selection show inert feedback. Selecting a recording audio mode
starts an illustrative recording and shows the bar indicator. Reopen
**Gravar tela** to see the status and stop the example.

The redesigned Quickshell panel reads the controller’s existing states.
It shows **Cancelar seleção** while the selector is open and
**Encerrar gravação** while recording. Both actions use the existing
controller command. Escape closes the panel and leaves the current operation
in progress. Audio selection still opens the real region selector in the
native shell.

[Capture menu, audio choices and recording state](capture-refinement.png)

## Use

Press **Super+Ctrl+C** to open the centered capture menu. It is also available
under **Acionar → Captura** in the central menu. Choose **Capturar tela** for
Omasnap or **Gravar tela** for the existing recording options.

Choose **Copiar texto** and select a rectangle. MyArch selects with Slurp,
captures to memory with Grim and recognizes text with Tesseract. The screen
is live while selecting, so moving content may change before it is captured. Successful, nonempty text is copied with
wl-copy. **Selecionar cor** opens Hyprpicker and copies the selected color in
hexadecimal. Escape cancels selection without changing the clipboard. OCR and
color selection are serialized. The menu closes before selecting. The
redesigned panels use the shared Material Symbols and keyboard-focus rows.

The default OCR languages are Portuguese and English (`por+eng`). Set
`MYARCH_OCR_LANGS` in the graphical session environment to choose installed
Tesseract languages. Use `tesseract --list-langs` to check them. OCR accuracy
depends on language, resolution and layout. A text selection that runs for
more than 120 seconds is stopped so the next capture can proceed.
The shell reports failures and successful clipboard operations without logging
recognized text. The image is held in memory during the operation.


- Press **Print**, then drag a region or select a window in Omasnap. Its
  preview/editor provides annotation and editing. Screenshots go into
  `Screenshots` under the directory reported by `xdg-user-dir PICTURES`,
  such as `~/Imagens/Screenshots`. `OMASNAP_SCREENSHOT_DIR` overrides the whole
  destination. Without a dedicated XDG Pictures directory or the optional
  `xdg-user-dirs` tool, the fallback is `~/Pictures/Screenshots`.
  [Arch manual for xdg-user-dir](https://man.archlinux.org/man/xdg-user-dir.1.en)
- Press **Alt+Print** and choose silent, system audio, system plus microphone,
  or microphone only. System audio is the default; the microphone is used only
  for the two explicitly labeled microphone choices. Then drag a region, click
  a visible window, or click an uncovered part of a display to select the
  entire display. Escape cancels selection. Press **Alt+Print** again while
  selecting or recording to cancel selection or finish the video. Videos go to
  `~/Videos/Screenrecordings` with unique names.

Window selection records the window's screen rectangle at selection time,
like Omasnap's crop. It does not follow the window if it moves and includes
anything drawn over that rectangle. Slurp uses the smallest matching rectangle
when windows overlap. Display and window discovery use Hyprland; dragging a
freeform area remains available. The selector receives window geometry without
window titles. Multi-output edges and physical pointer interaction require
owner testing.

The controller owns a single recorder process and asks it to finish with
SIGINT, allowing the MP4 to be finalized. It does not stop unrelated
recorder processes. State and the private control socket live under
`$XDG_RUNTIME_DIR/myarchlinux`; recording continues if Quickshell reloads.
A fixed neutral-white dot to the left of the clock indicates an active MyArch recording.
It appears after the recorder creates its output and disappears after it stops;
region selection does not activate it. The controller status is polled by a
persistent lightweight watcher, including after a shell reload. It does not
detect recordings started by unrelated applications.

Hardware encoding is preferred with CPU fallback. The system audio choice uses
the default output; microphone choices use the default input. Combined audio
is mixed into one track. A selection crossing outputs or unusual
GPU configurations still needs hardware-specific validation.

## Dependencies and sources

The capture menu also uses `hyprpicker`, `tesseract`, `tesseract-data-por` and `tesseract-data-eng`. On the notebook, `gpu-screen-recorder` 6.2.1-1, `slurp` 1.5.0-2,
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

## Capture menu verification and recovery

The owner's Downloads document, “Implementação de OCR e captura de cor no Arch
Linux.md”, SHA-256
`2c5e3c90f0433f1a15785443e278f931d9e62fcb6f2d9dc34d8cff373c4d6043`,
was used as behavioral reference. MyArch invokes its own code. After a live
incident where the freeze picker exited while Slurp remained waiting, text OCR
uses Slurp alone. Selection cancellation and Slurp errors both appear as
cancellation. A Hyprpicker color selection that exits without output is treated
as cancellation.

The new packages `hyprpicker` and `tesseract-data-por` were installed from
Arch Extra. The 55-case Qt suite and synthetic OCR/color tests passed. A
Portuguese text image was recognized with the installed Tesseract data.
Private Hyprland verified the menu, keyboard binding, existing shortcuts and
scales 1 through 2. Physical selection, clipboard paste, real applications and
multi-monitor or fractional-scale OCR remain to be checked.

For recovery, preserve later changes and compare the installed files. The
previous binding module is
`/var/backups/myarch-hyprland/capture-e54sp6m1/bindings.lua` and the previous
shell snapshot is
`/usr/local/share/myarchlinux/resource-backups/shortcut-window-lyzqm6rz/straight-bar`.
Stage and rename the binding backup to the installed
`hyprland/defaults/bindings.lua`, and use the
[snapshot exchange procedure](themes/theme-system.md#validation-and-recovery)
for the shell with `names = ('straight-bar',)`. Check the watcher reload,
`hyprctl configerrors`, shortcuts and monitor scale. Keep the added packages
unless their other consumers have been reviewed.

## Text capture lock recovery

The earlier OCR implementation left Slurp waiting on the open standard-input
pipe inherited from Quickshell. Slurp reads optional rectangle data until EOF,
so it never displayed its selector. Commands without input now receive a
closed standard input. Text OCR uses one selection overlay, bounds selection
to 120 seconds and releases the lock on cancellation, failure or timeout. Test coverage includes consecutive text and color requests. Private
compositor tests verified two consecutive cancellations with the real Slurp
selector. Real pointer selection and clipboard paste remain to be checked.

The previous helper is backed up at
`/var/backups/myarch-hyprland/capture-fix-e829n8yd/capture_action.py`. Compare
later changes before restoring it to the installed straight-bar directory. The
old helper can reproduce the reported lockup, so use recovery only for
diagnosis. Do not terminate unrelated Slurp or Hyprpicker processes.

## Selector stdin correction

The first recovery removed the freeze layer but did not address the Slurp stdin
wait. The installed helper now passes closed stdin to commands that do not
receive explicit input. Tesseract and wl-copy still receive their image or text
through an explicit input pipe. On the actual session, the text selector, color
selector and a second text selector each appeared with the helper's own stdin
kept open, then were cancelled without copying. The lock was available after
each sequence. Physical selection and paste remain separate acceptance checks.

The prior helper is
`/var/backups/myarch-hyprland/capture-stdin-y4o79n9a/capture_action.py`.
Restoring it can reproduce the invisible selector and is only useful for
diagnosis. Compare any later changes before restoration.

## Smart recording selection

The recording menu follows the owner's audio-options reference in Downloads.
The controller supplies visible window rectangles to Slurp and adds output
rectangles with `-o`; it closes the selector's input before waiting and keeps
cancellation and recording status under its existing private socket. The
[installed GPU Screen Recorder manual](https://man.archlinux.org/man/extra/gpu-screen-recorder/gpu-screen-recorder.1.en)
documents that Wayland window-ID capture is unavailable and supports the mixed
`default_output|default_input` source. The selector's smallest-overlapping-box
behavior was inspected in [Slurp source](https://raw.githubusercontent.com/emersion/slurp/master/main.c).

Eight isolated controller tests cover the audio arguments, geometry privacy,
legacy modes, selection EOF, cancellation and status. The private
`python tests/wayland/smart_record_selector.py --labwc-root /tmp/myarch-labwc` probe
uses a virtual pointer to verify window click, display click, freeform drag and
Escape against real Slurp. Its pinned protocol fixture is MIT licensed by Josef
Gajdusek, retains its notice, matches wlr-protocols revision `b010a03` and has
SHA-256 `3ff6d540be0bc5228195bf072bde42117ea17945a5c2061add5d3cf97d6bb524`.
A private nested Wayland shell test exercised four scales. The virtual headless
output did not expose a real KMS monitor to GPU Screen Recorder, so the real
recording attempt produced no video. No microphone or live screen was recorded
in this round. Physical video, microphone, pointer and multi-output acceptance
remain open.

The prior installed `screenrecord.py`, `ScreenRecordPanel.qml` and `shell.qml`
are saved under `~/.local/state/myarchlinux/backups/smart-record-OGvlaK4C/`.
Compare for later edits before restoring the files atomically and verifying
Quickshell reload. Do not replace the controller while recording is active.
