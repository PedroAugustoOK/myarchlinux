# Active development round

- **Round** `straight-bar-pipewire-unavailable-state`
- **Roadmap item** [Straight-bar service pilots](../../ROADMAP.md#development-phases)
- **Status** `Completed`
- **Next actor and action** Codex reviews the differential Qt test deadline against the latest measured durations and adjusts it if justified.
- **Comparison base** `f6d44d467e2354fefecbcecfc96bafb5d932d67f`
- **Work branch** `main`
- **Delivery** `7a628fb17331244ad331c5c0c07bb0269c152f7e`
- **Authorization** Continue the existing opt-in Volume experiment and validate its unavailable state in disposable environments.

> Verifique o estado atual do repositório e retome exatamente de onde o trabalho parou.
> Você tem permissão total para fazer tudo.
>
> Pare somente quando o desenvolvimento somente quando o limite de cinco horas estiver perto de esgotar. Depois atualize o repositório.

## Plan

1. Check default Volume, explicit PipeWire with no private server and
   explicit PipeWire with a deliberately unresolved QML import. Inspect the
   list of device controls and whether the fixture controls appear.
2. If the explicit import failure falls back to the demo, retain that demo
   for the default preview and show the unavailable state with disabled
   service controls in explicit mode.
3. Verify the regression in Qt, repeat the private controls and run the
   repository regression. Record the result and boundaries.

## Last completed round

The experimental Hyprland bar run guide was published in `37de7c3` and
reviewed in `f6d44d4`.

## Result

The [private import failure](../audits/2026-12-04-straight-bar-wayland-host.md#pipewire-adapter-import-failure)
reproduced enabled demo devices in explicit PipeWire mode. The Volume panel
now distinguishes unset opt-in, loaded adapter without devices and adapter
load failure. Three private Wayland cases and the virtual-device PipeWire
write regression passed. The focused Qt suite passed 23 checks and
`qmllint` passed for the Volume panel.

## Review

The published `main` SHA matched the delivery. The Volume state follows
the explicit setting and the actual adapter object. The three private
controls confirmed the intended contents and control availability. The
loaded adapter retained device selection and writes on the private server.

`python -m unittest discover -s tests -v` passed all 24 Python tests, with
166 differential Qt passes and the existing shadow skip, 149 integrated,
26 compact and 23 straight-bar Qt passes. `git diff --check` passed against
the comparison base. The differential suite took 39.824 seconds of its
40-second process deadline, under the concurrent private probes in this
run. Review that deadline before the next longer visual regression.
