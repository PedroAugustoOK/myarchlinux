# Active development round

- **Round** `island-isolated-wayland-effects`
- **Roadmap item** [V32-01](../../ROADMAP.md#defect-register)
- **Status** `Authorized`
- **Comparison base** `562e3ab`
- **Work branch** `main`
- **Next actor and action** Codex checks whether a private Qt Wayland fixture can render a synthetic client with a non-software Qt Quick API.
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
