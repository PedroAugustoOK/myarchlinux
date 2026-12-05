# Active development round

- **Round** `straight-bar-launcher-desktop-entries`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** The owner can review the isolated result. A test in the daily desktop session requires separate authorization.
- **Comparison base** `5b901ae95c9716b7f9978b1072c721e5dc7e0a19`
- **Work branch** `main`
- **Delivery** The commit that publishes the result.
- **Authorization** The owner approved reading desktop entries and opening a graphical test app in a disposable Wayland session. The test excludes the Omarchy installation.

> O AppLauncher deve estar centralizado no meio tela, keyboard focused e com pouca interferência do mouse.

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

> Pode.

## Approved plan

- In a disposable Wayland session and XDG profile, list eligible applications
  from approved test desktop-entry paths. Include a harmless graphical test app
  and exercise unavailable, hidden and duplicate entries.
- Verify that search, arrow navigation, Enter and Escape preserve the current
  launcher interaction. Verify that Enter starts the selected test app once
  and that a failed launch leaves the launcher usable.
- Keep the default visual preview on fixtures. The permission covers
  the isolated test profile and session; deployment and the owner's desktop
  integration remain separate.

## Latest published result

The [straight bar and panel audit](../audits/2026-12-04-straight-bar-wayland-host.md)
records the live clock and read-only workspace state, the centered launcher
and the independent tray, IA, Wi-Fi, Bluetooth, Volume and Monitors panels.
All sixteen straight-bar Qt checks passed. The private Hyprland checks used a
single 1280 × 720 output. The [README](../../README.md#run-the-straight-bar-preview)
has the standalone preview command.

The repository regression suite also completed with 19 Python passes and
no failures. [Nested Qt results and the known Island skip](../audits/2026-12-04-straight-bar-wayland-host.md#repository-regression-checks).


## Result and review

- The Wayland host can list eligible desktop entries and activate the selected
  entry in the approved disposable profile. The visual preview and default
  host still use fixtures.
- Three private Hyprland runs verified filtering, arrow navigation, recovery
  from a rejected spawn, a single graphical app window from two Enter events,
  Escape and the bar's reservation. The app remained open when the host exited.
- All 17 straight-bar Qt checks and the three targeted Python checks passed.
  Reviewed the captures and [runtime evidence](../audits/2026-12-04-straight-bar-wayland-host.md#desktop-entry-launcher-in-a-disposable-profile).

The final regression rerun passed 21 Python checks outside the integrated
Qt wrapper and 148 checks in the direct integrated Qt run. The differential
and compact Qt suites also passed, with the known differential shadow skip.
