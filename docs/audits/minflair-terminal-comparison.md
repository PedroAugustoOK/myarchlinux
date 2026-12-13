> Historical study. The owner rejected the terminal appearance and animation work; the preview and implementation were removed. See the [current baseline](../project/terminal.md).

# Minflair terminal comparison

The owner reported that the Foot preview animation was not visible and asked
for a comparison with Minflair. The source was inspected read-only in a
short-lived clone at GitHub revision
[`b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3`](https://github.com/t4lentles5/minflair/tree/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3).
The earlier recorded revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`
has the same inspected Kitty settings. Neither upstream installer nor its
configuration was run or copied.

## Source findings

- The [Hyprland binding](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/config/hypr/keybinds.lua#L1) invokes Kitty. Its [configuration](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/config/kitty/kitty.conf#L3) uses JetBrainsMono Nerd Font at size 11, 16 units of padding and `cursor_trail 2`. According to [Kitty's manual](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.cursor_trail), that setting enables cursor-trail animation. The inspected config does not establish general text-reveal or scroll animation in Kitty.
- The [Starship prompt](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/config/starship/starship.toml#L1) has a two-line format with colored username, path and Git information. Its [theme integration](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/config/quickshell/Scripts/theme/theme_appliers/starship.py#L6) updates the palette. The [Zsh configuration](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/home/.zshrc#L165) loads Starship if present. These are prompt and theme features, with no observed prompt animation in the inspected files.
- [Hyprland](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/config/hypr/animations.lua#L15) animates windows and workspaces. This is a compositor effect.
- The [package manager's integrated console](https://github.com/t4lentles5/minflair/blob/b1e8945891aa3c4cbefa19f2e10bc23c8d957cb3/config/quickshell/Modules/PackageManager/Components/PackageInstallConsole.qml#L19) is a Quickshell `TextArea` within a `ScrollView`. It animates small cursor-following vertical adjustments over at most 100 ms, jumps for large updates, and fades in its card. It is a dedicated package-manager interface and is not evidence of an animated general-purpose terminal.

## MyArch comparison and evidence

The normal `Super+Enter` still selects the original Arch Foot, as confirmed
by `xdg-terminal-exec --print-id`. The separate `Foot animado (prévia)` entry
points to the experimental binary; its SHA-256 remains
`78943284377bfd1ea2b5f00dde33c2761357bc5bb846899c888d74fada40a5c1`.
At inspection time no Foot process was running. This cannot establish which
terminal the owner tested earlier.

The [timed prototype](https://github.com/PedroAugustoOK/myarchlinux/blob/0e85b7f/experiments/foot-animation/README.md#timed-preview)
animates scrolling and fades the previous image on text updates for 90 ms in
eligible cases. It suppresses animation during fast bursts, on the alternate
screen and during selection. It has no animated cursor trail. The visual
frame-comparison test deliberately overrides the effect to 500 ms to capture
intermediate frames. That proves the longer test case produced intermediate
frames, not that the 90 ms default is perceptible in the owner's workflow.

Repeated the isolated diagnostic probe against the installed preview binary.
Synthetic output reached six output-animation frames, five history-animation
frames and eleven text-fade frames. The separate 500 ms private-frame test
found distinct old, intermediate and final images. These are synthetic
observations, not physical acceptance or a comparison to a Minflair recording.

## Feasible directions

A Foot-based cursor trail needs a renderer change and a separate test covering
cursor movement, normal and alternate screens, repaint, rapid updates and
performance. The current patch cannot be presented as Minflair's cursor effect.
A richer theme-matched prompt can be designed independently using available
Bash and Git information, with responsive behavior measured. The shell can
provide a dedicated console with short scroll and card transitions, but that
would be a separate interface rather than a replacement for Foot's full
terminal protocol. The desired effect and timing should be previewed on the
physical display before deciding how to use or deploy a modified Foot.
