# Omarchy 4.6 top bar host audit

The owner supplied `MyArchLinux-auditoria-host-da-barra.md` from the desktop
inspection. The supplied file remains outside the repository and had SHA-256
`701f35e47d2cdf134a8fae58993d3e7706be7dc84826995974a30f58ed1ba226` when read.
The inspection reported Omarchy 4.6.0-1 with Hyprland 0.57.2-12 and Quickshell
0.3.2.r7.g2b4501a-15. The latter two are Omarchy builds. The notebook review
checked public source and documentation without accessing the desktop session.

- **Desktop observation in the supplied study:** on one active output at
  scale 1, `hyprctl layers` reported one `omarchy-bar` surface on `Top`, and
  `hyprctl monitors` reported a 26-unit top reservation.
- **Public source verified in this review:** Omarchy 4.6.0 binds a `BarPanel`
  delegate to each Quickshell screen, anchors a top bar to the top and both
  sides, and assigns `surfaceThickness` to the exclusive zone. It explicitly
  sets the layer to `Top`. [Output binding](https://github.com/omacom/omarchy/blob/1b37ae97a9c2f52ed8ad156182f6b6505175d10e/shell/plugins/bar/Bar.qml#L1855-L1866),
  [reservation and anchors](https://github.com/omacom/omarchy/blob/1b37ae97a9c2f52ed8ad156182f6b6505175d10e/shell/plugins/bar/Bar.qml#L1958-L1985),
  [layer](https://github.com/omacom/omarchy/blob/1b37ae97a9c2f52ed8ad156182f6b6505175d10e/shell/plugins/bar/Bar.qml#L2125-L2126).
- **Documented API:** Quickshell exposes anchors, an explicit exclusive zone,
  layer and keyboard interactivity on `PanelWindow`. The Quickshell revision
  examined in the report documents `None` as the default keyboard focus.
  [PanelWindow](https://quickshell.org/docs/v0.3.2/types/Quickshell/PanelWindow/),
  [Wayland properties](https://quickshell.org/docs/v0.3.2/types/Quickshell.Wayland/WlrLayershell/),
  [keyboard property](https://github.com/quickshell-mirror/quickshell/blob/2b4501a282689792b62e94f3fb30d8f512324fe6/src/wayland/wlr_layershell/wlr_layershell.hpp#L107-L108).
- **Pending runtime evidence:** keyboard focus after a click, release of the
  reservation on exit, fractional scaling, fullscreen, and output hotplug.
  The report describes downstream Hyprland patches for pointer dragging and
  output removal. The single-output observation cannot establish those
  behaviors on upstream builds.

The first local runtime proposal is one output at scale 1, using the existing
26-unit design and synthetic content. The [prepared round](../project/current-task.md)
records the acceptance checks and approval boundary.
