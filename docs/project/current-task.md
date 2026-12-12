# Active development round

- **Round** `resource-anchor-power-redesign`
- **Status** Deployed, physical review pending
- **Comparison base** `6394e2d9f875bbfeafcd75cd2c10cf015ab200fe`
- **Previous round** [Stay awake indicator](https://github.com/PedroAugustoOK/myarchlinux/blob/6394e2d/docs/project/current-task.md)

> Faça o ícone de monitor do sistema aparecer do lado direito do relógio, também faça o a janela aparecer em baixo dele, assim como as outras janelas (Wifi, bluetooth etc). 
> Faça o ícone da bateria ser o a mais a direita da bar.
> Refaça o design na janela de bateria com base no exemplo que deixei na pasta de downloads

The owner authorizes moving the resource monitor beside the clock and anchoring its panel below the icon, placing the battery last on the right, and redesigning the energy panel using the supplied sharp reference while preserving functional controls. Previous physical acceptance stays open.

## Plan and acceptance

Use the new Downloads reference, preserve the current theme and live power behavior, and keep controls usable on small screens. Validate icon order, anchored panel geometry, keyboard interaction and power states in isolated Qt and private Wayland tests. Compare installed files with the base, create a verified backup, deploy the reviewed files directly and check live shell IPC and surface placement. Record verification, limitations and recovery.

## Delivery and verification

Placed the resource icon immediately right of the centered clock and anchored
its panel below the icon, clamping the panel within the output. The existing
screen monitor icon remains in the status area. Battery is its last icon when
available. Redesigned the live power panel around the owner's square reference,
retaining the real charge limit toggle, profiles, stay-awake, one-time charge,
readings, error display and history. The reference was copied to
[the power guide](../visual/straight-bar/power/owner-energy-reference-2026-12.png)
with SHA-256 `bee90132c1c008d8676a5d961a94ee19a080e68fef32f9310b5142aebd5200fa`.
The drawing of the charge-limit bar reflects the supported on/off threshold;
it does not claim arbitrary slider support.

The focused Qt cases passed for wide and compact icon positions, battery order
and resource activation. Four notebook power policy tests passed. The private
Wayland geometry suite passed across 1, 1.25, 1.5 and 2 scales, verifying
resource anchoring, bounds and the redesigned panel, and captured a synthetic
energy preview for visual inspection. Labwc and libsfdo were extracted from
packages whose hashes matched the local pacman database, without installation.
The full straight-bar Qt suite had 60 passes and one failure in the previously
recorded Wi-Fi state test. The runtime warns that Quickshell was built for Qt
6.12.0 while Qt 6.12.1 is installed.

The four installed files matched the comparison base and were backed up in
`~/.local/state/myarchlinux/backups/resource-energy-before-o_ltrsgq/`. A staged
copy of the installed straight-bar directory was exchanged atomically. The
previous installed directory remains at
`/usr/local/share/myarchlinux/experiments/visual/.straight-bar-review-54j1nyav/`.
The installed files match source. The live resource layer measured 488 × 620 at
(781, 52), and the energy layer 384 × 342 at (1528, 52). Both were closed
again after inspection. Power IPC remained available, and Hyprland reported no
config errors. No power setting was changed.

For recovery, preserve later changes, compare both directories and exchange
only the straight-bar directory with the saved snapshot using the established
[theme recovery procedure](../visual/straight-bar/themes/theme-system.md#validation-and-recovery).
Trigger the shell reload and verify IPC, resource positioning and power status.
The private file backup also retains the four originals.

The final focused Qt run passed six cases including direct profile, charge
limit and stay-awake requests. A second private Wayland scale run passed after
the profile icons were added, and its synthetic screenshot was inspected.
The complete `python3 -m unittest discover -s tests -v` ran 96 tests in
151.215 seconds with four failures, two errors and three skips. It reproduced
the recorded missing `magick`, Island focus and geometry, and straight-bar
Wi-Fi state failures. The new power interaction and bar position cases passed.

**Review:** The resource panel is positioned below the icon with output-bound
clamping, and the battery is last in the status row. Live geometry and
functional data access were checked. The charging limit remains a supported
switch, with a visual meter for its reported threshold. Physical appearance
and hardware charge transitions remain for owner review.

**Next action:** Review the live positions and energy panel on the physical
display and investigate any discrepancy without discarding the snapshots.

## Owner correction and plan

> o design NÃO segue 100% da imagem.

The owner requests closer visual fidelity. The previous delivery added extra
rows and history to the main surface, omitted the mode group background and
selected outline, and did not reproduce the charge bars and marker. This
corrective work remains in the same authorized round. Match the sharp reference
in layout, proportions, typographic hierarchy and controls, using active theme
colors. Preserve supported actions without implying arbitrary charge thresholds.
Keep supplemental controls accessible outside the main layout. Verify states,
keyboard and compact geometry, capture and inspect an isolated preview, back
up and deploy the corrected panel, then record the physical review limit.
