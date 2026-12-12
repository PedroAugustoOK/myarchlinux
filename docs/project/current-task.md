# Active development round

- **Round** `files-and-window-pop`
- **Status** Authorized; implementation pending.
- **Comparison base** `29d1b59e255b876810fc0712116ce5f17fb61ce3`
- **Previous round** [Status hint fit](https://github.com/PedroAugustoOK/myarchlinux/blob/29d1b59/docs/project/current-task.md).

> modifique a bind para o usuário conseguir abrir mais de um file manager.
> Além disse implemente o Super + O que deixei documentado em Downloads

The referenced `~/Downloads/IMPLEMENTACAO_SUPER_O.md` has SHA-256
`f6aa3e48fd6e0fe6e48a59f3b826b68813977949d476c43f22693ebeb2bc7f8d`.
Its instruction explicitly authorizes this behavior in the active MyArch
configuration. Super+O has no active conflict; Super+Shift+F has one binding.

## Plan and acceptance

Keep the configurable file manager role and prefer its desktop-entry new-window
action where provided; verify repeated activations and document fallback for
other managers. Implement the document's exact pin/toggle, geometry, ordering,
tag and cross-monitor recenter semantics without depending on Omarchy at
runtime. Identify and retain the upstream license and provenance. The notebook
lacks `jq`; use an equivalent existing Python JSON reader in the adapted script
rather than installing a package, and document the adaptation. Verify shell
syntax, mock dispatch, failure and fallback paths, optional geometry and
isolated application activation; check the real configuration in a private
compositor if available. Preserve existing installed files and personal settings,
then deploy reviewed files, reload and check binding counts and errors. Record
physical tests and any missing compositor coverage without claiming them.

## Delivery and verification

`Super+Shift+F` still selects the configured `files` role. The launcher now
uses a desktop entry's `new-window`/`NewWindow` action when present, falling
back to ordinary activation otherwise. The current selected desktop entry is
Nautilus and exposes that action. In a private D-Bus and nested Hyprland session,
two repeated launcher requests opened two additional Nautilus windows. The
action is asynchronous and ordinary fallback cannot promise a new window for
every other file manager.

`Super+O` uses the behavior in the supplied document, with no Omarchy runtime
dependency. The supplied script and event module matched Omarchy revision
`a596c920856f2967d7b41daa30abcb70d8f12493` and its MIT license is retained.
The script uses Python 3 to parse JSON because `jq` was absent; the Lua event
subscription handle is retained in `MyArch`. [Semantics, source and limits](hyprland/window-pop.md).

`bash -n`, `luac -p`, Python compilation and `git diff --check` passed. Six
isolated window-pop tests cover no active window, pinned and already-floating
inputs, default and explicit geometry, batch failure/partial success and
delayed cross-monitor event selection. The Hyprland application/config suite
passed nine tests, including two repeated synthetic new-window actions. The
private compositor test loaded the complete configuration, found one Super+O
binding and no errors, ran the command on a tiled window, observed 1300 × 900,
floating, pinned and `pop`, then unpinned it back to tiling. The measured center
was at the horizontal output center and 22 logical pixels below its vertical
center with a 44-pixel reserved bar. Real pre-floating, pre-pinned, cross-monitor
and physical key interaction remain open. Two virtual-keyboard attempts failed
to trigger the new binding; an independent simple Super+O control also did not
trigger under the same private keyboard setup, so this is not evidence that the
live physical binding works or fails.

The installed three original files matched the comparison base and were
byte-copied to `~/.local/state/myarchlinux/backups/window-pop-before-16mNPFCD/`.
The whole prior installed Hyprland tree is preserved at
`/usr/local/share/myarchlinux/window-pop-g42e66oa/hyprland`. Codex staged and
atomically exchanged the reviewed system tree and reloaded the live compositor.
The license directory initially inherited mode 0700 and was corrected to 0755;
all six installed files are now readable and match the source, with executable
bits verified. No personal configuration was changed. The active session reports
no configuration errors, 69 bindings, exactly one Super+O and one Super+Shift+F,
an active pop event handler, unchanged prior key/modifier/flag shapes and
unchanged monitor geometry and scale. Four existing Lua function dispatcher
identifiers changed on reload, while their function class and key shapes remained
the same; the private compositor separately validated copy/paste after reload.
Quickshell panel, audio and launcher IPC remained available. The active seat
was not used to manipulate a real window.

For recovery, compare the installed tree with the previous snapshot and preserve
any later edits. The documented [tree exchange procedure](hyprland-configuration.md#deployment-and-recovery)
can swap `/usr/local/share/myarchlinux/window-pop-g42e66oa/hyprland` with
`/usr/local/share/myarchlinux/experiments/visual/hyprland`; then reload Hyprland
and verify configuration errors, bindings and monitor scale. The exchange
preserves the displaced tree instead of deleting it.

The private compositor checks used Labwc and libsfdo package archives extracted
under `/tmp`, with SHA-256 values verified against the local pacman sync
database; neither package was installed. The earlier private keyboard attempts
also failed on an independent control binding, as described above. The final
private compositor run used the command directly and passed.

The complete `python -m unittest discover -s tests -v` ran 91 tests in
119.916 s with three failures, two errors and three skips. It reproduced the
previously recorded missing `magick`, Island compact-focus and notification
geometry failures. The new window-pop and file-manager tests passed.
`git diff --check` passed. One initial Hyprland manifest test exposed the
extra file in the category directory; moving the event module outside that
directory restored the existing manifest contract before the passing run.

**Review:** The selected Nautilus new-window action was verified with real
windows in isolation, the live system files are readable and the binding and
event are registered. Keyboard injection, actual already-floating/pre-pinned
windows and movement between physical monitors remain outside the verified
scope; no claim of restored original geometry is made.

**Status:** Deployed; physical acceptance pending. **Next action:** the owner
presses Super+Shift+F twice and tests Super+O on a disposable tiled window;
Codex investigates any discrepancy and preserves the prior snapshot.
