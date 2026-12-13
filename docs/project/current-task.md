# Current task — Smart recording selection and audio options

- **Round** `smart-screen-recording`
- **Status** Authorized
- **Comparison base** `627abd4` on `main`
- **Next actor** Codex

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
