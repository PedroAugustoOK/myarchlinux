# Current task — Omarchy-compatible theme format

- **Round** `omarchy-theme-format`
- **Status** Foundation deployed; compatibility work remains
- **Comparison base** `3d38023` on `main`
- **Next actor** Codex: implement remaining compatibility features

## Owner instruction and authorization

> Vamos recriar o formato de tema do Omarchy então.
> Implemente tudo, leve o tempo que for. Não cometa erros, sem bugs e revise tudo no final.

Adopt directory-based `colors.toml`, `preview.png` and `backgrounds/` theme
sources compatible with the documented Omarchy format, including legacy theme
palettes where feasible. Preserve existing built-in and personal JSON themes,
current settings, wallpaper selections, shell design, and the existing theme
adapters with reversible deployment. Discover and validate themes as data,
map their colors to MyArch's semantic and ANSI palette, show real previews and
per-theme images, and make unsupported features explicit. Avoid executing
third-party theme code or modifying Omarchy's installation. Inspect and pin the
upstream format, test real and synthetic themes in isolated environments,
review edge cases, test startup, switching, persistence and failure recovery,
then document compatibility limits. Publish plan, results and recovery,
commit and push without force. No new theme artwork is requested.

The [previous wallpaper round](https://github.com/PedroAugustoOK/myarchlinux/blob/3d38023/docs/project/current-task.md)
remains deployed pending physical review.

## Delivered foundation and review

MyArch now discovers `colors.toml` theme directories in its own user and
installed paths and the documented Omarchy user and system paths. It also
accepts legacy Alacritty palettes, translates semantic and ANSI colors,
selects a first still background when no choice has been saved, reads per-theme
backgrounds and preview images, and keeps JSON themes and saved choices. Light
mode sets the desktop preference and generates both Foot color sections. Theme
files are treated as data and unsupported resources are flagged. Installing a
new directory theme is detected when reopening the theme picker; the active or
in-flight palette remains stable on rescans.

**This is not 100% compatibility.** Video backgrounds, application-specific
overrides, Omarchy templates and icon-palette generation remain unsupported;
existing bundled MyArch themes remain JSON rather than migrated directories.
Color mapping uses fallbacks where the shells have different roles, and exact
visual parity is unverified. These are remaining tasks, not completed work.
No theme artwork or third-party source was imported into the project. See the
[theme guide](../visual/straight-bar/themes/theme-system.md#directory-themes-and-omarchy-compatibility)
and [decision](../decisions/0005-directory-theme-compatibility.md).

- Published plan `359a742`, base `3d38023`; upstream Omarchy reference
  `3f284359768be4dce2bfe0ad23fd92bcfe515d6b`. All 24 official theme directories
  from that revision produced valid mapped palettes; this is a parsing check,
  not a claim of rendered or application compatibility for all themes.
- Five directory-catalog unit tests cover modern/legacy data, invalid input,
  duplicate precedence, images, light mode and unsupported video detection.
  Nineteen focused theme tests passed after the Foot light-mode change. Qt
  checks passed for directory data, existing theme picker, collections, and
  compact/wide layouts.
- A private Hyprland run verified discovery after opening the picker, switch,
  first background selection, restart restoration, JSON compatibility, failed
  application rollback and saved previous wallpaper restoration. A separate
  private geometry run checked dismissal and four scales. These checks do not
  establish physical appearance or behavior of unsupported resources.
- A full suite run during development reported 129 tests, four failures, two
  errors and three skips; the failures match previously documented capture,
  Island and Wi-Fi fixture failures and missing ImageMagick `magick`. The run
  overlapped subsequent bounded edits; focused tests were rerun on the final
  changes. It does not establish a clean full suite.
- The installed originals matched base before deployment and were saved under
  `~/.local/state/myarchlinux/backups/omarchy-themes-1Rpx2zOT/` along with
  private snapshots of relevant settings. Installed files match source;
  live theme and notification IPC responded, theme and wallpaper settings were
  unchanged, and `foot --check-config` passed after the reload.

## Recovery and next action

Compare the saved files against the installed shell and preserve later work.
Restore the saved QML files, `apply_theme.py`, `myarch-foot.py` and
`appearance/DesktopTheme.qml` to the installed straight-bar directory, with
`shell.qml` last to reload. The added `theme_catalog.py` can remain unused.
The saved settings are private historical snapshots: inspect before restoring
because settings may have changed since. No user theme or image folders need
be deleted.

Next: continue compatibility work for animated wallpaper playback and
application-specific theme resources, with explicit supported-format and
safety tests; then broaden real-theme rendering and cross-version coverage.
The owner can review the current palette/preview implementation on the physical
session. Do not label the system fully compatible until those remaining tasks
are implemented and validated.

## Owner-authorized continuation

> Implemente o resto do trabalho restante.

Continue the same round: implement and verify remaining theme-format support,
including animated backgrounds, safe application-specific theme data, template
and icon-palette support, migration of existing built-in themes, and expanded
compatibility coverage. Preserve personal configurations and existing images;
use isolated fixtures and a reversible live deployment. Record tested support
and any remaining limitations precisely. The user has not requested new theme
artwork. Publish this plan before continuing implementation.
