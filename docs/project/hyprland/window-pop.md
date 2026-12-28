# Pop and pin a window

`Super+O` operates on the focused Hyprland window. For an unpinned window it
**toggles** floating, requests up to 80% of the usable output with a
1300 × 900 cap, centers, pins, raises and adds the
`pop` tag in that order. For a pinned window it unpins, toggles floating and
removes the tag. There is no stored original geometry or original floating
state. In particular, invoking it on an already-floating unpinned window can
produce a different result from invoking it on a tiled window; a window pinned
by another mechanism follows the pinned branch. If there is no active window,
the command does nothing.

When a tagged window moves to a workspace on a different monitor, the event
handler centers it and clamps it to the destination work area. Layout
changes also clamp a window that no longer fits. Optional width, height, x and y can
be passed to the helper directly; both x and y select explicit positioning:

```sh
/usr/local/share/myarchlinux/experiments/visual/hyprland/window-pop.sh 800 600 40 50
```

The helper requires Bash, `hyprctl` and `/usr/bin/python3`. It does not require
`jq` or a running Omarchy installation. It first tries a batch of Lua
dispatchers; if none succeeds it falls back to individual dispatches. A
partially successful batch is not replayed, to avoid toggling already-applied
operations again. Such a partial failure can leave intermediate state; inspect
the window before retrying. The handler is loaded with the system modules,
prior to personal overrides. Hyprland's documented `config.unload` event marks
the teardown of the old Lua state during reload; this is consistent with the
[Hyprland event documentation](https://wiki.hypr.land/configuring/core/advanced-configuration/events/).

## Source and license

The owner supplied the script and event module in a local implementation
note. Both supplied files match Omarchy revision
[`a596c920856f2967d7b41daa30abcb70d8f12493`](https://github.com/omacom/omarchy/tree/a596c920856f2967d7b41daa30abcb70d8f12493):
[`bin/omarchy-hyprland-window-pop`](https://github.com/omacom/omarchy/blob/a596c920856f2967d7b41daa30abcb70d8f12493/bin/omarchy-hyprland-window-pop)
and [`default/hypr/pop.lua`](https://github.com/omacom/omarchy/blob/a596c920856f2967d7b41daa30abcb70d8f12493/default/hypr/pop.lua).
They are adapted under the included [MIT license](../../../experiments/visual/hyprland/licenses/omarchy-MIT.txt),
Copyright David Heinemeier Hansson. The shell script replaces `jq` with Python
JSON parsing and calculates the fitted opening size. The Lua module keeps
the subscription handles in `MyArch` and fits existing tagged windows.

## Testing and limits

The private Hyprland test registered a single Super+O binding, ran the command
on a disposable tiled window, verified floating, pinning and the
`pop` tag, and then unpinned it back to tiling. A second private test moved a
1216 × 720 logical-pixel window to a rotated monitor. It fitted to 458 × 720
inside the destination's reserved edges. Mock tests cover absent active
window, pinned and already-floating inputs, optional arguments, failed and
partially successful batches, and event scheduling for cross-monitor moves.
Physical Super+O input and toggling pre-floating or pre-pinned windows
remain for owner acceptance.
