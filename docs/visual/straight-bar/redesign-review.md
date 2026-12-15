# Straight-bar redesign review

This review covers the project-owned straight bar and its standalone windows
on the [review base](https://github.com/PedroAugustoOK/myarchlinux/commit/438061bd07cde7c8a3b1d1fc577f6c29a559fbca).
The [active round](../../project/current-task.md) records the small compact
capture adjustment found during the review and its delivery revision.

## Automated coverage

A private Qt Quick Test probe opened 22 panels and the launcher in each of
the six curated variants. It checked positive dimensions, containment in the
preview window and closing with Escape from the initial state. The probe ran
at 1100 × 620 and 320 × 220 logical pixels, for 276 surface checks. The
[focused preview suite](../../../tests/test_straight_bar_preview.py) exercises
individual actions, focus and data transitions with separate fixtures.
Each of the 12 configurations also checked focus on package review, return
to search, and the route from shutdown confirmation back to its menu row.

| Curated family | Dark | Light |
| --- | --- | --- |
| Lula | 23 wide and 23 compact | 23 wide and 23 compact |
| Oráculo | 23 wide and 23 compact | 23 wide and 23 compact |
| Veredas | 23 wide and 23 compact | 23 wide and 23 compact |

The contact sheet shows, in reading order, Lula Dark clipboard, Lula Light
Wi-Fi, Oráculo Dark notifications, Oráculo Light power, Veredas Dark capture
and Veredas Light shortcuts. The compact capture menu has enough vertical
room for every action and its caption at 320 × 220.

![Selected compact surfaces across the six curated variants](redesign-review.png)

The [private Wayland runner](../../../tests/wayland/straight_bar_scale_geometry.py)
checks 18 panels and the launcher at scales 1, 1.25, 1.5 and 2, plus output
rotation. Additional private fixture rounds exercised the three installer
routes and the recording controller. The full-suite results and known
Island notification failures are recorded in the active round.

## Repeat the review

1. Start the [standalone preview](../../../README.md#run-the-straight-bar-preview)
   and use the theme gallery to select each light and dark variant.
2. At 1100 × 620 and 320 × 220, open each panel from the central menu, the
   bar or its fixture shortcut. Check that the full panel stays within the
   window and that Escape dismisses its initial view.
3. Exercise the documented actions with their fixture data. Check focus after
   returns, recovery after errors, long localized labels and the difference
   between selection and the currently applied state. For geometry changes,
   repeat the private Wayland runner and record the tested scale and revision.

## Physical acceptance

The notebook runs the 23 reviewed shell files from `e31883a`. The
[deployment record](../../project/current-task.md#previous-round--deploy-the-reviewed-shell-redesign)
links the snapshot and records the live smoke checks.

- The owner confirmed home Wi-Fi and the launcher. Guest portal login and
  institutional authentication still need an available physical network.
  [Wireless review](wireless/README.md#redesigned-wi-fi-window)
- Power, display scaling and brightness need an actual notebook and output.
  Check the active profile, charge threshold, keyboard feedback and hardware
  adjustment at the selected scale.
  [Notebook power](../../project/notebook-power.md) · [Monitors](monitors/README.md)
- Capture still needs physical region and window selection, clipboard paste
  after OCR and recording with the intended audio source. Native notification
  and tray acceptance need representative applications.
  [Capture and recording](capture.md) · [Notifications](notifications/README.md) · [Status tray](status-icons.md#status-tray-refinement)
