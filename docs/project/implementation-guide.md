# Implementing features in MyArch

Use this guide when adding or changing a MyArch feature, panel, shortcut or
desktop integration. Start with the part that applies to the change. The
steps below combine the project's design conventions with checks that catch
regressions before a feature reaches the installed session.

## Before editing

1. Read the working instructions, project state, active round, roadmap and
   relevant decisions. Identify the authorized result, comparison revision,
   and the normal entry points the feature changes. Record the bounded plan
   in the active round before implementation. Preserve the owner's original
   wording when quoting instructions or approval.
   [Working instructions](../../AGENTS.md) ·
   [Project state](../../PROJECT_STATE.md) · [Active round](current-task.md) ·
   [Roadmap](../../ROADMAP.md) · [Development and review](CHATGPT.md#development-and-review)
2. Trace the existing behavior from the bar, menu, shortcut or service to
   its controller and settings. Locate the matching fixture and runtime
   evidence. Check which revision is installed if examining the live
   session. A preview, the checkout and the installed copy can differ.
   [Source and installation layout](hyprland-configuration.md#where-to-edit) ·
   [Runtime pilots](../visual/straight-bar/runtime-pilots.md)
3. Identify what the user does, what changes, and what remains available
   during loading, failure or missing hardware. Reuse a shared control
   when it already fits. Keep a change specific to one panel local until
   another surface needs the same behavior. Record approvals and durable
   decisions through the existing workflow.
   [Design scope](../decisions/0003-straight-bar-design-scope.md) ·
   [Project principles](../decisions/0002-project-principles-and-scope.md)

## Interaction and feedback

| State or action | What the user should see or be able to do |
| --- | --- |
| Applied or checked | Show the actual value with a theme selection fill and a check or a persistent state marker. If the applied row also has focus, show both cues. |
| Keyboard focus | Use a clear outline and keep it visible within the scroll area. In menu rows use the neutral foreground outline. Arrow keys move the cursor. Enter confirms or runs the focused action. Space toggles where expected, and Escape cancels or goes back. |
| Pointer hover | Use a quiet tint. In pickers, give the keyboard cursor and the pointer separate cues when the Qt version supports it. Hover and keyboard browsing in an open picker leave the applied value intact until confirmation. |
| Primary and secondary actions | Preserve each button's role. In the tray, hovering expands the arrow to reveal icons. Left-click activates the app or opens its menu if it only offers a menu. Right-click on the same item toggles its menu, including a pending opening. Right-click on another item switches menus. The drawer provides a keyboard path. |
| Loading, unavailable or failed | Keep a readable path forward. Show a real empty state, allow dismissal while data is loading, and distinguish a missing service or device from a valid zero or off state. Preserve the last confirmed value if a request fails and give feedback near the control. |
| Drafts and confirmation | Show pending changes separately from observed state. Apply or discard explicitly when the feature has a draft. Confirm destructive session actions with Cancel focused first. Avoid accidental repeats. |
| Dynamic lists | Keep focus and selection by stable identity through reorder or refresh. When an item disappears, move to a predictable surviving control. Keep visible labels legible and provide complete accessible names, roles and checked states. For tray labels use the readable app title, an unambiguous desktop entry match, or a cleaned identifier, in that order. |

For example, open the Volume device list, move down, and press Escape.
The check stays on the original device. Reopen it, move down, and press
Enter. The check moves to the new device after it applies. Test this against
both the fixture and the actual consumer when the adapter changes.
[Shell patterns](../design/shell.md) · [Volume](../visual/straight-bar/volume/README.md) ·
[Tray and status icons](../visual/straight-bar/status-icons.md#status-tray-refinement) ·
[Central menu](../visual/straight-bar/central-menu.md)

## Appearance, layout and motion

- **Apply both corner styles.** Use the existing semantic colors and geometry
  in `DesktopTheme`, `ShellStyle` and `PanelFrame`. Follow the active
  **Aparência → Cantos** setting when a surface opens or updates. In Sharp,
  frames and controls follow the square style. In Rounded, the bar, frames
  and nested controls use their respective radii. Check the track and thumb of a switch,
  focus rings and selection backgrounds, dropdowns and gallery artwork. Leave
  space inside rounded borders and let the desktop show through outer corners
  of floating shell surfaces. Hyprland draws external application decorations
  and app toolkits draw their own widgets.
  [Design handbook](../design/README.md) ·
  [Corner behavior](../visual/straight-bar/visual-coherence.md#rounded-control-preview) ·
  [Hyprland window design](hyprland/design.md)
- **Check content at its actual size.** Test light and dark palettes, small
  text, long labels, placeholders, disabled controls and states that overlap
  such as selection plus focus. Keep headers and frequent actions reachable
  when the body scrolls. Fit panel height to meaningful content. Anchor and
  clamp popups inside the current output's usable area in logical pixels.
  Reuse `RadioRow`, `PanelPicker`, `PanelScroll` and `PanelLevel` where their
  behavior fits. Review the calendar's selected day and the battery panel's
  height as examples of content and corner styling.
  [Visual references](../visual/straight-bar/README.md) ·
  [Contrast review](../visual/straight-bar/contrast-review.md) ·
  [Calendar and battery refinements](current-task.md#previous-round--monitor-calendar-and-battery-refinements) ·
  [Shared components](../../experiments/visual/straight-bar/) ·
  [Shell style](../../experiments/visual/straight-bar/appearance/ShellStyle.qml)
- **Verify the first visible frame.** Use the requested layer geometry when a
  backing window reports provisional dimensions. Size menus using stable
  inputs and bound any wait for asynchronously delivered content. An empty
  menu, a closing panel and a retired output need their own valid outcome.
  Inspect the first open and repeated opens as well as the settled frame.
  [Monitor layout and scaling](../visual/straight-bar/monitors/README.md) ·
  [Menu and panel handoff](../visual/straight-bar/runtime-pilots.md)
- **Keep motion short and related to the action.** Hyprland owns window and
  layer transitions. Quickshell animates changes inside its surfaces. Avoid
  stacking a second window fade over the compositor's fade. Observe
  **Aparência → Animações** and make the final state usable immediately when
  effects are disabled. Keep functional pointer timing separate from decorative
  transitions. Use the existing curves and durations as a starting point and
  test interruption and quick reopen. The current tray menu is a reference for
  short movement and themed feedback.
  [Desktop motion decision](../decisions/0006-desktop-motion.md) ·
  [Animation preference and boundaries](hyprland/animations.md)
- **Route theme work through the existing workflow.** Use the theme skill
  for new palettes, ports and theme assets, and follow the typography
  reference for font changes. Check light and dark modes and preserve the
  selected style across theme changes.
  [Theme-authoring skill](../../.agents/skills/create-myarch-theme/SKILL.md) ·
  [Theme format and adapters](../design/themes.md) · [Typography](typography.md)

## Hardware and service portability

Discover capabilities from the running backend. A device may be present
without permission to control it. A dependency may be installed without its
service running. Read-only, writable and unavailable states require distinct
behavior. Honor personal overrides and follow the active provider or default
device where the adapter supports it. Keep policy and changes in the
backend. The interface should show observed state and request actions through
that backend. When adding saved settings, use the existing store and test
older settings and a fresh profile. Confirm mutations before showing success,
and keep retries from repeating a side effect or dropping a saved choice.

| Area | Checks and expected behavior |
| --- | --- |
| Displays and graphics | Discover outputs and their modes at runtime. Check laptop, external-only and multiple outputs, fractional scale, rotation and removal. Use stable connector identity within the session. Preserve mode, position and rotation when changing scale. A private compositor may require an accessible render node. |
| Brightness and power | Expect desktops without batteries or backlights and devices with read-only power state. Offer brightness only where the adapter can map the control to the intended display. Gate charge limits on the supported provider and target. Keep firmware-specific helpers behind their hardware checks. |
| Audio and networking | Follow the default audio sink and source and the available managed radio. Check absent, disabled and changing devices, service restart and request failure. Keep microphone and output capabilities independent. |
| Inputs and shortcuts | Cover pointer and keyboard. Give shell actions a keyboard path, including context menus. Check for conflicts in the effective binds. Hardware keys can report different events or use Fn Lock. Verify physical behavior before attributing it to a missing software bind. |
| System settings, tools and assets | Use the documented system defaults, later personal overrides and XDG setting locations. Resolve replaceable app roles through the project resolver. Check optional tools, unsupported actions, missing theme assets and unavailable media. Keep software and asset provenance with new dependencies. |

For example, an external-only display layout should still show mode and
scale even when it lacks a backlight control. A desktop without a battery can
still expose a supported power profile. Avoid binding generic code to a
notebook model, connector, account, absolute home path or specific render
index. Fixtures show how the code responds to capabilities. Physical tests
establish only the machines and devices actually observed.
[Hardware portability audit](../audits/2026-12-16-notebook-portability.md) ·
[Machine handoff](machine-handoff.md) · [Power and recovery](notebook-power.md) ·
[Hardware keys](hyprland-keybindings.md#hardware-keys) ·
[Personal overrides](hyprland-configuration.md#load-order-and-individual-guides)

## Review and deliver

| Change | Evidence to collect |
| --- | --- |
| Visual or shared QML | Use the isolated straight-bar Qt runner. Exercise the affected surface in Sharp and Rounded, light and dark, wide and compact. Check keyboard, pointer and accessibility state where relevant. The surface matrix covers all six curated themes. |
| Focus, popup geometry or layer lifetime | Exercise the normal entry point in private Wayland. Check open, close, reopen, panel handoff and failure or missing data. Include fractional scale and rotation when geometry is affected. Use the actual compositor for behavior that an offscreen image cannot establish. |
| Hardware or service integration | Exercise present, absent, read-only and failing providers with fixtures. Use the authorized physical device or actual service for the part that needs native evidence. Record any skips and what the fixture could establish. |
| Live configuration or deployment | Compare installed files with the reviewed baseline, keep a reversible snapshot, and verify the runtime actually reloaded or restarted. Check relevant services and saved preferences afterward. Follow the authorization and recovery workflow for configuration, data and privileged actions. |

Run the focused Qt suite from the repository root when changing the straight bar.

```sh
python -m unittest discover -s tests -p test_straight_bar_preview.py -v
```

See the [test and isolation notes](CHATGPT.md#validation-environments), the
[straight-bar review matrix](../visual/straight-bar/redesign-review.md#repeat-the-review),
and the private probes for
[scale and geometry](../../tests/wayland/straight_bar_scale_geometry.py) and
[output recovery](../../tests/wayland/straight_bar_output_recovery.py).
Record the actual command, environment, observed result and any check still
open. Distinguish a fixture from a measurement on the installed session.
Update the active round, concise project state and relevant evidence, then
publish through the repository workflow or retain local commits under an
owner-directed hold.
[Repository handoff](CHATGPT.md#development-and-review) ·
[Deployment and recovery](hyprland-configuration.md#deployment-and-recovery)
