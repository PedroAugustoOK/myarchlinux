# Active development round

- **Round** `island-music-artwork`
- **Roadmap item** [V23-04](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `5075c86`
- **Work branch** `main`
- **Next actor and action** Codex selects a bounded V23-07 shadow comparison using the private Wayland route.
- **Delivery** The commit that published this completed round.
- **Authorization** Continue bounded Island Visual v1 laboratory work within the approved scope.

> Continue o desenvolvimento do MyArchLinux. Siga até consumir quase todo o limite de cinco horas.

## Plan and acceptance

Use the preserved MiniMusicWidget artwork contract and the proven private
Wayland fixture. Display a project-authored, fixed cover with aspect crop and
rounded mask when synthetic media and artwork are present. Keep an explicit
software-renderer stand-in and the no-art and no-media fallbacks. Preserve
panel sizing, controls, routes and inert input. Exercise positive and negative
artwork samples on private OpenGL and Vulkan, plus software fallback and the
full suite. Publish the evidence and leave real players and assets out of scope.

## Result and review

Music uses the existing project-authored portrait fixture with the source
aspect crop and radius-16 mask. Missing artwork and no playback use a note
fallback. Qt Quick Software keeps the previous gradient and star for available
artwork. Codex reviewed the fixed source path and existing panel sizing and
transport interactions. [Technical report](../visual/island-control-music-experiment.md#v23-04-synthetic-cover-art).

The private Wayland probe reported six passes for OpenGL and six for Vulkan.
The focused software fixture reported three passes. The full
`python -m unittest discover -s tests -v` run reported 17 Python,
47 differential Qt, 141 integrated Qt and 16 compact Qt passes with zero
failures and the known direct-offscreen software-shadow skip. Preserved source
and tracked historical captures were unchanged.
