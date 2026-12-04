# Active development round

- **Round** `straight-bar-launcher-desktop-entries`
- **Roadmap item** [Project-owned shell design](../../ROADMAP.md#development-phases)
- **Status** `Prepared`
- **Next actor and action** The owner decides whether to authorize desktop-entry discovery and launch in a disposable session.
- **Comparison base** `5b901ae95c9716b7f9978b1072c721e5dc7e0a19`
- **Work branch** `main`
- **Delivery** Pending authorization.
- **Authorization** The visual launcher and its focus behavior are approved and verified in isolation. Discovering and launching real applications is outside the current authorization. [Approved scope](../decisions/0002-project-principles-and-scope.md).

> O AppLauncher deve estar centralizado no meio tela, keyboard focused e com pouca interferência do mouse.

> Siga com o desensolvimento, só pare quando precisar de mim ou quando o limite de cinco horas estiver esgotando, FIQUE DE OLHO.
>
> OBS: Quando terminar publique e atualize tudo no github

## Proposed next round

- In a disposable Wayland session and XDG profile, list eligible applications
  from approved test desktop-entry paths. Include a harmless graphical test app
  and exercise unavailable, hidden and duplicate entries.
- Verify that search, arrow navigation, Enter and Escape preserve the current
  launcher interaction. Verify that Enter starts the selected test app once
  and that a failed launch leaves the launcher usable.
- Keep the default visual preview on fixtures. The proposed permission covers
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
