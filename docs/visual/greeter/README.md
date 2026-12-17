# MyArch login screen

[Dark preview](centered-dark.png) · [Veredas light preview](centered-light.png)

The design uses the interior of the owner's `login_ponto_coral_final.png`
reference. The centered clock uses IBM Plex Sans Italic and a circular theme
accent between hours and minutes. The password field appears as a thin line,
with messages below it when needed. The white frame and preview controls
belong to the reference viewer. Both captures use the shared QML view in
private headless Cage at 1280 × 720 with a fixture time.

If a preferred username is configured, the greeter opens that account's
authentication prompt. Otherwise it begins with a username field. Enter
submits the current response. Secret prompts mask the response, and
nonstandard PAM prompts such as a one-time code still show their instructions.
Press Escape or choose **Trocar usuário** to change accounts.

**Reiniciar** and **Desligar** are separate buttons. Each asks for confirmation
with **Cancelar** initially focused. Tab and Space operate the buttons, and
Escape cancels. The greeter sends the confirmed action to systemd through
`systemctl --no-ask-password` and reports a rejected request below the field.
[systemd-logind power authorization](https://man.archlinux.org/man/org.freedesktop.login1.5).

After greetd accepts authentication, the accent dot grows from the clock
until it covers the farthest screen corner. The animation takes 550 ms.
The greeter then sends the MyArch Hyprland command to greetd and exits when
greetd acknowledges the request. [Quickshell Greetd API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Greetd/Greetd/).

## ThinkPad deployment

The [ThinkPad login report](../../audits/2026-12-16-thinkpad-graphical-login.md)
records the local service override, root-owned session, live login and
recovery. The ThinkPad uses tty3 with an account preset and Brazilian
keyboard. The checked-in example remains a manual-account trial on tty2.

## Theme and deployment

The greeter uses the last successfully applied palette from
`/var/lib/myarchlinux/greeter/theme.json`. The existing opt-in theme adapter
writes it for the dedicated greeter account, and the screen reloads it on
change. Invalid updates preserve the last valid palette. If no valid palette
is available when the greeter starts, it uses the dark coral reference colors.
The light mode uses the last theme's light background and the same layout.
See the [theme guide](../straight-bar/themes/theme-system.md).

The installed greetd daemon starts the root-owned runtime under
`/usr/local/share/myarchlinux/experiments/visual/greeter/` in Cage on tty3.
The [example](../../../experiments/visual/greeter/greetd.toml.example) is for
a separate VT trial. It prompts for the account and inherits the keyboard
defaults. For a local preset, review `MYARCH_GREETER_USER`, `XKB_DEFAULT_LAYOUT`
and `XKB_DEFAULT_MODEL` in the command's environment. The `greeter` service
account remains separate. The installed Galaxy Book2 has explicit settings
for the login account and Brazilian keyboard. The greeter needs Quickshell, Cage, greetd, Hyprland and
the system IBM Plex Sans family. See the [typography guide](../../project/typography.md).

Run the shared view without a login service or power commands.

```sh
qml6 experiments/visual/greeter/preview.qml
```

The Qt input tests cover keyboard confirmation, cancellation, compact layout,
special PAM prompts and animation coverage. The protocol test exercises a
disposable greetd socket and replaces the power command with a fixture.

```sh
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input experiments/visual/greeter/tests
MYARCH_TEST_CAGE=/usr/bin/cage python -m unittest discover -s tests -p 'test_greeter.py' -v
```

For physical review, keep tty1 and SSH available. The next greeter instance
loads the deployed files. See the [active round](../../project/current-task.md)
for the previous installed tree and rollback. Real PAM login and power actions
from the physical greeter are still pending.
