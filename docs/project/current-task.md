# Active development round

- **Round** `straight-bar-power-and-session-design`
- **Roadmap item** [Project-owned Quickshell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Comparison base** `bd52255b7a3ec8f72acc4b54de82f796e2fabd0f`
- **Work branch** `main`
- **Delivery** The commit publishing this entry includes the Energy and Battery panel, the Session menu and [six preview captures](../visual/straight-bar/power/README.md).
- **Next actor and action** On the next continuation, Codex can design the Emoji Picker from the [owner's reference set](../visual/straight-bar/README.md#emoji-picker).
- **Authorization** The owner asked to continue the approved design track. The next bounded item is the paired energy and session reference set.

> podemos avançar

## Plan

- Adapt the owner's Energy and Battery and Session Menu references to the
  square frame, flat rows and lavender focus treatment.
- Give the energy surface illustrative charging and desktop states with a
  sample profile and charge limit. Put session actions in a separate
  keyboard-first menu, with confirmation for sign-out, restart and shutdown.
- Open the surfaces from standalone preview shortcuts. Keep state and actions
  simulated within the preview and keep the existing bar and Wayland host
  entry points intact.
- Test keyboard selection, confirmation, cancellation, compact scrolling,
  and transitions to the existing preview windows. Publish sample captures.

## Result and review

- `F4` opens Energy and Battery in the standalone Qt preview. The profile
  and charge limit are adjustable sample controls. The desktop sample shows
  AC power and hides the battery limit.
- `F5` opens Session independently. Its list scrolls to the focused row.
  Sign-out, restart and shutdown ask for confirmation, with initial focus
  on Cancel. Confirmation returns to the selected row with preview feedback.
- Both designs use the shared square frame and keyboard focus treatment.
  The energy panel keeps the charge limit visible on initial opening at
  320 × 220. Reviewed six software-rendered captures, including compact
  layouts and the confirmation state.

## Verification

- `qmllint` passed for both components, the preview entry point and the shared
  level control.
- `python -m unittest` ran all repository test modules in batches. All 24
  Python tests and 393 nested Qt checks passed, with the existing Island
  shadow raster skip. The new wide and compact tests cover launcher handoff,
  energy profile and charge limit changes, the desktop sample, session
  scrolling, cancellation, confirmation and dismissal.
- Compared the source font bytes with the pinned upstream file and verified
  that the revised subset preserves the previous cmap and adds the nine
  documented codepoints.
