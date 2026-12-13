# Current task — Smart recording selection and audio options

- **Round** `smart-screen-recording`
- **Status** Deployed; physical review pending
- **Comparison base** `627abd4` on `main`
- **Plan checkpoint** `6da633c`
- **Next actor** Owner

## Owner instruction and authorization

> observe a print que deixei em Downloads, ao selecionar a gravação de tela ele da essas opções, vamos fazer algo parecido com o MyArch. Além disso precisamos implementar a função de selecionar janela ou tela assim como as prints inteligentes fazem

The owner-provided screenshot shows a keyboard-oriented recording menu with
multiple audio choices. Add distinct silent, system audio, microphone, and
combined system-plus-microphone choices using the existing MyArch visual style;
retain system audio as the default and make microphone use explicit. After
choosing audio, offer one smart selector for dragging a region or clicking a
visible window or display. Use installed Hyprland, Slurp and GPU Screen
Recorder; keep the existing recording controller, cancellation, status and
recovery behavior. On Wayland the installed recorder cannot capture a window
ID directly, so window selection records its selected screen rectangle and
does not follow a moved or occluded window. Verify selection behavior and
audio arguments with isolated fixtures and a private Wayland compositor;
validate compact layout, keyboard navigation, cancellation and clean EOF.
Publish the plan before implementation and retain reversible runtime backups.

The [previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/627abd4/docs/project/current-task.md)
records the current capture interface and neutral activity indicators.

## Result and verification

Deployed a four-choice keyboard-focused recording audio menu: silent, system,
system plus microphone, and microphone only. System audio remains the default.
After selecting an option the controller obtains visible Hyprland window
rectangles and supplies them without titles to Slurp, which also supplies
output rectangles and allows freeform dragging. A selected window is a fixed
screen crop, not an isolated or following window. Existing monitor and region
controller modes remain available; cancellation and recording status remain
under the existing private socket. The new menu and helper are described in
the [capture guide](../visual/straight-bar/capture.md#smart-recording-selection).

Eight fake-tool controller tests passed for geometry filtering, all four audio
arguments, selector EOF, cancellation, recording status, stop and legacy
behavior. Three focused Qt scenarios passed for capture, recording audio and
activity indicators, including a compact scrolling recording menu. Synthetic
Qt screenshots were inspected. A private Labwc probe using real Slurp and a
virtual pointer selected a window, a display and a dragged rectangle, and
cancelled with Escape. Its initial Escape delivery timed out; retrying virtual
keyboard delivery resolved the test, which then passed. A private nested
Wayland shell test passed at scales 1, 1.25, 1.5 and 2 and on a rotated second
output. The full straight-bar Qt suite had 66 passes and the previously
recorded unrelated Wi-Fi fixture failure (actual 285, expected 227).

An attempt to encode a synthetic region on a private headless Labwc output
produced no file because GPU Screen Recorder could not find that virtual
output as a KMS monitor; no physical display or microphone was recorded.
Real capture, microphone mixing and pointer interaction remain unverified.
The installed runtime files match the reviewed sources, the existing shell
reloaded successfully, the recording status IPC reported idle, and a read-only
real Hyprland geometry check found eligible windows without printing titles.
Prior runtime files are backed up at
`~/.local/state/myarchlinux/backups/smart-record-OGvlaK4C/`; recovery is in the
capture guide. Next the owner should test selection and recording on the real
display, including the desired audio source.
