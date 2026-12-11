# System theme architecture review — 2026-12-11

This is the historical audit. Subsequent owner-authorized implementation and
current behavior are recorded in the [theme system guide](theme-system.md).
Source inspection used repository revision `6fecbb69ca73eb6790942d58d4b14c058f81fbac`;
the review plan was published in `743b5b9`. The installed shell, palette helper,
Nautilus extension and theme definitions matched that revision on the notebook.
The installed Neovim color module also matched. No real theme switch was made.

## Current data flow

1. Six dark palettes and their semantic fields are embedded in
   [DesktopTheme.qml](../../../../experiments/visual/straight-bar/appearance/DesktopTheme.qml#L5).
   Each includes a restricted Colloid icon variant and a preview identifier.
   Most shell surfaces bind to the singleton, but not every color does.
2. [shell.qml](../../../../experiments/visual/straight-bar/shell.qml#L31)
   restores the current theme and wallpaper from `desktop.ini` at startup.
   Selecting a theme immediately updates the singleton and stores the selected
   theme and wallpaper, including the wallpaper per theme, then starts the
   helper. Concurrent requests are serialized within this shell process and a
   later request is coalesced. This is not a global cross-process lock.
3. [apply_theme.py](../../../../experiments/visual/straight-bar/apply_theme.py#L100)
   validates four required colors and the icon name, generates Nautilus CSS,
   publishes four colors to `terminal-colors.json`, generates Foot colors,
   attempts to retint open Foot PTYs, invokes Hyprland and sets GNOME dark mode
   and icons when a D-Bus session is present. Individual file replacements are
   atomic; the complete sequence is not an atomic transaction.
4. The Nautilus extension watches the generated CSS, reloads a display-local
   provider and keeps the old provider on CSS parse error. It uses a priority
   above GTK's user priority: it does not edit the user's GTK stylesheet, but
   conflicting user CSS may not win in Nautilus. The prior isolated Wayland
   tests are described in [nautilus.md](nautilus.md#verification).
5. New Foot processes receive the generated foreground, background and
   selection background only if their configuration includes the generated
   file. An existing user Foot configuration is not modified. Running Foot
   PTYs receive foreground, background and cursor OSC sequences; their selection
   and ANSI palette are not retinted by this helper. The older
   `myarch-foot.py` supports command-line overrides but the current default
   terminal binding resolves through `xdg-terminal-exec` instead.
6. [Neovim](../../../../config/nvim/lua/myarch/theme.lua#L16) watches the four
   color JSON file, derives additional highlight colors and reloads the active
   MyArch scheme. It honors a different user-selected scheme. Hyprland reads
   the same JSON on configuration reload, followed by the user's override;
   the helper also sets border colors immediately via `hyprctl eval`.
7. The active wallpaper is displayed by a Quickshell background layer and is
   remembered per theme. The selection dialog validates an image before applying
   it, but startup reads the saved path directly. Whether an unavailable saved
   image is recoverable without user intervention needs a separate live test.

The GNOME preference reports dark mode to supporting applications; it does not
make every GTK or Qt application use the complete palette. The browser has no
verified palette-specific integration. The greeter is a separate login-session
process and its [view uses fixed colors](../../../../experiments/visual/greeter/LoginView.qml#L21).
The launcher explicitly selects `Colloid` in its shell pragma, while GNOME apps
may use the per-theme folder variant. Portal settings and application behavior
have different scopes; see the [portal Settings interface](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.Settings.html)
and [GTK CSS provider documentation](https://docs.gtk.org/gtk4/class.CssProvider.html).

## Observations and verification

- Read-only inspection of the notebook showed Lavender selected, matching four
  generated JSON colors and Foot's generated include. GNOME reported
  `prefer-dark` and the Lavender Colloid folder variant. Hyprland reported the
  expected active and inactive Lavender border values. One Quickshell, Foot and
  Nautilus process were present. This establishes the observed checkpoint, not
  behavior of every open application or every theme.
- An isolated subprocess test used temporary XDG directories, disabled PTY
  retinting and replaced `hyprctl` with a stub that failed. The helper exited
  with an error, but Nautilus CSS, the four-color JSON and Foot colors had
  already been written, and a new Foot config had already been created. This
  reproduces partial application without touching the notebook's actual
  configuration. Since the UI changes and stores its selection first
  ([shell.qml](../../../../experiments/visual/straight-bar/shell.qml#L513)),
  it may display the requested theme after a failed system application.
  The gallery disables Apply for its current key
  ([AppearanceGallery.qml](../../../../experiments/visual/straight-bar/AppearanceGallery.qml#L18)),
  so a direct retry of that same selection is not provided. Other failure
  stages and simultaneous separate shell processes were not exercised here.
- The active [LauncherPanel.qml](../../../../experiments/visual/straight-bar/LauncherPanel.qml#L98)
  still uses fixed Lavender-like search, selection and result text colors.
  The active `LauncherSurface` constructs that panel; its frame and selected
  row do use the singleton. Other fixed colors exist in the bar and controls;
  some are semantic status colors or fixtures, so they need individual review
  rather than blanket substitution.
- A direct calculation using the W3C sRGB contrast formula on the six declared
  palettes found `foreground/frame` between 12.13:1 and 13.76:1 and
  `muted/frame` between 7.48:1 and 8.23:1. The palette's `border/frame` pairs
  range from 1.98:1 to 2.49:1. `PanelFrame` actually draws its border with
  `accent`, not the `border` field, so this is not a measurement of every
  visible window border. Compare the actual adjacent surfaces and state before
  judging accessibility. W3C's [text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum)
  and [non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast)
  criteria are useful targets, not a claim of complete WCAG conformance.
- `test_straight_bar_theme.py` passed three tests covering output, validation,
  icon fallback and a private PTY; `test_neovim_theme.py` passed its watcher,
  fallback and alternate-scheme test. They do not establish a coordinated
  rollback on downstream failure or full visual acceptance.

## Prioritized proposals

1. **Make failure visible and recoverable.** Separate requested, applying and
   applied state; report which integration failed, allow retry of the same
   theme, and retain a last-known-good result. Validate all generated content
   before publishing. Treat external effects as independently fallible: use a
   reconciliation/retry strategy and record per-integration results instead of
   promising a single atomic transaction across filesystem, D-Bus, PTYs and
   Hyprland. Test failures at each step, rapid changes, restart and concurrent
   requests in isolation.
2. **Finish the current design's palette coverage.** Replace verified fixed
   launcher UI colors with semantic fields, then audit the bar and other active
   surfaces one at a time. Preserve intentional brand and status colors and
   compare all six themes against the approved visual references. Check text,
   focus, borders, disabled and selected states with measured contrast and
   actual screenshots at the relevant display scales.
3. **Define a stable theme contract.** Move definitions from QML into a small
   versioned, validated data format with semantic foreground/background,
   surfaces, borders, status colors, icon selection and optional wallpaper or
   previews. Keep existing six themes and their IDs, migrate `desktop.ini`
   without losing wallpaper associations, and continue writing the existing
   four-color JSON during a compatibility period. Do not execute theme-provided
   scripts or install third-party assets implicitly. This is a proposed design,
   not a selected format or approved migration.
4. **Improve adapters incrementally.** Expand terminal ANSI and selection
   colors only after verifying Foot's current interfaces and preserving custom
   config. Clarify behavior of already-open terminals. Review Nautilus provider
   precedence against user CSS and toolkit changes. Give Neovim more semantic
   syntax/status colors while respecting user schemes. Investigate browser,
   greeter and other GTK/Qt integrations separately; the greeter crosses a
   user/session boundary and must not read private user files indiscriminately.
5. **Build repeatable end-to-end evidence.** Add targeted failure injection and
   startup/persistence tests, a private desktop integration test for actual
   adapters and theme changes, and screenshot/contrast checks of real surfaces.
   Keep physical-seat, multi-monitor and third-party-app acceptance distinct
   from headless or synthetic results. Document rollback and compatibility
   before any deployment.

The pinned [Omarchy theme reference](omarchy-investigation.md) is useful for
studying theme directories, application-specific adapters and staged updates.
It does not imply that MyArch currently supports Omarchy theme packages or that
an upstream change should be imported without separate license and behavior
review.
