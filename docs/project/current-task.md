# Active development round

- **Round** `compact-wireless-preview`
- **Status** Authorized; Codex prepares a fixture-only visual preview.
- **Comparison base** `0753ac7257aab20a87a73faaa4f0210b2adb51df`
- **Previous round** [Workspace review](https://github.com/PedroAugustoOK/myarchlinux/blob/0753ac7/docs/project/current-task.md).

> faça uma prévia da janela de wifi e bluetooth

The owner requests a compact preview following the discussion of the latest
system screenshot. Authorization covers a laboratory-only visual proposal,
not installation or changes to the running session.

## Plan and acceptance

Create a clearly identified, synthetic Wi-Fi and Bluetooth comparison with
smaller type, spacing and panel dimensions, using project visual conventions.
Show plausible empty and populated states with fictitious data, and publish
images and a reproducible preview. Check readability and bounds in isolated
Qt rendering. Record limitations, review and the next action. Do not capture or
publish private network names from the owner's screenshot.

## Result and review

Created the [compact proposal](../visual/straight-bar/wireless/compact-proposal.png)
and [reproduction instructions](../visual/straight-bar/wireless/README.md#compact-proposal-for-review).
The static mockup uses fictitious data, 320 px wide panels, 17 px headings and
14 px primary text; heights follow the two illustrated examples. It uses a
fixed palette resembling the owner's screenshot. No running desktop or installed
files were modified. This is not an implementation of dynamic resizing or real
controls. The screenshot itself and its private network name were not published.

`experiments/visual/straight-bar/compact-wireless-preview/render.sh` passed
three Qt Quick Test checks on Qt 6.12.1 with isolated HOME/XDG and offscreen
software rendering at scale 1. The resulting 760 × 420 image was visually
inspected: both panels and their example text fit in the canvas. This does not
validate keyboard input, long lists, other scales or physical readability.
No blocking visual issue was found within this static scope.

- **Status** Completed; awaiting owner visual feedback.
- **Next action** Owner reviews the image and directs any adjustments or authorizes
  implementation of the chosen design in the actual panels.
