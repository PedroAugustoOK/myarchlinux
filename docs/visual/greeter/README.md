# MyArch login screen

[Owner-provided reference](reference.jpg) · [Qt preview at 1536 × 920](preview.png) ·
[Compact preview at 360 × 240](compact.png)

The screen uses a full dark background, a serif clock
with a coral decimal point, a hostname and a terminal-style login prompt.
The clock and greeting use the local time. If a preferred username is
configured, the greeter opens that account's authentication prompt.
Otherwise the login starts by asking for a username. Click the greeting
or press Escape to change user. Enter submits a response to the current
authentication prompt. The power icon expands into restart and shutdown icons. Select an action twice to confirm, or close the menu to cancel.

Run the shared layout in a regular window without a login service.

```sh
qml6 experiments/visual/greeter/preview.qml
```

## Runtime candidate

The example runs a Quickshell window in Cage under the dedicated `greeter`
account. Quickshell uses its greetd client to request a PAM conversation
for the entered user. It displays visible PAM questions as text fields
and masks secret questions. When greetd accepts authentication, the
greeter requests the existing MyArch Hyprland command and exits following
the daemon's acknowledgement. The desktop starts as the authenticated
user. A bad response returns to an explicit retry.
[Quickshell Greetd API](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Greetd/Greetd/) ·
[greetd IPC](https://man.archlinux.org/man/greetd-ipc.7.en).

The [greetd example](../../../experiments/visual/greeter/greetd.toml.example)
assumes the `greetd`, `cage`, `quickshell`, `hyprland` and
`ttf-liberation` packages. Its paths assume a root-owned,
greeter-readable copy of the project at `/usr/local/share/myarchlinux`,
including the existing MyArch runtime assets. It uses the Brazilian
keyboard layout and reads the hostname at launch. The example selects the notebook account with `MYARCH_GREETER_USER`.
Change this value for another account or remove it to ask for a username. The example waits for an explicit VT switch.
[Cage options](https://man.archlinux.org/man/cage.1.en) ·
[greetd configuration](https://man.archlinux.org/man/greetd.5.en).

The isolated protocol test exercises the real Quickshell client with a
private test socket. It covers rejected authentication, retry, multiple
visible and secret prompts, and the session command and exit after
acknowledgement. The test can also run under a private headless Cage.

```sh
python -m unittest discover -s tests -p 'test_greeter.py' -v
MYARCH_TEST_CAGE=/usr/bin/cage python -m unittest discover -s tests -p 'test_greeter.py' -v
```

Before changing startup, validate the installed greetd daemon, PAM login,
handoff to Hyprland, and shutdown permission on a spare VT. Keep tty1
and SSH available. Use a VT without an active compositor or getty user,
and a transient trial with a separate config. For the trial, use Ctrl+Alt+F1
to return to the console and stop the trial unit through SSH if needed.
The notebook's manual desktop remains the current launch path. Restart and shutdown require the greeter account to receive systemd-logind authorization. The isolated tests check the selected action without issuing a system power command.
