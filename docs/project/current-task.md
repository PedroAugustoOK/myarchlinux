# Active development round

- **Round** `wifi-detail-states`
- **Status** Authorized; implementation pending.
- **Comparison base** `03c745a4dccecc1a619a85060b73638fa4ecf812`
- **Previous round** [Bar density deployment](https://github.com/PedroAugustoOK/myarchlinux/blob/03c745a/docs/project/current-task.md).

> Deixei o novo design de dois estaod da janela de wifi.
> Apenas uma correção, deixe o texto de "senha incorreta" dentro do espaço da senha. Assim economizamos espaço e impedimos a janela de crescer de tamanho desnecessáriamente

The owner supplies a Wi-Fi detail reference and requests its states with the
password error inside the password field. Adapt the existing live Wi-Fi panel,
preserve theme and compact proportions, and deploy within the established
reversible workflow. The private reference includes a network name: document
its hash and observations without publishing personal identifiers or image.

## Plan and acceptance

Implement known, new secured, authentication failure and connecting states;
keep the error in the field without adding panel height and preserve keyboard,
secret masking and connection behaviors. Use fixture tests for success paths,
errors, retry, connecting, navigation and geometry, without connecting to real
networks. Compare installed files before deployment, preserve a restorable copy,
apply reviewed files directly, verify reload and IPC, and record limits and
physical acceptance. Preserve unrelated status messages and hidden-network flows.

## Delivery and verification

Inspected the owner's local reference with SHA-256
`d2ff4837f8572e107d9d2ef1bf98b407b4781ea56443359ea448d36ac67160c6`;
it contains a personal network identifier and was not copied into the repository.
Known, new secured, retry and connecting detail states now follow its structure.
The owner's correction puts the retry prompt inside the input in the theme error
color; editing removes it, and retry does not increase panel height relative to
the entry state. The wording asks users to check their password because the
backend also classifies authentication timeout as retryable. The show/hide
control returns to masking on clear; secrets clear after submission or closing.
Non-password status messages and the hidden-network path remain separate.

`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed 58 Qt cases in offscreen software rendering, including synthetic known
and new network flows, connecting, retry, unchanged error height, editing,
masking and success. An isolated synthetic error screenshot was visually
inspected. Initial test runs exposed a component-scope error and fixture focus
race, which were corrected before the passing run. No real network was used.

Installed `WifiPanel.qml` matched the comparison base before the change. Its
byte-verified backup is
`~/.local/state/myarchlinux/backups/wifi-detail-before-Vf5GjwlH/WifiPanel.qml`.
Codex applied the reviewed file directly with administrative authentication;
the installed file matched the repository afterward. The existing Quickshell
process logged configuration loaded at 20:36 and responded to panel IPC, with
no new QML error in the inspected log. This does not verify physical interaction
or real NetworkManager authentication. [Recovery and behavior](../visual/straight-bar/wireless/README.md#wi-fi-detail-and-password-states).

The full `python -m unittest discover -s tests -v` ran 84 tests in 116.916 s:
three failures, two errors and three skips. The failures and errors are in the
previously recorded capture and historical Island checks: missing `magick`,
compact notification focus and notification text geometry. They do not establish
a Wi-Fi regression. `git diff --check` passed.

**Review:** The retry indication stays in the input; the tested retry state has
the same calculated height as the password entry state. Source inspection and
synthetic tests cannot prove the behavior of every real NetworkManager failure
reason. No blocking issue was identified in the reviewed scope.

**Status:** Deployed; physical network testing pending. **Next action:** the
owner tests a known network and a new secured network, including a retry if
convenient; Codex investigates any reported behavior without recording secrets.
