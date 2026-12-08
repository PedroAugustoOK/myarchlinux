# Codex MCP and shadow diagnostics — stage 10

The initial checks below describe the pre-reinstall environment. The
[clean Arch recovery](https://github.com/PedroAugustoOK/myarchlinux/blob/2d574f6/docs/project/current-task.md#omarchy-bluetooth-comparison-and-quickshell-mcp-recovery)
verified the Quickshell MCP in a fresh ephemeral thread using the actual
checkout and current Codex profile. See the
[restore procedure](../project/arch-reinstall.md#restore-the-quickshell-mcp).

## Codex client verification

**Verified in an isolated Codex app-server session, not in the user's actual session.** On Codex CLI 0.169.0, `python tools/codex_mcp_probe.py` creates a temporary Codex home and a separate temporary project. It copies the tracked `.codex/config.toml` into that project, sets trust **only in the temporary Codex home**, starts `codex app-server` over stdio, creates an ephemeral thread, and asks that thread for `mcpServerStatus/list`. The server connected and its client-filtered inventory contained exactly the nine configured names, including `quickshell_validate_qml` and excluding all runtime, patch and UI mutation tools. Real `mcpServer/tool/call` requests returned PanelWindow v0.3.2 documentation and ran `quickshell_validate_qml` on synthetic QML; validation diagnostics require review. No mutable tool was invoked. The temporary process and directories were cleaned up. An initial repeated probe encountered the legitimate asynchronous `starting` state; the probe now polls for `connected` and fails if it cannot verify connection and the exact list. This tests the actual Codex client filtering and a real call, not merely the server's raw advertisement or a model's assertion.

**Actual project session: PENDING.** The earlier `codex mcp get quickshell` did not find it; no exact or ancestor trust entry was found in the user's Codex config during stage 9. That command may use a different scope; its result alone is not proof about an interactive thread. This stage did not change global trust or assert the current session contains the tools. To complete verification, launch Codex in this repository, inspect its project-trust prompt and choose trust only after review; in that new session inspect `/mcp` and execute the read-only PanelWindow lookup, checking the listed nine names. If no prompt or no tools appear, collect sanitized client diagnostics; do not publish the user's Codex config. The [official config reference](https://developers.openai.com/codex/config-reference/) describes project trust and `enabled_tools`; [app-server protocol](https://github.com/openai/codex/blob/main/codex-rs/app-server/README.md) documents status and tool-call methods. The generated schemas from the **installed** binary were used because online docs may describe a newer version. Allowlisting is client-side, not filesystem or network sandboxing; the launcher strips inherited environment except HOME/PATH/LANG. Qt preview MCP remains deferred as in the preceding report.

## Shadow diagnosis

Pinned Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`, Qt/QtTest 6.12.0, offscreen and explicit software backend. The fixture creates a 160×80 capture container with an IslandBackground at (20,20), size 120×36, hence 20 units on the horizontal edges and 20/24 vertically. `a.children[0]` is confirmed to be the IslandBackground and its `children[0]` is the reference ThemedShadow; toggling `enableShadow` changes both `active` and `visible`. Original/adapted blur, spread, radius, color, dimensions, opacity and visibility were checked under equal stubs; shadow color alpha is nonzero. This does not prove all values, clipping behavior or visual equality.

The enabled/disabled original captures yielded zero changed pixels. To distinguish invisible object/fill from effect behavior, a separate standalone red `RectangularShadow` (120×36, radius 12, zero blur, visible and nonzero dimensions) was captured in the same kind of padded container with the effect toggled: both center samples were white (`#ffffff`). A same-position, same-sized red ordinary Qt `Rectangle` produced a positively verified red pixel. This demonstrates the capture can show a regular colored item, while neither the component shadow nor the standalone RectangularShadow appeared under this fixture. It narrows the issue to the effect/rendering/capture combination; it does not prove a bug in the component, nor which internal backend behavior is responsible. The screenshots are composited onto the test window's background, not raw source alpha. Layer clipping, shader implementation, composition and backend interaction are not independently eliminated. The [Qt software adaptation docs](https://doc.qt.io/qt-6/qtquick-visualcanvas-adaptations-software.html) say unsupported features may be ignored; the [Qt ShaderEffect docs](https://doc.qt.io/qt-6/qml-qtquick-shadereffect.html) specifically describe software backend limitations for that type, not a definitive diagnosis of RectangularShadow.

The comparison retains a positive effect precondition; it reports **SKIP** rather than accepting equality of absent effects. Without visible pixels there is no validated enabled/disabled shadow, variation, or original/adapted shadow fidelity. Existing tests verify Island shadow parameters and selected game-mode policy, and Convex `Shape.layer.enabled` for compositor flag/zero opacity; `MultiEffect` blur, actual shadow color/alpha and the Convex host's separate effects are still PENDING. The shadow-on probe's original failure was a missing positive precondition, not a proven visual regression.

A safe second offscreen run with `MYARCH_QT_BACKEND=default` (omits the forced `QT_QUICK_BACKEND=software`, retains no real display/Wayland/D-Bus environment) produced the same white standalone effect and skip. The effective graphics backend was not identified, so this is not evidence of GPU comparison. No Xvfb/Weston/cage executable was found on PATH during the bounded check; no compositor or SDK was installed, and no live session was touched. A genuinely disposable compositor or proven isolated GPU renderer remains a prerequisite for effect comparisons. No reference PNGs were published because no shadow result met the positive condition; existing fill comparisons are synthetic in-memory captures, not screenshots of the laptop session.

## Reliability and readiness

The test now resets simulated Theme, Constants, compositor and power policy after each test, even on failure or skip, and validates frame hierarchy/geometry and the effect's positive state. It uses an independent positive ordinary-Rectangle control. A nonvisible effect still skips, not passes. The existing runner prints skipped Qt tests and accepts only the known shadow skip. `python -m unittest discover -s tests -v` executed 8 Python tests with zero failures/skips; nested Qt Quick Test reported 25 passed, 0 failed, 1 skipped including setup/cleanup. The original WidgetLoader override warning remains. The same selected QML suite was run once without a forced backend and reported the same 25/0/1; skipped effects remain unvalidated even if the Python harness passes. Both references remain byte-hash checked, and no upstream source was edited.

Convex path equality and shadow-free pixels remain bounded evidence; Island composited fill and tested shadow properties are bounded evidence. Neither temporal equivalence nor Wayland, GPU, raw alpha, full-size/screen composition or actual shadows are established. Both components remain **SUITABLE WITH CONDITIONS** for experimentation, not production.

## Private Wayland Island shadow comparison

The [private Wayland probe](island-wallpaper-experiment.md#private-wayland-validation)
exercises the preserved IslandBackground and ThemedShadow with inert settings
and the adapted IslandBackground under the same geometry, fill, radius,
12-unit blur, 2-unit spread and shadow color. On an equal white backdrop,
each enabled shadow must visibly darken a sample outside its shape. Five
outside samples agree within two red-channel units. Disabling both shadows
restores the white exterior while preserving the gray fill.

The expanded probe reported seven passes each on CPU-backed OpenGL and
Vulkan with zero failures or skips. The original software-only skip still
documents the direct-offscreen precondition. This resolves the sampled
Island shadow portion of V23-07. Real compositor shadows and motion remain
open. The lab preview's shadow defaults are unchanged.

## Private Wayland Convex layer comparison

The private Wayland probe also renders the preserved and adapted ConvexShape
side by side with equal 220 × 86 geometry, fill, shadow color and 12-unit
blur. At the test points outside the path, both enabled layers produce
visible shade. Five samples, including one interior fill sample, match
within two red-channel units. Disabling the layer restores the white
exterior while preserving the gray fill. This is isolated component evidence.
The full Convex host, live compositor policy and animated transition
behavior remain separate.

Qt 6.12 reported eight passes each on private CPU-backed OpenGL and
Vulkan with zero failures or skips. The direct-offscreen suite and preview
defaults remain unchanged.

Next candidate: `IslandLeftPill` has valuable motion but depends on host geometry/target state, `AppState`, `SettingsService`, `HyprlandService`, `AnimatedMinflair`, `Workspaces`, dynamic Loader and a dashboard component. With effects still unvalidated, do not extract it yet. Design an isolated host fixture and dependency/asset provenance first, and obtain reliable effects rendering before broadening this experiment.
