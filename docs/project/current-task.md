# Current task — Dismissal and focus for Quickshell windows

- **Round** `shell-window-dismissal`
- **Status** Authorized
- **Comparison base** `97786ce` on `main`
- **Next actor** Codex: implement and verify dismissal and dimming

## Owner instruction and authorization

> Agora precisamos melhorar algo em todas as janelas do quickshell.
> 1- A janela precisa fechar se eu clicar com o mouse fora dela.
> 2- Toda janela precisa fechar ao clicar ESC.
> 3- Algumas janelas especificas como AppLauncher e Central de Capturas ao aparecer podiam colocar uma máscara preto de leve na tela para ela ficar em foco/evidência.

Apply consistent outside-click and Escape dismissal to the interactive MyArch
Quickshell bar surfaces and launcher. Dim the background lightly for the app
launcher and capture center. Preserve panel transitions, focus, capture
selection and system notifications. Inspect existing surfaces and test in
isolated Qt and Wayland sessions before a reversible live update. Record the
coverage, limitations, recovery and owner review. Transient banners, the bar,
OSD and desktop background are not interactive windows to dismiss.

The [previous Wi-Fi round](https://github.com/PedroAugustoOK/myarchlinux/blob/97786ce/docs/project/current-task.md)
and [notification round](https://github.com/PedroAugustoOK/myarchlinux/blob/0d22da4/docs/project/current-task.md)
remain deployed pending physical acceptance.
