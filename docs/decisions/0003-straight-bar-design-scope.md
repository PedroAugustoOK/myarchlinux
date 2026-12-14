# Straight-bar design scope

**Status** Accepted by owner direction. This updates the active focus and Quickshell role in [decision 0002](0002-project-principles-and-scope.md).

> Vamos trabalhar somente na bara reta por agora.
> O island deve ser somente para aprender como trabalhar com Quickshell. Estamos entrando na fase de construção do nosso quickshell próprio.
> Ele será baseado nos previews que coloquei na pasta em ~/Downloads/MyArch (Coloque no repo). Por enquanto somente design.

## Decision

The straight bar is the active design track for the project-owned Quickshell
shell. Its [visual reference set](../visual/straight-bar/README.md) comes from
the owner's MyArch previews. Use it to study layout, styling and interface
states. Treat generated dimensions, values and controls as suggestions unless
the owner explicitly confirms them.

The Island laboratory and its evidence remain available for learning how
Quickshell and QML handle rendering, layout and interaction. Island feature
work and the pending compact Wallpaper renderer comparison are deferred.

The current phase covers visual specifications and fixture-based previews
of the straight bar and its separate surfaces. Existing runtime probes are
retained as evidence. Service integration, deployment and changes to the
running desktop are outside the current phase.

The owner subsequently authorized the Arch menu and launcher pilot inside
an isolated Hyprland session. The launcher uses an opt-in disposable catalog.
The scope of this pilot is recorded in the [Wayland audit](../audits/2026-12-04-straight-bar-wayland-host.md#arch-menu-to-launcher-handoff).

The owner later authorized a first usable desktop round covering the live
application launcher, MyArch theme and wallpaper selectors, and initial
Hyprland shortcuts. This extends the standalone MyArch session. The
theme applies to MyArch shell surfaces, and wallpaper selection uses
local images. See the [desktop round](../project/current-task.md) for the
authorization and acceptance checks.

The owner authorized the live application package installer after providing
the sharp and rounded design. This adds official Arch and AUR install routes
to the standalone desktop. The owner subsequently authorized Flatpak with
a live window. The route handles new installations in the user's Flatpak
store, with a reviewed transaction and explicit signed Flathub onboarding.
The [installer guide](../visual/straight-bar/installer-menu/README.md)
records the product behavior and the boundaries of the implementation.
