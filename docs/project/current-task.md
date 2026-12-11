# Active development round

- **Round** `capture-center`
- **Status** Completed. Physical selection and paste remain for owner review.
- **Comparison base** `832068f9f85e01bac9b7ea18e27661f34b919980`
- **Previous round** [Clock selection](https://github.com/PedroAugustoOK/myarchlinux/blob/832068f/docs/project/current-task.md).

> Agora vamos fazer o menu de capatura, ele deve aparecer no centro da tela assim como o menu central, sua bind será (Super + Ctrl + C).
> Ele deve seguir a mesma linha de design do menu central.
>
> Ele deve ter uma opção selecionar a cor do um determinado e ponto e copiar o texto de uma determinada área.
>
> Deixei um documento de como Omarchy faz na pasta de Downloads.

## Plan

Build a centered keyboard-accessible capture menu matching the central menu,
with screenshot, recording, text OCR and color selection. Preserve current Print
and Alt+Print actions. Implement private in-memory OCR and owned selection
processes with cancellation and user-visible error handling, based on the
owner's document without copying Omarchy code. Install missing minimal Arch
dependencies if needed. Test with synthetic data, private Wayland and Qt, then
deploy with backups, verify the live shortcut and UI, and document physical
selection and OCR acceptance limitations.

## Delivery and verification

Super+Ctrl+C opens the centered capture menu. It reuses the central menu
component and offers screenshot, recording, text OCR and hex color. The menu
is also reachable through Acionar. Print and Alt+Print remain available.
OCR uses a private in-memory screenshot and owned freeze process. A per-user
lock prevents simultaneous OCR/color actions. Successful text or color is
copied and notified. No recognized text is logged or persisted by this helper.
Clipboard history, if enabled separately, can retain copied data.

Hyprpicker 0.4.8 and tesseract-data-por 4.1 were installed from Arch Extra.
The installed English language data is retained. The owner's document hash,
operation limitations and recovery are in the [capture guide](../visual/straight-bar/capture.md).
Frozen-screen readiness uses a 150 ms heuristic. Errors from a selector can
look like cancellation. Abrupt termination can leave a child process and
physical and multi-output behavior still need review.

The Qt test passed 55 cases including capture menu keyboard routing. Four
isolated Python tests passed for cancellation, cleanup, text, empty output and
color. Installed Tesseract recognized a synthetic accented Portuguese phrase.
Private Hyprland confirmed capture menu, 63 shortcuts and prior bindings, user
precedence, theme, window geometry and scale. A separate private scale test
passed at 1, 1.25, 1.5 and 2 across 16 panels. In the real session IPC opened
a centered 308×168 menu, the screenshot showed all four actions, then closed.
Hyprland reports 63 unique bindings, scale 1, 44 reserved and no errors.
Physical shortcut, pointer selection, clipboard paste, recording and visual
acceptance remain pending.

Backups are `/var/backups/myarch-hyprland/capture-e54sp6m1/bindings.lua`
and `/usr/local/share/myarchlinux/resource-backups/shortcut-window-lyzqm6rz/straight-bar`.
See the capture guide for rollback. Initial Qt capture fixture construction
produced null-parent warnings; null-safe dimensions fixed those and the
complete suite passed.
