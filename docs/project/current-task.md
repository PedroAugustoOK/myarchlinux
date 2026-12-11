# Active development round

- **Round** `capture-selector-stdin`
- **Status** Completed. Physical selection and paste remain for owner review.
- **Comparison base** `9154068218ff3f3849a45743f7efd0e9cd7ed684`
- **Previous round** [Capture recovery](https://github.com/PedroAugustoOK/myarchlinux/blob/9154068/docs/project/current-task.md).

> Ainda não funcina.
> Selecionei Texto e não apareceu a opção para copiar. Depois tente de novo e mensagem de "Uma captura já está em andamento" voltou a aparecer.

## Plan

The real Slurp process was blocked reading the open stdin pipe inherited from
Quickshell, with no selector layer. Correct non-input capture commands to use a
closed stdin. Recover the identified owned stuck process and reproduce the
actual open-pipe condition in isolated Hyprland. Verify the selector appears,
cancellation and consecutive calls release the lock, and simulated OCR copies
text. Deploy the reviewed helper with backup, verify the real session and
document physical end-to-end acceptance separately.

## Diagnosis and correction

The live OCR helper was blocked with its Slurp child in `anon_pipe_read`.
The child's stdin was an open pipe inherited through the Quickshell Process,
and no Slurp layer was present. Slurp reads optional rectangles on stdin
before creating the selector. The previous round removed the freeze picker
and killed a stuck child, but its test only observed process creation and did
not establish that a selector was displayed. That diagnosis was incomplete.

Commands with no explicit input now receive stdin from /dev/null. Tesseract
and wl-copy keep their explicit data pipes. The identified stuck Slurp child
was terminated, allowing its parent to exit and release the lock.

Seven isolated Python tests passed, including text, color, cancellation and
three sequential subprocesses whose parent stdin remains open. The private
Hyprland integration test now explicitly verifies the real Slurp layer appears
with that open stdin, then cancels it twice and checks the lock. The rest of
the integration suite passed. In the actual session, a controlled probe with
the helper stdin held open showed the real text selector, then the color
selector, then text again. Each was cancelled without copying and the lock was
free at the end. The user's clipboard was not read or modified. Actual pointer
selection and OCR text quality on the physical desktop remain unverified.

Installed helper matches the reviewed source. The prior helper is saved at
`/var/backups/myarch-hyprland/capture-stdin-y4o79n9a/capture_action.py`.
Compare later changes before recovery. Restoring the previous file can recreate
the invisible selector. The [capture guide](../visual/straight-bar/capture.md)
describes current behavior.
