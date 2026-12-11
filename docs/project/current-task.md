# Active development round

- **Round** `install-greetd`
- **Roadmap item** [Graphical login](../../ROADMAP.md#development-phases)
- **Status** `In progress`
- **Comparison base** `453b8ef2d5a65d1746193f99165c6a7151c7fb2c`
- **Work branch** `main`
- **Authorization** The owner requested installation and configuration of greetd.

> Intale e já configure o GreetD.

## Plan

- Install Arch's greetd and Cage, deploy the greeter and session assets, and configure the dedicated account and keyboard.
- Validate real PAM and the graphical greeter on a spare VT while preserving tty1, the existing desktop and SSH. Verify rollback and logind power authorization.
- Enable greetd on startup after verification. Record the exact state and recovery steps.

[Previous round](https://github.com/PedroAugustoOK/myarchlinux/blob/453b8ef/docs/project/current-task.md).

## Installed checkpoint

- Installed Arch packages greetd 0.10.3 and Cage 0.3.1. The greetd
  system account runs the graphical greeter from a root-owned snapshot at
  `/usr/local/share/myarchlinux/experiments/visual`. The snapshot includes
  the MyArch Hyprland session and bar, including wallpaper fixtures.
- Configured `/etc/greetd/config.toml` to use tty3, the Brazilian
  keyboard and the selected notebook account. Enabled greetd as the display
  manager for the graphical boot target. The local
  `/etc/systemd/system/greetd.service` keeps tty1 available and conflicts
  with getty on tty3. `systemctl show display-manager.service` confirmed
  that the local unit is loaded.
- A separate transient greetd instance started on tty3. The logind greeter
  session, Cage and Quickshell processes are running. The user's existing
  tty2 desktop and tty1 console remain available. A physical authentication
  and Hyprland handoff is awaiting the owner. The startup unit has not been
  exercised by reboot, and logind authorization for power controls is pending.
- Recovery over SSH is `sudo systemctl disable greetd.service`, then
  `sudo systemctl stop myarch-greetd-trial.service`. To restore the vendor
  configuration and unit, copy
  `/var/backups/myarch-greetd/config.original.toml` to
  `/etc/greetd/config.toml`, remove the locally created
  `/etc/systemd/system/greetd.service`, and run
  `sudo systemctl daemon-reload`. Ctrl+Alt+F1 reaches the original TTY.
  Preserve the existing snapshot until it is reconciled with subsequent
  repository changes.

## Greeter design correction

> Precisamos arrumar algumas coisas.
> 1- Remova aquela borda branca em volta, a borda branca da foto do design era apenas exemplo.
> 2- O botão de desligar faz aparecer três opções em texto totalmente horríveis. Com o design péssimo e fora de lugar. Faça ter uma animação onde aparece os outros ícones para cada opção.

- Remove the light frame and fill the display with the dark background.
- Replace the power text buttons with animated, accessible icon controls and keep confirmation and keyboard navigation.
- Verify normal and compact layouts and deploy the revised greeter to the installed snapshot without interrupting the session.

### Design correction result

- Removed the light frame and filled the screen with the dark background.
  The power icon expands horizontally into restart and shutdown icons.
  Focus and hover states, accessible names, Escape and two-step confirmation
  remain available. The compact and keyboard Qt tests and isolated greetd
  protocol test passed.
- Copied the revised view into the installed root-owned snapshot and checked
  it against the repository. The greetd service is active. Its journal reports
  that the user authenticated and opened a PAM session on tty3. The revised
  view will load when the greeter is next opened. Shutdown and restart
  authorization remains untested.

## AppLauncher redesign

> Deixei na pasta de Downloads um novo design no AppLauncher, bem minimalista.
> Deixe os ícones do colloid aparecendo antes do nome. A lista deve ser vertical e mostra os primeiros 10 da lista.

- Follow the supplied sharp reference and the current MyArch palette, with a search field and a vertical list showing up to ten entries.
- Keep Colloid icons, the complete searchable catalog, keyboard navigation and application activation. Test compact layouts and the live launcher entry point.

### AppLauncher result and verification

- Implemented the owner's sharp reference using the current MyArch palette.
  The vertical catalog shows up to ten rows, with Colloid-resolved icons
  before application names. Additional results remain reachable by scrolling
  and arrow keys. The frame contracts when fewer results match and fits
  compact screens.
- The straight-bar suite passed ten Python entries and 44 Qt cases, including
  a fifteen-entry catalog, ten-row viewport, keyboard scrolling, search,
  desktop activation and icon fallback.
- Updated the installed root-owned runtime snapshot, reloaded Quickshell
  and opened the launcher layer in the current Hyprland session.
  [Owner reference](../visual/straight-bar/launcher/reference.jpg).

## Theme investigation and shell borders

> Note que nossos temas devem funcionar de forma parecida com os temas do Omarchy. Veja no repositório dele como ele faz.
> Além disso nossas janelas e designs do Quickshell deve ter uma borda visível que nem as janelas do hyprland.

- Inspect the current Omarchy theme source and record its theme format, selection, integrations and relevant differences from MyArch.
- Give the shared Quickshell panel frame and bar a visible theme-colored border, verify the existing surfaces and deploy the change to the running session.

### Theme investigation and border result

- Inspected Omarchy revision `e828d50c00739abde15ceeb8d783971447ce324f`.
  Recorded its theme directories, generated application files, active
  state, per-theme backgrounds and update flow, together with the current
  MyArch differences. [Investigation](../visual/straight-bar/themes/omarchy-investigation.md).
  Cross-application theme application remains future implementation.
- The shared panel frame and the straight bar now draw a two-pixel
  theme-colored border. The same component covers the launcher, status
  panels, appearance windows and OSD. Tests check the frame, bar and
  palette changes. The straight-bar suite passed 10 Python entries and
  45 Qt cases.
- Updated the root-owned live runtime files and verified the running
  Quickshell reported a successful reload.

## Integrated desktop themes

> Implemente essa intefração de temas, e refine o máximo que puder.
> Leve o tempo que for, fique de olgo na janela de cinco horas do plano.

- Integrate the existing six palettes with Hyprland and Foot, apply them on startup and theme selection, and preserve the existing theme and wallpaper choices.
- Remember wallpapers per theme and keep the existing user-selected wallpaper when migrating old settings.
- Verify selection, persistence, failure handling and the normal session entry points in isolated tests before updating the installed runtime.

### Integrated theme checkpoint

- The six existing palettes now update MyArch surfaces and Hyprland
  window border colors. The shell serializes theme application and
  reports an application failure in the theme picker.
- The wallpaper is saved per theme. On the first switch, the old
  wallpaper is associated with the previous theme. Returning to it
  restores the image. Themes without a chosen image use their desktop color.
- The Super+Enter binding starts Foot with the selected foreground,
  background and selection colors while preserving its other configuration.
  These options apply to newly opened terminals after the new Hyprland
  configuration is loaded. Running terminals and other Foot entry points
  are not retinted. GTK, browser, editor and external theme package support
  remain pending.
- In an isolated Labwc and Hyprland session, selected two themes, checked
  Hyprland border values, restored a per-theme wallpaper and verified the
  Foot arguments. The straight-bar suite passed 45 Qt cases and ten Python
  entries. The theme helper regression test passed. The installed runtime
  reloaded on the notebook and generated the current palette. A future
  Hyprland session will use the new Foot binding.

## Desktop theme research and implementation

> O que já poderia ser implementado do tema agora? Faça um pesquisa profunda, crie um plano de ação e execute.
>
> Fique de olho na janela de cinco horas.

- Research current Foot, GTK, portal and browser theme interfaces and inspect existing notebook settings.
- Improve terminal theme coverage with user-owned configuration and live updates where supported, preserving existing configuration.
- Apply the current dark appearance preference through supported desktop settings and validate what the installed portal exposes.
- Validate theme changes, error handling and restart persistence in isolated environments. Publish findings and update the live runtime.

### Research and implementation results

- The Omarchy source and current Foot, GTK, desktop portal and Chromium
  documentation were reviewed. Findings and the remaining application
  boundaries are recorded in the [theme investigation](../visual/straight-bar/themes/omarchy-investigation.md).
- Foot now reads a generated MyArch color include for direct and desktop
  launches when no existing Foot configuration is present. Existing user
  configurations are preserved. The helper retints available running Foot
  PTYs using foreground, background and cursor OSC sequences.
- Installed the Arch GTK portal backend. The notebook portal's Settings
  interface reports the dark preference. Applying a MyArch theme publishes
  that preference through GSettings. Individual applications determine
  whether to use it.
- The isolated Hyprland test covered theme selection and per-theme wallpaper
  restoration. Tests verified Foot config generation, preservation of
  existing configuration, and OSC output through a private PTY. The
  straight-bar suite passed. The current notebook theme was applied and
  Foot's configuration check passed.
- Full GTK, browser and editor palette integration and external themes
  remain pending. The current mechanism changes only the dark preference for
  supporting applications.

## Screenshot and screen recording

> - Prints: o Omasnap faz a captura e permite selecionar região ou janela e editar a imagem. A tecla Print Screen abre a captura. Por padrão, as imagens vão para ~/Pictures/Screenshots.
> - Gravação de tela: o Omarchy usa o GPU Screen Recorder como backend, com o slurp para selecionar uma região. O atalho Alt + Print Screen abre as opções de gravação e também serve para pará-la. Os vídeos vão, por padrão, para ~/Videos/Screenrecordings.
>
> Vamos implementar isto. Pesquise, implemente, revise, não cometa erros.

- Review upstream Omasnap and recorder behavior and install the required packages using their normal packaging.
- Bind Print to the screenshot editor and Alt+Print to a MyArch recording control that selects a region or monitor and stops only its own recording.
- Verify cancellation, failed starts, concurrency, recording finalization and paths in isolated tests. Check the live session and publish the outcome.

### Screenshot and recording result

- Installed Omasnap from the upstream Omarchy packaging recipe and the
  Arch recorder and selection dependencies. Added Print and Alt+Print
  bindings, a themed recording options panel, a single-recording controller
  and on-screen status. The [capture guide](../visual/straight-bar/capture.md)
  records versions, sources, operation and recovery.
- Reviewed the changes and tested cancellation, concurrent starts, errors,
  output paths and keyboard interaction. Omasnap's upstream CTest passed.
  A private Hyprland instance mapped the Omasnap overlay and recording
  surfaces. Actual notebook recordings were inspected: focused monitor with
  H.264 hardware encoding and AAC, and a selected logical region at 150%
  scale. Physical pointer interaction and annotation are not yet verified.
- Updated the installed runtime and reloaded the session. Next action: the
  owner can press Print to check selecting a region or window and editing,
  and Alt+Print to check selecting a region and stopping the video. The
  existing greetd power-action acceptance remains separately pending.

## Hyprland configuration error correction

> corrija o erro do hyprland na tela agora.

- Authorization: correct the current on-screen error and prevent recurrence
  within the existing installed session. Comparison base: `be87a47`.
- Inspect the displayed error and installed configuration permissions,
  reload the readable configuration, and verify the overlay and bindings.
  Document a safe update and recovery procedure and publish the results.

### Hyprland configuration error result

- The physical display showed `cannot open .../hyprland.lua: Permission
  denied`. The installed file and all parent directories were readable or
  traversable by the session user. A transient read during the earlier
  direct installation is likely, but was not independently traced.
- `hyprctl reload` returned `ok`; a fresh screen capture confirmed that the
  error overlay disappeared. The active compositor still reports one
  Print and one Alt+Print binding. No session restart was needed.
- The [capture guide](../visual/straight-bar/capture.md#verification-and-recovery)
  now describes atomic deployment and recovery. Next action: owner acceptance
  of screenshot selection and recording remains pending, as does the
  separately tracked greetd power-action check.

## Owner's new design collection

> Adicionei uma pasta zipada com todos os novos designs la dentro. Extraia e reformule TODOS os designs. Leve o tempo que for.

- **Authorization:** the owner requested extraction and redesign of every
  surface represented in the supplied archive. Comparison base: `ae7b0f2`;
  work on `main`. The archive contains nine image references covering
  Bluetooth, Wi-Fi, volume, notifications, system resources, themes, power
  and session actions, and package installation.
- Inspect and preserve each supplied reference; map its depicted states to
  the existing project-owned QML components and distinguish live features
  from fixture-only prototypes. Update all represented designs without
  regressing existing keyboard interaction, desktop integration or themes.
- Validate relevant QML tests and inspect rendered previews for each surface;
  document coverage, intentional limitations and results. Publish checkpoints
  as work progresses and retain the pending physical acceptance checks.

### Owner reference redesign result and review

- Extracted all nine images and compared their states with the current QML.
  The originals remain locally in Downloads because examples include names
  and device identifiers. The [redesign index](../visual/straight-bar/redesign-2026-12/README.md)
  maps every image to a synthetic capture, actual service boundary and known
  differences.
- Updated shared sharp controls and the represented Wi-Fi, Bluetooth,
  volume, notification, resource, theme, energy, session and package
  surfaces. The notification banner accepts sender-provided progress.
  The existing light/automatic theme variants, grouped concurrent banners,
  live system monitor, energy controls and package transactions remain
  unimplemented; their sample UI is not presented as working integration.
- The isolated straight-bar run passed 17 Python and 47 Qt cases, including
  keyboard controls at compact sizes and progress rendering. Nested Hyprland
  verified shell startup and existing theme, wallpaper and recording flows.
  Reviewed synthetic renderings and replaced the notebook runtime files
  atomically; the running shell IPC and theme layer responded.
- Next action: the owner can visually review the running panels and the
  fixture [captures](../visual/straight-bar/redesign-2026-12/README.md).
  Physical screenshot and recording selection, and the separate greetd
  power-action acceptance, remain pending.

## Exact implementation of the new window designs

> Implemente os novos designs de forma exata nas janelas que já criamos.

- **Authorization:** refine the existing windows against the owner's nine
  extracted references, using the established sharp variant and active theme
  colors. Comparison base: `4264bda`; work on `main`.
- Compare each reference state with its current QML and rendered preview;
  correct layout, proportions, typography, icons, hierarchy and interaction
  states without replacing real values with reference samples or breaking
  existing integrations. Preserve the distinction between fixture and live
  surfaces.
- Exercise keyboard navigation, existing service adapters, compact layouts
  and theme changes. Inspect rendered comparisons and deploy the verified
  windows to the running notebook; record remaining differences honestly.

### Window design implementation and review

- Refined the existing radio panels, volume, notification cards and banner,
  theme picker, energy and session fixtures, resources and package fixtures
  against the supplied sharp references. Adjusted geometry, typography,
  action placement, selection, separators and thumbnail proportions.
  The theme picker applies a clicked palette and reduces its height when
  filtering; the fixture-only Wi-Fi diagnostics remain accessible via Ctrl+D.
- The [redesign index](../visual/straight-bar/redesign-2026-12/README.md)
  contains updated fixture captures, including details, expanded and quiet
  states. Active theme colors and real data are retained; light and automatic
  theme modes are informational only, while resource, energy, session and
  package features remain fixtures. Concurrent smart-banner grouping remains
  unimplemented. The result is not claimed to be pixel-identical.
- `python -m unittest discover -s tests -p 'test_straight_bar_*.py' -v`
  passed 17 Python tests and 47 Qt cases. The isolated nested Hyprland
  startup and existing theme, wallpaper and recording flows passed. The
  full 37-test suite reported three failures, two errors and three skips:
  missing ImageMagick affected three capture tests; one Island test expected
  Noto Sans and another Island compact focus test failed. These are separate
  from the straight-bar suite and remain unresolved.
- Updated the live runtime with atomic replacements and a temporary rollback
  copy. IPC and live theme, Wi-Fi, Bluetooth and volume layers opened and
  closed successfully. Next action: the owner can review the actual windows
  and the fixture captures; physical visual acceptance remains pending.

## Monitor window and scale verification

> Adicionei o novo design da janela de monitores. Implemente, configure, não cometa erros.
>
> Além disso verifique se o tamanho das janelas correspondem com a escala aplicada do monitor.

- **Authorization:** implement the supplied monitor design and verify shell
  window sizing against output scale. Comparison base: `c72dd1a`; work on
  `main`. Keep the established sharp variant and active palette.
- Inspect current monitor data, controls and persistence, then implement the
  reference layout while preserving real output identification, keyboard
  access and truthful control availability. Investigate and correct scaling
  or fitting defects found in existing shell surfaces without altering the
  owner's monitor settings during verification.
- Test display selection, scale application, error and cancellation paths,
  and geometry across integer and fractional scales in isolated sessions.
  Validate the installed live window, document evidence and limitations,
  deploy the reviewed changes and publish the result.

### Monitor redesign result and review

- Rebuilt the monitor window around the owner's sharp reference, retaining
  real display names, theme colors, keyboard navigation and the existing
  scale draft. The [monitor guide](../visual/straight-bar/monitors/README.md)
  records a synthetic capture, the source image checksum and the live versus
  preview control boundary. Resolution, refresh rate and orientation remain
  read-only in the live window; scale applies only for the current session.
- Installed official Arch `brightnessctl` 0.5.1-3 and integrated a live
  internal-display slider with the existing asynchronous backlight backend.
  Reads and writes are serialized, failures are shown, external displays are
  excluded, and multiple internal outputs disable the unmapped control. The
  active graphical seat successfully wrote the existing brightness value;
  an actual brightness change still needs owner acceptance.
- The straight-bar suite passed 18 Python tests and 48 Qt cases. An isolated
  nested Hyprland test checked 13 panels and the launcher at 100%, 125%, 150%
  and 200%, including compact fitting, window pixel ratios, queued brightness
  requests with failures and retry, and a rotated second output. The live
  output remained at its observed 100% scale throughout. Visual inspection
  confirmed that the deployed window reads the real monitor and brightness.
- Next action: the owner can adjust brightness and inspect the panel at the
  physical seat, then select a scale if desired. Physical multi-output sizing
  and brightness acceptance remain open; a reload restores configured scale.
- Recovery: the pre-deployment runtime files are in the root-owned temporary
  directory `/tmp/myarch-monitor-backup.xeOoZ2` until reboot or temporary-file
  cleanup. To restore them, copy its five files into
  `/usr/local/share/myarchlinux/experiments/visual/straight-bar/` with root
  permissions and touch the restored `shell.qml` to reload the shell. The
  comparison base `c72dd1a` also preserves the prior tracked sources; installed
  files can differ from tracked sources, so it is not a substitute for the
  temporary runtime backup. The added `brightnessctl` package is independent.

## Monitor header actions

> Vamos fazer um pequeno ajuste na janela de monitores. O botão de aplicar deve aparecer somente quando o usuário fizer alguma modificação. Além disso ele deve aparecer na mesma altura que texto "Monitores". A mesma coisa para o botão de descartar."

- **Authorization:** place Apply and Discard on the monitor title row, visible
  only while the selected monitor has pending changes. Base: `1137e5b`; work
  on `main`. Keep existing immediate brightness behavior and scale semantics.
- Verify clean, pending, applied and discarded states, keyboard focus and
  compact layout in the preview and live adapter. Deploy the tested change to
  the notebook, preserve rollback and publish the result.

### Monitor header actions result and review

- Moved Apply and Discard into the title row and show them only when the
  selected output has a pending draft. After either action, focus returns to
  that output's tile. Immediate live brightness changes still require no Apply.
- The isolated preview suite passed all 48 Qt cases, including clean, pending,
  apply, discard, header alignment, keyboard focus and compact geometry. The
  live panel was deployed and opened without pending actions; monitor settings
  were not changed. The isolated multi-scale Wayland test was not repeated: its
  temporary extracted Labwc dependency is no longer present after reboot.
- Next action: the owner can choose a different scale to review the two header
  actions and discard or apply it. For rollback, the previous installed panel
  is in `/tmp/myarch-header-backup.3RQGcf/MonitorPanel.qml` until temporary-file
  cleanup or reboot; restore it with root permissions to
  `/usr/local/share/myarchlinux/experiments/visual/straight-bar/` and touch
  `shell.qml` there. The prior tracked source is also preserved in `1137e5b`.

## Monitor panel alignment and motion

> Tirei uma print do resultado, veja para poder acompanhar as mudanças.
>
> Não precisamos do texto "Alterações pendentes neste monitor".
> A posição dos botões de "aplicar" e "descartar" ficaram ruim, podiam ser mais para direita, alinhando com o cinza de baixo, assim como o texto "Monitores" já está alinhado.
> Sempre que a janela muda de tamanho assim que o texto aparece, ou quando os botões aparecem ela recarrega de forma bruta. Isso soa muito invasivo, como podemos melhorar para uma maior fluidez e conforto?

- **Authorization:** refine the installed monitor panel against the owner's
  screenshot. Base: `3dd7e49`; work on `main`.
- Remove the pending message, align the header actions to the right edge of the
  monitor tile, and avoid unnecessary window resizing. Preserve actionable
  error messages and use restrained transitions for necessary height changes.
- Verify header alignment, no geometry jump in clean and pending states,
  keyboard focus, compact fitting, feedback and live deployment. Record
  verification and recovery and publish the completed result.

### Monitor panel alignment and motion result

- Reviewed the owner's screenshot and aligned Apply with the right edge of
  the display tile. Removed the pending and routine success text; scale and
  backlight errors remain visible. The header keeps a stable height, buttons
  fade over 140 ms, and necessary live height changes ease over 180 ms.
- The isolated preview suite passed 48 Qt cases, covering exact alignment,
  steady preferred height when editing, compact geometry, keyboard focus and
  error feedback. A private nested compositor verified the same layer and
  dimensions while staging and discarding scale; 13 panels and the launcher
  also passed geometry checks at 100%, 125%, 150% and 200%. The nested shell
  emitted a Quickshell build-versus-Qt version warning; no crash occurred.
- Deployed both changed runtime files and visually checked the clean panel on
  the notebook. The previously staged 125% draft was cleared by reload, and
  the live scale remains 100%. Next action: the owner can stage 125% again to
  review the transition and decide whether to apply or discard it.
- Recovery: the root-owned temporary directory `/tmp/myarch-motion-backup.pPCF2N`
  contains both previous runtime files until reboot or cleanup. Restore them to
  `/usr/local/share/myarchlinux/experiments/visual/straight-bar/` with root
  permissions and touch `shell.qml`; the tracked prior source is `3dd7e49`.

## Nautilus installation and live theme integration

> Agora vamos instalar e configurar o nosso file manager, o Nautilus.
> Ele deve seguir as cores do tema ativo, ao aterar o tema ele deve seguir em tempo real, sem delay e sem precisar reiniciar.
> Veja como o Omarchy fazia.

- **Authorization:** install and configure Nautilus as the file manager and
  match the active MyArch palette in already-open windows, without restarting
  the application for theme switches. Base: `820b679`; work on `main`.
- Inspect Omarchy's implementation, Nautilus and GTK behavior and existing
  user configuration. Implement a minimal project-owned live integration;
  preserve existing settings, use Colloid where available, and configure an
  appropriate file-manager entry and shortcut.
- Test palette generation, live updates and errors in isolation, then validate
  a real open Nautilus process without changing the user's chosen theme or
  closing their windows. Document dependencies, scope, recovery and evidence,
  deploy the verified integration and publish the result.

### Nautilus installation and live theme result

- Installed official Arch Nautilus 51.2-1 and nautilus-python 4.2.0-1 and
  their dependencies. Configured the directory handler, Colloid icons and a
  single Super+E binding. Package defaults include the xdg-user-dirs session
  target link. The [guide](../visual/straight-bar/themes/nautilus.md) records
  the prior settings, dependencies and recovery.
- The inspected Omarchy helper changes GNOME mode and icons, not the complete
  Nautilus palette. A project-owned extension watches the atomic MyArch color
  file and updates a Nautilus-only GTK provider without a process restart;
  unrelated user GTK stylesheets remain untouched.
- The straight-bar suite passed 18 Python tests and 48 Qt cases. In a private
  D-Bus and nested Wayland session, a real Nautilus window kept the same process
  and window identity through three changes using the real theme helper.
  Final screenshot-based observations ranged from 0.220 to 0.282 seconds
  including test overhead. An invalid stylesheet preserved the previous colors.
  The live window opened with the active theme; the owner's
  selected theme was not switched for testing. Exact zero delay is not claimed.
- Next action: the owner can use Super+E and switch themes with the Nautilus
  window open to review the appearance on the physical session. The installed
  runtime files match the repository and the guide describes rollback.

## Per-theme Colloid folder colors

> temos como configurar para cada tema ter sua própria cor de pasta? o tema colloid tem cores diferentes para pastas, tem como implementar?

- **Authorization:** associate Colloid folder colors with the MyArch themes,
  including live updates in the open Nautilus window. Base: `b7c208d`; work on
  `main`. Preserve the existing Colloid installation and user configuration.
- Inspect upstream variants, licensing and current icon resolution; prepare only
  the required variants in isolation and map the existing six palettes to
  suitable colors. Use the established theme application flow and safe fallback.
- Test exact theme mapping, missing variants and live folder repaint in a real
  isolated Nautilus process; verify the installed current theme, document
  provenance, recovery and any limits, and publish the reviewed work.

### Colloid folder colors result and review

- Mapped the six palettes to five upstream color variants and the existing blue
  Colloid. Generated the variants from pinned upstream source in isolated
  staging and installed 15 new user icon directories without overwriting the
  original themes. Each carries the GPLv3 license and provenance notice.
  The [guide](../visual/straight-bar/themes/nautilus.md) lists exact colors,
  dependencies, side effects, fallback and recovery.
- The theme helper validates the requested icon theme and its folder asset,
  selects it through GNOME settings and falls back safely. This setting can also
  affect other GTK apps; the Quickshell launcher remains explicitly Colloid.
  The live Lavender folder was verified with the same Nautilus process.
- The straight-bar suite passed 19 Python tests and 48 Qt cases. A real private
  Nautilus window repainted Lavender and Aurora folder pixels during three
  theme changes without changing process or window. Observed tests took
  0.831–0.848 seconds including screenshot processing. An invalid stylesheet
  retained its previous palette. The owner can review all six colors physically.
- During early test development a private D-Bus service inherited the real
  home and changed the session icon preference temporarily. The prior `Colloid`
  value was restored. The test now configures D-Bus activation before starting
  any clients and verifies both the private D-Bus daemon and dconf service's
  private home before writes; the successful repeated test left the real
  setting unchanged.
- The installed runtime backup is `/tmp/myarch-folder-backup.lgXxoO` until
  reboot or cleanup. Next action: switch themes with Nautilus open and review
  the selected folder colors. The guide records exact rollback procedures.

## Hyprland configuration layering research

> Vamos começar a produzir nossos arquivos hyprland.
> Vamos fazer assim como o Omarchy e criar nosso arquivo padrão de configurações, e depois o arquivo que será carregado do usuário. Em camadas.
> Pesquise e me diga como vamos fazer isso.

- **Round:** HYP-01. **Status:** Authorized research; implementation is not
  authorized by this research request. **Next actor:** Codex, publish the
  evidence and proposal. Comparison base: `e1c517b`; work on `main`.
- Inspect the current MyArch session, the existing user file, the installed
  Hyprland version, official documentation and pinned Omarchy source. Verify
  precedence, rebinding and module reload in an isolated compositor.
- Publish a proposed file layout, migration plan, ownership and precedence,
  limitations and evidence. Preserve all existing configurations and the active
  session; leave product implementation for a subsequent explicit request.

### HYP-01 research result and review

- Inspected Hyprland 0.57.2-4, MyArch `e1c517b`, the current greetd startup
  path and the existing separate user Hyprland file. Inspected Omarchy source
  at `70a1063c4f0184e467b6dc121ae8bf58cebb4a40` and the relevant Hyprland
  documentation. The [research record](hyprland-layering.md) separates the
  observed behavior from the proposed default and user layers.
- The [isolated Wayland probe](../../tests/wayland/hyprland_layers_probe.py)
  passed option ordering, duplicate bindings and unbind, automatic reload,
  missing optional user file and runtime-versus-file precedence. The final
  `hyprctl configerrors` was empty. It used private HOME, XDG and Wayland
  sockets with inaccessible D-Bus addresses, signature-checked extracted
  Labwc and the render node. No physical compositor configuration was changed.
- **Status:** research completed and proposal ready for owner review. The
  proposed first increment preserves the current greeter entry point and the
  existing user `hyprland.lua`; it does not yet define all settings. Live theme
  updates can currently override file-defined border colors until reload, and
  monitor scale remains session-only. **Next actor:** owner, review the plan;
  implementation is a separate future request.

## HYP-02 — Layered defaults and replaceable applications

> Vamos fazer isso.
> As configurações que enviei são as configurações padrões do hyprland versionadas em vários arquivos. Em cima delas vamos fazer as binds do MyArch.
> Já gostaria de deixar aqui algumas coisas:
> Fechas janela: Super + W
> Abrir file manager: Super + F
> abrir navegador: Super + Shift + B
> abrir music player: Super + Shift + M
> abrir editor de texto: Super + Shift + N
> janela cheia: Super + F
> janela flutuante: Super + T
>
> Os aplicativos padrões tipo browser, editor de texto, aplicativo de musica, file manager, terminal  e etc deve não podem ser hardcoded, e sim facilmente substituíveis por uma janela no quickshell que ainda vamos criar.

- **Authorization:** implement the supplied split Hyprland defaults, MyArch
  bindings and replaceable application choices. Base `dffc7ba`; work on `main`.
  The original `Super+F` conflict is resolved by the owner's clarification below.
- Inspect the supplied archive and installed versions; preserve source provenance
  and the user's files. Normalize invalid Lua headings and module interfaces,
  retaining the supplied settings and separating the MyArch overrides.
- Implement a documented, user-editable application selection contract that a
  future Quickshell surface can use. Respect existing Foot, file manager and
  browser preferences; handle missing music/editor choices without guessing.
- Load project defaults, MyArch integration and optional user overrides in
  order. Keep the current greeter entry point and theme/monitor behavior,
  resolving conflicting bindings with explicit unbinds. Test isolated startup,
  reload, settings, bindings, launcher roles, missing/invalid user config and
  theme integration before an atomic, reversible live deployment.
- Record the owner's shortcut decision, evidence, recovery and next action;
  publish and verify the remote. Do not install or select an unrequested music
  player or editor.

### HYP-02 shortcut clarification

> Sem querer colei um código de texte meu na resposta de sua pergunta. Releve.
>
> File Manager = Super + Shift + F
> Tela cheia = Super + F

- **Owner decision:** use Super+Shift+F for the file manager and Super+F for
  fullscreen. No unrelated pasted test code was used. Continue HYP-02.

### HYP-02 implementation and review

- Implemented and published the eight supplied modules, MyArch bindings,
  current-theme border restoration, optional user override and configurable
  desktop-entry application roles in `0c2ee04`. The source archive hash and
  adaptations, including valid Lua headings and removing inaccessible
  hardcoded example applications, are recorded in the defaults README.
  The Hyprland BSD license accompanies the derived modules.
- Created `~/.config/hypr/myarch.lua` and
  `~/.config/myarchlinux/default-apps.json` without overwriting user files.
  The existing `~/.config/hypr/hyprland.lua` was preserved. Foot, Nautilus
  and Helium resolve through the user's XDG defaults; music and text editor
  have no configured defaults and report a message until selected. Installed
  official `playerctl` 2.4.1-5 for the supplied media-key bindings.
- The private [layered Hyprland test](../../tests/wayland/myarch_hyprland_config.py)
  passed default values, all requested bindings, Quickshell and monitor panel,
  theme restoration, user precedence, rebind, auto-reload, invalid-file error
  and recovery, and a single startup. Three private application-launch tests
  passed all five roles, XDG fallback, explicit desktop-entry selection and
  invalid/missing choices. The straight-bar suite passed 19 Python and 48 Qt
  cases. No physical keyboard acceptance has been performed.
- Deployed with the existing greetd path, created a private backup and verified
  installed files, unique bindings, application resolution, Quickshell IPC and
  empty `hyprctl configerrors`. The supplied automatic monitor rule changed
  the active scale from 100% to 150%; restored 100% for this session. A reload
  will use the supplied automatic rule again. The [guide](hyprland-configuration.md)
  records the limitation, application contract and rollback.
- **Status:** implemented and reviewed; physical acceptance and music/editor
  selection remain open. **Next action:** the owner can test the shortcuts and
  choose applications; a future Quickshell window can edit the existing JSON.

## Neovim IDE and MyArch themes

> Vamos agora configurar nosso editor de texto/IDE, o NeoVim.
> Qual configuração vamos usar? Quero algo compatível com os temas que estamos criando e que se comporte como IDE.
> Deixei um documento de como o Omarchy faz na pasta de Downloads.

- **Authorization:** install and configure Neovim as the user's editor/IDE,
  informed by the supplied Omarchy document, with the active MyArch colors.
  Base `4037540`; work on `main`. Preserve existing user data and configuration.
- Inspect the supplied document, dependencies and current destination, and
  use LazyVim/lazy.nvim with a small project-owned configuration, Neo-tree and
  Lua development tools. Record upstream versions and licenses; do not run
  Omarchy restoration scripts or copy its machine-specific links.
- Integrate the existing MyArch palette and live theme changes without touching
  other editors. Prepare an editor desktop entry and select it through the
  existing configurable application interface, preserving unrelated choices.
- First install and test in a private Neovim/XDG profile: startup, plugin
  restoration, Neo-tree, search, LSP/formatting and theme updates. Then deploy
  without overwriting existing user config, verify the actual shortcut's target,
  document dependencies, limitations and recovery, and publish the result.

### Neovim result, review and next action

- Chose LazyVim/lazy.nvim with the Neo-tree extra, based on the supplied
  document and upstream documentation. Added a project-owned MyArch color
  scheme and the starter's Apache-2.0 attribution. The versioned lockfile
  identifies 33 plugins; the separate [guide](neovim.md) records the source
  revisions, package versions, usage, customization and recovery.
- Installed the official Neovim, search, parser, Lua language tools and Nerd
  Font packages. Installed an editable configuration and pinned plugin data
  without replacing an existing Neovim configuration. Selected a hidden MyArch
  desktop entry as the editor, leaving unrelated application choices intact.
  The entry launches through the selected terminal, currently Foot.
- A private XDG profile passed `:Lazy! restore`, live atomic palette replacement,
  invalid-palette fallback and alternate-scheme preservation. Neo-tree, the
  search picker, completion plugin loading, Lua LSP and a real stylua format
  were exercised. Four default-application tests and the Neovim theme test
  passed; the installed profile loaded the Lua parser and attached the LSP.
  All 33 installed plugin Git revisions matched the lockfile and copied parser
  query symlinks resolved. The actual launcher resolves to the new desktop ID.
- Review: no Omarchy machine-specific configuration or third-party assets were
  copied. Parser and native binary downloads are additional to the plugin
  lockfile. Physical appearance, shortcut interaction and completion candidate
  selection have not been verified. The XDG text default resolved to the new
  entry after desktop registration; no MIME file was explicitly edited.
- **Status:** implemented and verified within the scopes above.
  **Next action:** the owner can press Super+Shift+N, try Space+E and change a
  MyArch theme while Neovim is open; review appearance and any missing language
  support before adding language-specific tools.

## Neovim IDE extras

> revise na internet os extras para podermos melhorar e transformar em IDE. Se achar algo legal e adc.

- **Authorization:** research and add useful Neovim/LazyVim IDE extras.
  Comparison base `7817555`; work on `main`. Preserve local customization,
  current theme integration, existing plugin revisions and user files.
- Review current upstream LazyVim extras and Qt tooling against this repository's
  QML, Python, shell, JSON and documentation workloads; distinguish features
  already present, language servers, debuggers, optional dependencies and
  automatic downloads. Prefer Arch-packaged tools when available.
- Prepare a bounded selection: Python and structured-data language support,
  Python debugging, project task execution and Qt's QML language server where
  verifiable. Preserve the user's LazyVim-managed metadata when merging extras.
- First install and exercise changes in a private XDG profile, including live
  theme, real LSP, formatting, debugger or task execution where applicable,
  and failure handling. Deploy only tested changes to the notebook; document
  capabilities, limitations, versions and reversible recovery. Review and
  publish the result with exact next action.

### IDE extras result, review and next action

- Inspected the current official LazyVim extras and Qt language-server
  documentation. Search, completion, diagnostics and Git indicators were
  already present. Enabled Python, JSON, YAML, DAP and Overseer extras; added
  Qt's existing QML language server and explicit Python formatting. The
  [Neovim guide](neovim.md) records sources, commands, dependencies and limits.
- Installed Arch's Pyright, Ruff, debugpy, JSON and YAML language servers and
  shfmt. Their Node.js and other package dependencies were installed normally.
  Mason is not configured to install duplicate selected servers or adapters.
  QML uses the existing Qt 6 server with automatic CMake calls disabled.
- In a private XDG profile, the Python, JSON, YAML and QML LSPs attached;
  Python definition navigation and QML document-symbol requests succeeded.
  Python and shell formatting worked. Overseer reported success and failure
  for separate tasks; debugpy stopped at a breakpoint and continued to exit.
  The MyArch theme remained active. The separate theme and default-application
  tests passed. The real profile attached Python and QML servers, and all 42
  plugin revisions matched the lockfile.
- Preserved LazyVim's local news metadata and existing extras, saved copies of
  the three edited configuration files, and added only absent plugin and parser
  data. No user source files or project build settings were changed. QML module
  resolution beyond the isolated sample, physical interaction and rendering
  remain unverified. Schemas and parser/native components can require downloads.
- **Status:** implemented and reviewed within the described scope.
  **Next action:** open a fresh Neovim instance, try a Python breakpoint with
  Space d b / Space d c and a project task with Space o o; check QML completion
  and diagnostics in the actual Quickshell sources before refining import paths.

## System theme architecture review

> Agora vamos revisar as formas como os temas do sistema do funcionam e como podemos melhorar ele.

- **Authorization:** inspect the existing system-theme behavior, research
  relevant interfaces and recommend improvements. Comparison base `6fecbb6`;
  work on `main`. This is a read-only system review and documentation round;
  proposals are not implementation decisions.
- Trace theme definitions, selection, persistence, startup, application to
  Quickshell, Hyprland, Foot, GTK/Nautilus and Neovim, and wallpaper behavior.
  Inspect actual installed files and active state without changing them.
- Review upstream interface documentation and relevant existing tests; verify
  important hypotheses in an isolated environment where practical. Distinguish
  evidence, inferred risks and pending physical acceptance.
- Record a prioritized improvement plan with migration and compatibility
  considerations, update the handoff, and publish the reviewed findings.

### Theme review result and next action

- Mapped the six embedded palettes, persisted selection and wallpaper,
  serialized shell helper, Hyprland, Foot, GTK/Nautilus, icon and Neovim
  adapters. Compared installed source files and read the active theme state
  without changing the owner's theme. The [review](../visual/straight-bar/themes/system-review-2026-12-11.md)
  records source revision, observations, limitations and upstream references.
- Reproduced partial application by failing Hyprland in a private XDG profile:
  the helper reported failure after publishing the other files. Source review
  found that the UI saves the requested choice before helper completion and
  cannot directly retry the current choice. Found fixed colors in the actual
  launcher and measured representative palette contrasts, with distinctions
  between the palette border token and the actual panel border.
- The theme helper's three tests and the Neovim theme test passed. The live
  Nautilus, Foot, QML and multi-monitor behavior was not retested physically.
  No user settings or runtime theme files were modified. No implementation
  proposal has been approved merely by this audit.
- **Status:** review completed. **Next action:** discuss or authorize the first
  bounded improvement: recoverable theme application with per-adapter status,
  direct retry and isolated failure-injection tests; retain current theme IDs
  and visual design during that work.

## Theme system improvements

> Faça tudo, leve o tempo que for.

- **Authorization:** implement the five prioritized improvements from the
  preceding system-theme review, including their investigation and verification.
  Comparison base `55c65fa`; work on `main`. Protect existing user settings,
  wallpapers, applications and desktop session; retain the six existing IDs.
- Make theme application recoverable with explicit requested/applying/applied
  state, per-adapter results and retry, safe serialization and preservation of
  last-known-good state; exercise partial failures and rapid changes privately.
- Introduce a validated, versioned declarative palette contract and migrate the
  six existing themes without losing settings; preserve the four-color legacy
  output and avoid executing theme-supplied code or installing assets.
- Finish theme coverage in current shell surfaces and improve terminal, Neovim
  and Nautilus adapters while honoring user settings. Investigate feasible
  browser, GTK/Qt and greeter integration separately before applying any change.
- Verify unit, private Qt and real nested-session behavior, recovery, wallpaper
  persistence, multi-scale colors and relevant failure paths. Record actual
  coverage and limitations. Deploy tested changes safely to the notebook,
  preserving custom configuration, provide recovery and publish the result.

### Theme improvements checkpoint

- Added a versioned JSON catalog, generated validated QML data, a validated
  user catalog, and semantic terminal colors while preserving the six IDs and
  legacy four-color JSON. User catalogs cannot replace built-in IDs or execute
  theme code. Invalid saved themes are not written over automatically.
- The helper validates output, locks concurrent writers, reports adapter status
  and restores prior files and desktop settings on reported failures. The shell
  keeps the previous selection until success, supports retry and coalesces rapid
  requests. These are compensating actions, not a guarantee against crashes or
  external processes changing state during a switch.
- The launcher and several active shell controls use palette tokens, with
  status colors separate from intentional brand colors. Foot now receives
  selection and 16 ANSI colors; Neovim reads optional extended semantic colors
  and retains the previous four-color fallback. Nautilus respects user GTK CSS.
- Implemented an optional minimal shared greeter palette; the dedicated greeter
  process validates it and falls back to its original design. The opt-in and
  system directory have not yet been installed on the notebook.
- Private tests passed: failure injection, serialization, Foot config and PTY,
  Neovim live updates, Qt preview, six nested-Hyprland theme captures, custom
  theme restart, rapid switches and retry, four output scales, Nautilus live
  recoloring and personal CSS precedence, and the greeter protocol and power
  UI. More review, documentation and safe deployment remain in progress.

### Deployment preparation

- Confirmed installed runtime files and the user Neovim theme still match the
  prior baseline; an installed test fixture differs and will be preserved.
  A private Hyprland run proved that exchanging staged runtime directories is
  atomic but does not alone trigger Quickshell reload. Touching the moved old
  `shell.qml` inode triggers reload; the same exchange and touch restored the
  previous directory in the test. Wallpaper restoration survived failure and
  theme changes. No real desktop configuration has been replaced yet.
- Reviewed Chromium's documented theme policy: it controls the browser's
  theme choice and has not been independently verified for this Helium build.
  No managed browser policy or personal browser profile will be overwritten;
  the supported dark preference remains available. Greeter integration exposes
  only validated colors through a single-user, group-readable shared file.

### Theme deployment and review

- Deployed the tested root-owned straight-bar and greeter snapshots by atomic
  directory exchange, preserving the previously installed files in
  `/usr/local/share/myarchlinux/theme-backups/theme-20261211-v7xalxgn/`.
  The user Neovim colorscheme was backed up under
  `~/.local/state/myarchlinux/backups/theme-20261211-v7xalxgn/`; its original
  matched the previous baseline before replacement. A differing installed test
  fixture was preserved. The [theme guide](../visual/straight-bar/themes/theme-system.md)
  describes exact recovery and the exchanged backup semantics.
- Created `/var/lib/myarchlinux/greeter` as the session user with group
  `greeter` and mode `2750`, and the user-owned opt-in file. The published
  palette contains only colors with mode `0640`; a read test as `greeter`
  succeeded. No private home access was granted. Greeter protocol, live
  palette replacement, malformed palette and power UI passed privately; a
  physical greetd login with the new colors remains to be checked.
- The live shell reloaded without restarting Hyprland. IPC reported Lavender
  successfully applied to all configured adapters, including the greeter;
  the full and compatibility palettes matched, Foot configuration validation
  passed, and Hyprland reported no configuration errors. All 22 installed
  runtime files and the user Neovim module matched the reviewed sources.
  The existing Nautilus process still has the old extension loaded and needs
  one close/reopen for the new user-CSS priority; live recoloring already works.
- Verification included 12 theme-helper tests, the Neovim theme test, 50 Qt
  cases, a private greeter protocol and power check, six nested theme captures,
  custom-theme restart, wallpaper restoration, rapid changes, failure/retry,
  exchange/rollback, four output scales and private Nautilus CSS precedence.
  Physical display and browser-specific theme integration remain unverified.
  Chromium's managed color policy would lock browser theme choice; it was not
  installed or written into the user's browser profile.
- Existing Quickshell logs warn that it was built with Qt 6.12.0 while Qt
  6.12.1 is installed. The shell loaded successfully before and after this
  work, but that package compatibility warning is not resolved by theming.
- **Status:** deployed and tested within the described limits. **Next action:**
  owner can switch themes in the real session, reopen Nautilus once to use the
  new CSS precedence, and visually check the next greeter login. Investigate
  the separate Quickshell/Qt packaging warning without disturbing the session.

- The broader repository suite ran 52 tests: three failed, two errored and
  three skipped. The capture comparator errors and stage-40 capture failure
  required absent ImageMagick; the three comparator tests passed with a
  separately extracted private ImageMagick. Stage-40 hardcodes `/usr/bin` and
  was not rerun with a system package. The historical Island compact-focus
  test also failed against an isolated `55c65fa` baseline; the other Island
  preview failure expected Noto Sans but resolved DejaVu Sans on this minimal
  machine, and was also reproduced on the isolated baseline. These are separate
  from the passing straight-bar theme tests.

- A further nested restart test removed the saved custom theme and confirmed
  its stored ID and last palette were preserved until a replacement was chosen.

## Unified system typography

> perfeito, vamos usar essa configuração.

- **Authorization:** implement the agreed IBM Plex Sans UI, IBM Plex Mono
  terminal, Material Symbols Rounded UI icons, Nerd Font symbol fallback,
  Noto Color Emoji fallback and existing Colloid application icons. Retain the
  greeter clock's Liberation Serif design. Comparison base `cff3003`; work on
  `main`. Preserve user configuration and installed fonts.
- Install the official Arch packages, configure explicit Fontconfig fallbacks,
  GTK preferences and Foot without discarding the existing theme include or
  unrelated settings. Keep configurable sizes and use existing baseline size
  unless physical review supports a change.
- Audit Quickshell and greeter fonts; keep their existing Plex/Material visual
  design and remove any unnecessary dependency on the previously installed
  JetBrains face without removing packages. Avoid forcing fonts on webpage
  content or overwriting application-specific choices.
- Verify font resolution, Portuguese accents, Nerd symbols and emoji, real Foot
  configuration and private Qt/Wayland rendering at multiple scales. Deploy
  reversible changes, document actual behavior and recovery, and publish.

### Typography delivery and review

- Installed the official IBM Plex, Nerd Symbols Mono and Noto Color Emoji
  packages and configured the user Fontconfig aliases, desktop settings and
  Foot font include. The original Foot colors include is preserved, along with
  previously installed fonts. Foot's 8-point size is the previous default;
  physical readability is still an owner decision.
- Updated the straight-bar Arch glyph to use the standalone Nerd Symbols face
  and the greeter's fixed-width text to use Plex Mono. The greeter's power
  icons use the existing Material Symbols subset with a previous-symbol
  fallback; its clock retains Liberation Serif. Colloid remains unchanged.
- The live runtime uses atomically exchanged root-owned snapshots; the original
  runtime is saved at
  `/usr/local/share/myarchlinux/typography-backups/typography-20261211-t55n_1hs/`.
  The original user Foot configuration and settings are saved at
  `~/.local/state/myarchlinux/backups/typography-zyeyy4la/`. Installed files
  match the reviewed sources, the live shell IPC reported all theme adapters
  applied, and Hyprland reported no configuration errors. See the
  [typography guide](typography.md) for scope and recovery.
- Three isolated Fontconfig/Pango/Foot tests passed, including Portuguese text,
  one Nerd glyph and a color emoji; the 50-case straight-bar Qt suite passed.
  The greeter protocol passed offscreen and under a private Cage compositor;
  the three-case greeter power test verified both Material glyphs. Twelve theme
  helper tests and the Neovim live theme test passed. A private nested
  Labwc/Hyprland Foot capture rendered the samples correctly at scales 1 and
  1.5; private bar and panel geometry passed at 1, 1.25, 1.5 and 2.
- **Review:** no source/runtime mismatch or affected-theme regression was
  observed in these checks. Font fallback remains application-dependent; the
  bundled Material font is a subset. Existing terminal windows retain their
  loaded font until reopened. Physical readability, glyph alignment and the
  real login screen remain unverified. The previously documented Quickshell/Qt
  version warning is outside this change.
- **Next action:** open a new Foot window using Super+Enter, inspect terminal and
  Neovim readability on the notebook, and check the greeter at the next login;
  adjust the font size only after that review if desired.
- The required full repository suite ran 56 Python tests with three failures,
  two errors and three skips. As in the prior isolated-baseline investigation,
  three capture checks require missing ImageMagick, the historical Island
  compact focus test fails, and its notification geometry expects Noto Sans
  but resolves DejaVu Sans. These are separate from the passing typography,
  greeter, theme and straight-bar checks; no system package was added just to
  change the historical test environment.

## Volume and brightness OSD redesign

> Deixei o design do controle osd de volume e brilho na pasta de downloads.
> Eles devem aparecer sempre que usar os atalhos, mesmo que o volume ou brilho já esteja em 100& ou 0% (para confirmação visual) Além disso substitua o texto "arch" na bar e deixe o ícone do Arch no lugar.

- **Authorization and base:** the owner explicitly requests the reference
  redesign, live shortcut behavior and Arch mark. Base `3a09e94`, on `main`.
  The supplied image matches the already archived OSD reference byte for byte.
- Follow its sharp variant consistently with the established straight-bar
  design: foreground icon, rounded track and handle, percentage and themed
  border/background. Keep the transient click-through surface and error state.
- Route the multimedia shortcut actions through explicit MyArch bindings and
  existing shell services, with a safe fallback if the shell is unavailable;
  show the current result on every successful shortcut, including unchanged
  boundary values. Preserve the existing safe hardware brightness minimum.
- Ensure the installed Nerd Symbols Arch glyph loads even when the running Qt
  process predates package installation; retain accessible menu behavior.
- Test geometry, theming, timer restart, volume and brightness boundaries,
  repeated input, fallback and logo loading in private Qt/Wayland environments.
  Apply reviewed runtime files with recovery, verify the live session without
  changing actual volume or brightness, document physical-seat checks and push.

### OSD delivery and review

- Implemented the sharp owner-reference OSD with themed border, foreground
  icon, rounded level track and handle, percentage and existing accessible
  transient/error behavior. MyArch explicitly overrides five volume/brightness
  multimedia bindings while retaining repeat and locked flags; a helper calls
  the shell controls and falls back to the original commands if unavailable.
  It does not replay a timed-out action with an unknown outcome. An unavailable
  audio or backlight device reports an error when the shell is running.
- Explicitly loaded the installed Arch Nerd Symbols font to replace the text
  fallback with the Arch glyph without removing the clickable menu behavior.
  A focused live crop confirmed the glyph after a verified shell reload.
- Isolated tests covered 0 and 100 with unchanged volume and brightness via
  the actual helper and private shell IPC, real queue and failure/retry paths
  with a fake backlight, muted state, styling, handle bounds, timer restart,
  font family, 50 Qt cases, and output scales 1, 1.25, 1.5 and 2. The private
  layered Hyprland test found one locked/repeating binding per multimedia key,
  user overrides, theme reload and no configuration errors. Three helper tests,
  five backlight tests and 12 theme-helper tests passed.
- Atomically deployed and retained the prior runtime in
  `/usr/local/share/myarchlinux/osd-backups/osd-20261211-hnns1fla/`. The live
  Hyprland reload reported no configuration errors and the five multimedia
  keys are registered. Running brightness-up at the actual hardware maximum
  left the level unchanged and displayed the 100% OSD at scale 1.5. Volume
  boundaries and physical keypresses remain to be checked by the owner.
- **Correction to the previous typography checkpoint:** that round installed
  its runtime files but its live Quickshell had not reloaded them, despite the
  successful theme IPC response. This time an image of the old `Arch` label
  exposed the problem. After directory exchanges, the running process still
  watched `shell.qml` in the earlier typography backup, not the latest backup.
  Notifying that actual watched inode caused logged reload and load success;
  focused live captures verified the Arch glyph and the new OSD. Verify the
  watcher inode and reload log during future deployments rather than assuming
  an exchanged path is watched. The old Qt/Quickshell version warning remains.
- **Next action:** owner tests the actual multimedia keys, 0% and 100% feedback,
  mute, brightness and appearance on the physical notebook. The hardware's
  minimum raw brightness remains protected.
- The complete repository suite ran 59 tests: three failures, two errors and
  three skips, matching the previously recorded historical Island focus and
  Noto Sans expectations plus missing ImageMagick capture checks. The targeted
  OSD, brightness, binding, theme and private Wayland checks passed.

## Consistent OSD level indicator

> Arrume o slider para o mesmo do resto do SO. (Dos dois OSD)

- **Authorization and base:** the owner asks to align both volume and brightness
  OSD sliders with the other system controls. Base `496f800`, on `main`.
- Match the existing square `PanelLevel` used by the volume and monitor panels:
  six-pixel square track, themed progress, and a twelve-pixel square handle
  with frame-colored interior and a two-pixel accent or muted outline. Preserve
  the noninteractive OSD, shortcut behavior, timer, theme and error states.
- Verify both OSD modes and 0/50/100 geometry, muted and theme colors in private
  Qt tests; deploy the reviewed file with a recovery copy and confirm actual
  Quickshell reload using the currently watched inode. Publish result.

### Consistent OSD slider delivery

- Both OSD variants now use the square six-pixel track and twelve-pixel outlined
  handle of the existing Volume and Monitors controls. Their independent OSD
  display, timeout, theme, muted and error behavior remain intact.
- The straight-bar preview passed all 50 Qt cases, including both OSD modes,
  0/50/100 geometry, muted outline and a theme switch. Three shortcut helper
  tests and five backlight tests passed. The installed file was compared to
  its baseline, replaced atomically and matches the reviewed source; its
  predecessor is saved at
  `/usr/local/share/myarchlinux/osd-backups/slider-20261211-1vo7udgv/LevelOsd.qml`.
- The running Quickshell watched the active `shell.qml`; notifying that file
  produced a verified reload and successful load. Hyprland reported no errors,
  theme IPC reported no error, and focused live OSD captures confirmed both
  the volume and brightness indicators use the square styling. Those captures
  used read-only current-level reports and did not change volume or brightness.
- **Next action:** owner reviews both OSD sliders and their multimedia keys on
  the notebook. See the [OSD guide](../visual/straight-bar/osd/README.md) for
  behavior and recovery.
- The first complete-suite attempt was externally interrupted (exit 143)
  during the historical preview. A repeat completed 59 tests with the same
  three failures, two errors and three skips documented in the previous round:
  missing ImageMagick capture checks and the existing Island focus and font
  expectations. The targeted straight-bar tests passed.

## Central menu and system monitor

> Entre na pasta dos novos design e implemente o Design do menu central(Super + alt + space) e  monitor de sistema (deve ter um ícone na bar)

- **Authorization and base:** implement the two supplied December designs and
  their requested live entry points, based on `00e2759` on `main`. References
  are `~/Downloads/NOVOS-extraidos-2026-12-09/menu_central_rounded_sharp.png`
  (SHA-256 `a0115c166cbfe393747974e9bb2d7913e890e9004f76ec51d424d5bf90584bc5`)
  and `monitor_sistema_minimalista_rounded_sharp.png` (SHA-256
  `56d6de0f450d0671cea4a2dfb43aff050357155669eb151a3ebadb51a234cec7`).
  Retain the sharp variant, theme tokens, logical sizing and keyboard use.
- Adapt the existing central Arch menu to the reference hierarchy and expose
  it with Super+Alt+Space as well as its existing bar icon. Connect existing
  launcher, appearance and configuration surfaces. Show unavailable actions
  honestly; do not invent package management, power or lock operations.
- Expose the existing resource design through an additional bar icon. Replace
  fixture readings in the live session with bounded, read-only and on-demand
  sampling of CPU, RAM, root filesystem, network and accessible processes;
  report unavailable GPU/temperature data as unavailable rather than inventing
  values. Do not persist personal process information or run privileged probes.
- Verify filtering, sorting, menu navigation, visual geometry, live sampling,
  panel lifecycle, shortcut routing, theme changes and compact/multi-scale
  behavior in isolated tests. Deploy reviewed files with rollback and verify
  the actual live reload and session; physical review remains separate.

### Central menu and resource monitor delivery

- Reworked the central Arch menu to the supplied sharp hierarchy with themed
  selection, separators, submenu navigation and stable window height. The
  existing Arch icon and the new Super+Alt+Space binding open it. Existing
  live surfaces are connected; unsupported package operations and System
  actions are visibly marked unavailable, with no simulated side effects.
- Added the resource icon to the bar and a centered live resource surface.
  Its unprivileged sampler reads supported CPU, memory, root filesystem,
  network and process data only while the panel is open, without persisting it.
  Process search applies to the top 500 accessible entries; a truncated count
  is indicated. Unsupported GPU usage and temperatures display `—`, including
  the current notebook's Intel GPU usage interface. The standalone Qt preview
  remains explicitly fixture-based. See the [resource guide](../visual/straight-bar/resources/README.md)
  for metric definitions and limitations.
- Isolated tests passed: two synthetic metrics tests; 51 Qt cases including
  menu focus, live snapshot, sorting and search; the private nested compositor
  with synthetic metrics, sampler start/stop/reopen, and panel geometry at
  1, 1.25, 1.5 and 2; and the layered Hyprland test for the new binding, user
  overrides and theme behavior. One real notebook sample took 6.9 ms, a single
  observation rather than a performance guarantee.
- Atomically exchanged the reviewed runtime directories, preserving the prior
  installation at `/usr/local/share/myarchlinux/resource-backups/menu-resource-20261211-i9ylcaon/`.
  Verified the Quickshell reload log, one Super+Alt+Space binding and no
  compositor or theme error. The actual menu and CPU/RAM metrics were visually
  checked, as was the microchip icon. Opening and closing the real resource
  panel started and stopped its sampler. No process details were committed.
  [Central menu and recovery](../visual/straight-bar/central-menu.md).
- A final review set resource labels to plain text so process names are never
  interpreted as rich text. The 51-case Qt suite passed again afterward, the
  updated installed file matches its source, and a second verified shell reload
  and sampler start/stop check passed. The immediately previous version is at
  `/usr/local/share/myarchlinux/resource-backups/resource-text-x7irsd1_/ResourcePanel.qml`.
- The complete repository suite ran 61 tests before the final plain-text
  adjustment and retained the prior three failures, two errors and three skips:
  absent ImageMagick for capture checks, and historical Island compact-focus
  and Noto Sans expectations. Targeted
  new and straight-bar checks passed; the previously documented Quickshell/Qt
  version mismatch warning remains outside this round.
- **Review and next action:** owner checks Super+Alt+Space, the bar icon,
  navigation, live metrics and their visual layout on the physical notebook.
  GPU utilization and the disabled package/system actions require separate
  future implementation; the physical shortcut has not been injected or tested.

## Save the current Codex account as profile 1

> Vamos preparar o cx-switch para salvar essa conta no cx-switch 1

- **Authorization and base:** save the current Codex authentication as the
  private numbered profile 1 for the already installed `cx-switch`; base
  `522bfbc` on `main`. The installed switcher matches `tools/cx-switch`. It
  expects exactly one readable `1.json` or `1-*.json` under the Codex accounts
  directory and replaces the active authentication only when run.
- Verify the current authentication is a valid ChatGPT login without printing
  credentials. Create the missing accounts directory and profile with private
  permissions, refusing to overwrite an existing numbered profile. Do not run
  `cx-switch`, replace the active authentication or commit private data.
- Verify profile integrity and permissions without disclosing tokens; record
  any limitation of a saved credential snapshot and publish the outcome.

### Codex profile 1 delivery

- Created the private accounts directory with mode `0700` and saved the current
  ChatGPT authentication as profile `1.json` with mode `0600`. Verified that it
  matches the active file and is the only profile matching slot 1. No existing
  profile or active authentication was overwritten; credentials are not stored
  in this repository.
- Ran the existing switcher in a temporary Codex home with synthetic credentials
  and a stub executable. It selected profile 1, created a mode-`0600` active
  file and passed the expected arguments to Codex. The actual active session
  was not switched or restarted.
- **Limitation and next action:** profiles are snapshots. The switcher does not
  automatically save later refreshed credentials back to them; update or
  recreate the profile after a verified login if it becomes stale. When ready
  to switch, finish other sessions sharing the same Codex home and run
  `cx-switch 1`. [Recovery guide](arch-reinstall.md#restore-the-codex-account-switcher).

## Register additional Codex accounts

> quero fazer log out nessa e login em outra para salvar no cx-witch 2 e depois outra no cx-switch 3

- **Authorization and base:** prepare and save two additional ChatGPT accounts
  as `cx-switch` profiles 2 and 3 without losing profile 1; base `de6c652` on
  `main`. The owner must personally authenticate each account. Existing slots 2
  and 3 were checked and are empty; profile 1 and the active session exist.
- Provide a safe interactive local workflow that authenticates each account in
  a private isolated Codex home, writes exactly one owner-only numbered profile,
  refuses overwriting existing profiles, and leaves the current session intact.
  The user enters any browser/device authorization code directly on their own
  machine; do not capture or publish codes, tokens or account identifiers.
- Verify the workflow with synthetic credentials and a fake Codex executable,
  including failure, existing profiles and private permissions. Install the
  reviewed helper, then have the owner perform each actual browser login from a
  separate terminal. Confirm numbered files without revealing credentials and
  record any pending owner action.

### Additional profile workflow checkpoint

- Added and installed `cx-add`, which starts `codex login --device-auth` in a
  temporary, private Codex home and saves a successfully authenticated account
  as a private numbered profile without touching the active authentication.
  It rejects existing profile numbers and, when comparable identity information
  exists, an account/workspace already saved under another number. The login
  process is isolated from the current session's D-Bus keyring. An authenticated
  staging directory is retained if importing fails.
- Five isolated tests with synthetic credentials and a fake Codex executable
  passed, covering two distinct profiles, the active-session invariant, existing
  slots, duplicate identity, failed and malformed login, private permissions and
  invalid numbers. No real credentials or device codes were placed in tests or
  repository files. The installed helper matches the reviewed source.
- **Status: waiting for owner authentication.** From another SSH terminal on
  the notebook, run `cx-add 2` and complete the second account's device login,
  then `cx-add 3` and complete the third account's login. Use separate private
  browser sessions and keep device codes in the terminal/browser. Device login
  may need to be enabled for each account or workspace. The owner was asked to
  report completion; profiles 2 and 3 must not be reported as saved until
  checked. [Instructions and recovery](arch-reinstall.md#restore-the-codex-account-switcher).
- The owner replied: “vou fazer isso.” At the last metadata-only check, slots
  2 and 3 were still empty and profile 1 matched the active authentication.
  The installed Codex CLI also accepted the isolated file-based configuration
  and reported a disposable home as signed out. The helper was further isolated
  from the current session's D-Bus keyring, then the five synthetic tests were
  rerun successfully. After the owner's completion message, verify only profile
  presence, structure, permissions and distinct identity without displaying or
  publishing account identifiers or credentials.
- The complete repository suite ran 66 tests before the final D-Bus isolation
  refinement, with the same previously documented three failures, two errors
  and three skips in historical Island and ImageMagick-dependent checks. The
  helper-specific tests passed again after that refinement.

### Profile 2 and cross-account handoff

> adicionei o cx-switch 2. Agora deixe o reposítório pronto para eu poder continuar o trabalho de outra conta.

- The owner completed profile 2. A metadata-only verification found exactly one
  private, structurally valid ChatGPT profile for each of slots 1 and 2 and
  confirmed their identities/workspaces differ without displaying either one.
  The profile directory is private; slot 3 is still absent and remains available
  for the owner's later `cx-add 3` login. No credential or identifier is stored
  in this repository. No active authentication was changed in this handoff.
- **Status: ready for cross-account handoff.** This entry is delivered on `main`;
  the delivering commit in Git history is the checkpoint. No work branch is
  pending. The next session should fetch and check synchronization and local
  changes, then read [PROJECT_STATE.md](../../PROJECT_STATE.md), this active
  round, [ROADMAP.md](../../ROADMAP.md) and the relevant decisions as described
  in [CHATGPT.md](CHATGPT.md#fresh-session-bootstrap). Honor the owner's next
  instruction; if asked to continue, select the next bounded authorized roadmap
  task and publish its plan first. Profile 3 registration remains an owner action
  and does not block unrelated authorized project work.
- Previous relevant state: central menu and live resource monitor are deployed;
  physical visual/keyboard acceptance remains open. The full suite's last run
  had the previously documented three failures, two errors and three skips;
  the recent helper-specific tests passed. Preserve the known Quickshell/Qt
  version warning and all documented recovery snapshots. Do not expose or
  commit authentication files, device codes, personal process data or secrets.
