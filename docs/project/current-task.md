# Active development round

- **Round** `island-isolated-wayland-effects`
- **Roadmap item** [V32-01](../../ROADMAP.md#defect-register)
- **Status** `Completed`
- **Comparison base** `562e3ab`
- **Work branch** `main`
- **Next actor and action** Codex uses the private Wayland RHI route for a bounded Music artwork round.
- **Delivery** The commit that published this completed round.
- **Authorization** Continue bounded Island Visual v1 laboratory work within the approved scope.

> Continue o desenvolvimento do MyArchLinux. Siga até consumir quase todo o limite de cinco horas.

## Plan and acceptance

Stage 46 tested the offscreen QPA directly and observed Qt Quick Software
despite OpenGL requests. Test a different route with the installed Qt Wayland
Compositor as an offscreen server in private user, network and filesystem
namespaces, with an isolated runtime socket, no host display or bus and no
GPU devices. Use only synthetic clients. Try Mesa CPU OpenGL and Vulkan in a
bounded probe. If Qt Quick reports an RHI API and draws the rectangle control,
run mask, gradient and integrated Wallpaper checks before making effect
claims. If the backend fails, record the observed boundary. Publish a
reproduction command and result. This is a laboratory capability check.

## Result and review

Qt 6.12 reported OpenGL (3) and Vulkan (5) in the private client, with five
passes per backend in each of three fresh runs. Positive and negative masks,
the empty layer, gradient, three crop aspects and sampled agreement with the
preserved Minflair card passed. The experiment used no live compositor, GPU
device or user socket. [Reproduction and limits](../visual/island-wallpaper-experiment.md#private-wayland-validation).

The full isolated suite reported 17 Python, 47 differential Qt, 141 integrated
Qt and 16 compact Qt passes, with zero failures and the known direct-offscreen
software-shadow skip. Codex reviewed the source selection, pixel coordinate
mapping, negative controls and isolation before closing V32-01 for the
documented CPU-RHI scope.
