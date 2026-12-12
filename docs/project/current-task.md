# Active development round

- **Round** `launcher-responsiveness-measurement`
- **Comparison base** `8dcbeb9`
- **Status** Measurement complete, optimization proposal pending owner direction

> faça os testes e me de respostas

## Plan and authorization

Measure the current application launcher before recommending changes. Compare repeated session catalog reads and isolated synthetic catalogs of different sizes. Measure filtering using the actual QML component and run existing launcher interaction checks. Report methods, limitations and findings without changing the active launcher or launching real applications. Plan published as `16e1937`.

## Results

On the notebook, 20 separate executions of the installed `desktop_entries.py --session list` with the shell process environment returned 11 eligible entries. The median was 243.6 ms, minimum 237.1 ms and maximum 362.8 ms. A repeated 20-run measurement using the test shell environment gave a 242.7 ms median. In a separate 20-run process benchmark, Python startup alone had a 26.0 ms median and Python plus Gio/GioUnix import had a 210.1 ms median. These are overlapping costs, not additive measurements of launcher rendering. The current LauncherSurface clears the catalog and starts this process on every opening. The helper also enumerates eligible apps on activation, but application startup latency was not measured.

With disposable XDG desktop files and ten separate list processes per size, median catalog times were 253.8 ms for 100 entries, 370.0 ms for 1,000 and 1,246.3 ms for 5,000. File creation was outside the timed section. Cache state was warm and apps were synthetic. The first round overlapped other benchmarks. The reported synthetic figures are from the subsequent run.

The actual LauncherPanel ran in offscreen Qt 6.12.1 with software rendering and synthetic records. Across 200 alternating searches for all or no records, total synchronous time was 193 ms for 11 records, 219 ms for 100 and 616 ms for 1,000, corresponding to approximately 1.0, 1.1 and 3.1 ms per change. These averages include QML model and UI updates but exclude real icons, compositor display and physical input. Other stress runs with overlapping load recorded 2,616 ms for 5,000 and 7,652 ms for 20,000. They are not comparable to the isolated runs. Tests of wide and compact launcher, ten rows and activation handling passed, six Qt test cases including setup/cleanup. The active shell and settings were not changed, no real application was launched, and the timing does not establish actual click-to-visible or click-to-ready latency.

## Review and next action

Repeated process startup and catalog reconstruction are the strongest measured optimization candidates. Keep a usable catalog in memory and update it when application entries change, with an explicit refresh/error strategy. Measure first-open and subsequent openings in the real compositor and verify installing, removing and updating desktop entries before claiming an end-to-end improvement. Optimize filtering after profiling with a realistic larger catalog. Do not imply the import benchmark measures the full app-start experience.

## Owner-provided Omarchy study

The owner supplied `App launcher responsivo no Omarchy e Arch Linux.md` in Downloads after the measurements. The study distinguishes Omarchy's menu and its adaptive app grid, describes a long-running shared catalog, metadata-aware search, grouped catalog and icon updates, desktop-entry handling, focus and screen-size tests. Its Omarchy findings are the study author's source inspection, not benchmarks. The referenced `/usr/share/omarchy/shell/services/AppLibrary.qml` and `plugins/dock/AppGrid.qml` were unavailable in this environment, so this review did not independently verify their contents or version.

At `0ebc5e6`, MyArch already has a persistent shell and centered, bounded list, but `LauncherSurface.qml` clears its catalog and launches a helper on each opening. `LauncherPanel.qml` filters only display names. `desktop_entries.py` excludes entries marked `Terminal=true` or `DBusActivatable=true`, and uses Gio to discover and launch eligible desktop files. These are source findings, not evidence that all excluded entries could safely be supported without further implementation. The session test saw 11 eligible entries, not necessarily all installed applications. Flatpak is installed and the inspecting process's XDG data directories include Flatpak export directories. That does not establish coverage in the shell environment or prove individual applications appear.

The study strengthens the recommendation to retain a catalog and refresh it safely while keeping prior results visible. Further candidates are metadata search, correct desktop-entry coverage, icon refresh, and focus and scaling checks. Compare Quickshell DesktopEntries against Gio in an isolated profile before choosing an implementation, including XDG precedence, Flatpak, terminals and D-Bus activatable entries. Measure actual opening and launch latency before and after. A grid or new shortcuts would be a separate design choice. No code, application settings or live launcher were changed by this review.
