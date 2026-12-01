# Active development round

- **Round** `island-system-usage-icons`
- **Roadmap item** [V32-05](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `27fb9ab`
- **Work branch** `main`
- **Next actor and action** Codex reopens V23-06 to correct the reproduced height jump during the incoming pause.
- **Delivery** The commit that published this completed round.
- **Authorization** Continue bounded Island Visual v1 laboratory work within the approved scope.

> Continue o desenvolvimento do MyArchLinux. Siga até consumir quase todo o limite de cinco horas.

## Plan and acceptance

Match the measured device and selector icon boxes with independently drawn
symbols. Reuse the laboratory chevron and preserve card layout and ComboBox
behavior. Verify visible, distinct artwork and selector orientation on
actual Qt keyboard input. Preserve compact popup and device fixture behavior.
Run the full isolated suite and publish the result. Leave source asset parity
and host integration outside this round.

## Result and review

Four independently drawn 14-unit device marks replace the font glyphs.
Storage and GPU share the existing 13-unit navigation chevron with open
and closed states. Codex reviewed the source dimensions, visual samples,
selector behavior and compact popup regression. [Technical report](../visual/island-system-usage-experiment.md#v32-05-icon-refinement).

Qt 6.12 offscreen/software reported eight focused System Usage passes and
three compact popup passes. The private Wayland suite reported seven on
OpenGL and seven on Vulkan. The combined full suite reported 17 Python,
47 differential Qt, 141 integrated Qt and 16 compact Qt passes with zero
failures and the known direct-offscreen software-shadow skip.
