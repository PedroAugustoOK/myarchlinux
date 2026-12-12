# Active development round

- **Round** `compact-wireless-live`
- **Status** Authorized; implementation pending.
- **Comparison base** `a1e6dbb69060651ffd11ff3e35d69ad4465e0e0e`
- **Previous round** [Compact wireless preview](https://github.com/PedroAugustoOK/myarchlinux/blob/a1e6dbb/docs/project/current-task.md).

> salve uma cópia do estado atual do wifi e bluetooth e aplique a nova versão para eu testar.

The owner authorizes backing up the current installed wireless panels and
applying the compact proposal to the live session for testing. Preserve the
existing service behavior and unrelated desktop configuration.

## Plan and acceptance

Inspect installed files and deployment method; preserve a verified backup and
record a reversible recovery procedure. Adapt the actual Wi-Fi and Bluetooth
surfaces to the proposal, including compact width, text and spacing and bounded
content height with scrolling. Preserve detail, disabled, pairing and keyboard
flows. Run isolated Qt and relevant compositor checks, review the diff, deploy
only the reviewed files, verify reload and report physical acceptance as pending.
Do not publish private network or device information.

## Checkpoint: administrative authentication required

The five original installed files (`shell.qml`, `WifiPanel.qml`,
`BluetoothPanel.qml`, `RadioPanel.qml`, `RadioDetails.qml`) were copied to
`~/.local/state/myarchlinux/backups/wireless-before-compact-igVlUfXM/` and each
was byte-compared with the installed original. No live files were changed.
The compact implementation is ready in the repository: 320 px surfaces,
smaller header and rows, and height derived from content with a 560 px cap.
Existing back, toggle, detail and scroll behavior is retained in the code.

`python -m unittest discover -s tests -p 'test_straight_bar_preview.py' -v`
passed 57 Qt cases on Qt 6.12.1 in the isolated offscreen runner, including
short and long Wi-Fi lists and existing wireless keyboard and synthetic backend
flows. The deployment script was exercised on a disposable installation:
exchange, retained backup and rejection of a changed original passed. Review
of the implementation and `git diff --check` found no blocking static issue.
The Labwc-based private compositor check was not run: the required Labwc tree
is absent. Real services, compositor geometry, reload and physical interaction
remain unverified.

`sudo -n true` reports that a password is required. The owner already authorized
deployment; this is an authentication blocker, not a request for another product
decision. Next, the owner can run `sudo python3
/home/dev/myarchlinux/scripts/deploy-compact-wireless.py` on the notebook,
then Codex should verify the reload and live shell before claiming deployment.
The script checks the original hashes and stops if the installed files changed;
it prints a complete snapshot path for the documented recovery procedure.

- **Status** Blocked on local administrative authentication and subsequent live verification.

## Installed follow-up

The owner subsequently reported: > ficou bom

At the start of the next round, all five installed QML files matched delivery
`45f972c6ed2cf32f57cbe8fde309e0e0f633101f`; the installed shell process
responded to IPC. A snapshot directory exists at
`/usr/local/share/myarchlinux/wireless-backups/compact-ruluxkx8/` (its contents
are root-protected and were not independently inspected). The owner's report
is visual feedback, not a comprehensive interaction or compositor-scale test.
No new private service data was inspected.

- **Status** Completed with owner visual feedback; comprehensive physical and
  multi-output acceptance remains open. Follow-up is recorded in the next round.
