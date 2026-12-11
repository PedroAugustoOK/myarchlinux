# Active development round

- **Round** `capture-center`
- **Status** Authorized. Implementation in progress.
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
