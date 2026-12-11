# Active development round

- **Round** `capture-unstick`
- **Status** Completed. Physical selection and paste remain for owner review.
- **Comparison base** `52a303464e57328d6f83d67ba111445a3d8c38ea`
- **Previous round** [Capture menu](https://github.com/PedroAugustoOK/myarchlinux/blob/52a3034/docs/project/current-task.md).

> Não dá para utilizar nenhuma opção depois de usar Texto. Aparece "Uma captura já está em andamento"

## Plan

Diagnose the actual capture process and recover the stuck operation. Reproduce
the failure with owned test processes. Ensure OCR terminates its region selector
and releases its lock if the freeze process exits, fails, or selection is
cancelled. Verify subsequent OCR and color actions, cleanup, errors, menu
routing and the real session. Deploy with backup and document remaining
physical acceptance and recovery.

## Diagnosis and result

The actual session had an OCR helper waiting on its Slurp child for more than
a minute. Its owned Hyprpicker freeze child was already defunct. This confirms
the selector remained active after the freeze process ended. It does not
establish exactly why the freeze picker exited or whether input interception
caused the incident. Only that helper's Slurp child was terminated, allowing
its parent to clean up and release the capture lock. No other process or
clipboard content was changed.

The OCR flow now uses one selection overlay, Slurp, instead of launching the
separate freeze picker first. The capture happens after selection, so moving
screen content is no longer frozen. Slurp has a 120-second limit, with cleanup
and lock release on cancellation, failure and timeout. The color picker stays
unchanged. No packages or personal configuration were removed.

Six isolated Python tests passed for cancellation, text, empty output, color,
sequential text/color requests and lock release on timeout. In a private
Hyprland session, two real Slurp selection processes were cancelled
consecutively and both helpers exited. The full compositor integration probe
passed including 63 bindings, menu, design, user overrides and tiled geometry.
A private Hyprpicker cancellation attempt did not reach a selector in that
headless environment, so it is not claimed as verified. Synthetic color tests
passed. In the live session the lock is free, no old selector remains, the
capture menu opens and closes, scale remains 1, reserved area 44 and Hyprland
reports no configuration errors. The installed helper matches the reviewed
source. Physical region selection, OCR paste and color selection remain open.

The previous helper was backed up at
`/var/backups/myarch-hyprland/capture-fix-e829n8yd/capture_action.py`.
Compare later changes before recovery. Restore by staging and renaming it over
the installed straight-bar helper. The old version can reproduce the reported
problem. See the [capture guide](../visual/straight-bar/capture.md).
