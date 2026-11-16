# Critical contracts: evidence and validation boundaries

Source revision: `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`; local Minflair checkout remained clean. This report supports a **proposal**, not proof of a complete shell or compositor lifecycle. SOURCE-CONFIRMED = code inspection; VERIFIED ISOLATED = test of original code with specified inert substitutes; VERIFIED RUNTIME = live-session observation; HYPOTHESIS/PENDING = not established. Desired invariants are project proposals rather than descriptions of existing behavior.

## Existing style and widget contracts

| Stage | Evidence | What is established / still unknown |
|---|---|---|
| Style choice | `BarSettings.qml:17-30`, `SettingsService.qml:34-40,191-225,437-480` | SOURCE-CONFIRMED: UI writes style; loaded value normalized; debounce saves. Readiness is separate from persistence success; error visibility PENDING. |
| State | `AppState.qml:183-202,230-287,295-318`; `tests/qml/tst_appstate.qml` | VERIFIED ISOLATED: original AppState + stubs: Convex slot coexistence, Island same-slot replacement, signal toggles, standalone exclusion, alias, rapid sequential toggles. Changing stub style alone leaves prior slots until a later open reconciles them. Real host behavior is not covered. |
| Bar host | `BarOverlayWindow.qml:33-83,309-313,336-348`; `Bar.qml:52-69` | SOURCE-CONFIRMED: style change updates host and loader eligibility; Island content eligibility depends on pill mode. Handler ordering vs destruction PENDING. |
| Convex host | `ConvexDesktop.qml:22-38,56-68,159-177` | SOURCE-CONFIRMED: host reacts separately; its Convex loader is active while host object exists. Actual surface mapping and cleanup on switch PENDING. |
| Island host | `IslandBar.qml:163-219,227-239,294-325` | SOURCE-CONFIRMED: state change requests target or close, exiting mode invokes immediate close while object is alive, resets island flags subject to condition. Whether Connections run before loader deactivation during a real switch is PENDING. |
| Standalone load/unload | `WidgetLoader.qml:15-40,62-132`; `tests/qml/tst_widgetloader.qml` | VERIFIED ISOLATED: original WidgetLoader + original AppState, inert Process/SocketServer/Socket and stub settings. Open creates fake item, close requests `isOpen=false`, a manually emitted `fullyClosed` unloads. Pending standalone open can be cancelled during Island close. No real process/socket created. |
| Reopen then late completion | `WidgetLoader.qml:25-40,121-132`; `test_late_completion_after_reopen` | VERIFIED ISOLATED conditional: if a fake child emits old `fullyClosed` **after it has reopened**, original loader unloads it and clears internal active flag. This proves handler response under a simulated late event, not that any real child actually emits one after reopen. `OverlayWindow.qml:74-98` explicitly stops its close timer on reopen; other real child paths PENDING. |
| Animation-disabled / duration zero | `IslandBar.qml:190-207`, `Constants.qml:27-33`, `BaseNotifLayer.qml:170-187` | SOURCE-CONFIRMED: Island has direct finish path for `enableAnimations=false`; notification layer has fallback timer. `durationFactor=0` can arise under other conditions; Qt zero-duration completion ordering, interruption and host cleanup PENDING. |
| Monitor and geometry | `shell.qml:64-89`, `BarOverlayWindow.qml:86-90,373-390`, `ConvexDesktop.qml:22-38` | SOURCE-CONFIRMED: separate reservation, layer/focus and interactive mask paths. One monitor previously observed; hotplug, scale and mapping on current laptop remain PENDING. |

The conditional late-completion fixture is a reason to specify correlation/cancellation of transitions in the proposed architecture, **not** a finding of a proven production Minflair bug. Logical state could also remain stale after missing completion or disposal, but actual occurrence, all callbacks, and cross-host races are not proven. Proposed invariants to validate in a future disposable compositor: (1) one owner per actual surface/focus target; (2) a later opening cannot be closed by a stale completion; (3) close or dispose reaches a stable logical state even with zero animation duration or missing completion; (4) output removal removes that output's input/focus ownership; (5) style changes produce an explicitly chosen, testable policy for existing widgets; (6) a failed config write is distinguishable from successful persistence. They are design targets, not guarantees of the reference implementation.

## Documentation evidence on outputs

- DOCUMENTED: [Quickshell 0.3.2 PanelWindow](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/) describes anchors, exclusion and focus. [QsWindow](https://quickshell.org/docs/v0.3.2/types/Quickshell/QsWindow/) exposes screen, scale-related data and window lifecycle. These are framework APIs, not observed state of a specific Minflair surface.
- DOCUMENTED: [Quickshell 0.3.2 guide](https://quickshell.org/docs/v0.3.2/guide/introduction/) shows a window per screen using the connected-screen model; [Variants](https://quickshell.org/docs/v0.3.2/types/Quickshell/Variants/) documents a known problem when model changes during instantiation. Do not infer that the original shell uses this design or that a specific hotplug scenario fails.
- DOCUMENTED: [Hyprland IPC](https://wiki.hypr.land/ipc/) describes separate request and event sockets. The current web documentation can move independently of the laptop's Hyprland 0.57.2; implementation must recheck the exact version and event protocol. No policy for one or multiple bars has been approved.

## Reproducible validation

Executed 2026-11-15 in `/home/dev/MyArchLinux`:

```sh
PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tests -v
git diff --check
```

Environment: Python 3.14.10; Qt Quick Test/Qt 6.12.0; Git 2.56.1; installed Quickshell 0.3.2-1. Original AppState and WidgetLoader are copied **only into a temporary fixture**, checked against clean pinned source. `qmltestrunner` uses Qt offscreen/software, temporary HOME/XDG, invalid session D-Bus, and inert fake Quickshell Process/SocketServer/Socket/Settings/SystemTray; no Wayland session, real notifications, real helpers or system services are attached. The fake child's manually generated signal is intentionally an input to test a conditional race. Temporary Git test allows local file protocol only and does not touch real checkout; backup test uses a temp filesystem; XDG test uses temp HOME and reads source/binary. The environment is isolation by stubbing and process environment, **not** an OS-level network/filesystem sandbox; claims are limited to these inspected objects, and it is not safe to replace them with arbitrary live components.

Results on this laptop: Python unittest **7 passed, 0 failed, 0 skipped**. Nested Qt Quick Test **12 passed, 0 failed, 0 skipped**, including Qt's setup/cleanup cases; it emitted a QML warning that `WidgetLoader.enabled` overrides a base member. That warning is recorded, not presented as a functional failure. Relevant tests would be reported as skipped if pinned source/runner are unavailable, and then their contract claims are unvalidated; the harness now requires nested QtTest to report zero skipped and checks for named critical cases. The local binary used in earlier Git/XDG tests matches the local release binary by hash from prior audit, but its build provenance remains unverified. `git diff --check` passed. Tests touched only project files when running, temporary directories and fixture processes; no installer/updater ran against real config, no real socket/server, no sudo, no monitoring changes.

## Coverage and outstanding work

| Contract | Evidence status | Remaining critical validation |
|---|---|---|
| AppState selected slot/open/toggle | VERIFIED ISOLATED | all widgets, actual hosts, dynamic instance consumers |
| Standalone Loader open/close/defer and stale completion | VERIFIED ISOLATED under synthetic child behavior | real OverlayWindow/SidebarWindow interleavings and real `fullyClosed` emissions |
| Complete Convex↔Island switch with open widget | SOURCE-CONFIRMED partial | Wayland surface and live QML object ordering in a disposable compositor; no live-session changes |
| Zero-duration and interrupted animations | SOURCE-CONFIRMED partial | actual Qt/QML host timing under game/power-saving states |
| Geometry, scale, focus and hotplug | DOCUMENTED framework plus SOURCE-CONFIRMED source | end-to-end per-output behavior on isolated multi-output compositor |
| Network/notification/media provider failure | PENDING | service unavailable, restart and ownership without disturbing laptop |

A blocked or skipped check must remain PENDING; the proposal explicitly accepts these uncertainties for review, not as release acceptance.
