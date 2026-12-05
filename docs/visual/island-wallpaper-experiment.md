# Synthetic Island wallpaper gallery (stage 31)

For current effect evidence, see [private Wayland validation](#private-wayland-validation).

## Source and scope

The pinned Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6` was inspected statically. `WallpaperSelectorContent.qml` defines a 1008 × 216 gallery, a 38-unit search field, 240 × 162 cards, 16-unit gaps, horizontal ListView and 350 ms OutQuint scrolling. Its filtering is case-insensitive by name, its page navigation moves four positions, and it selects the currently applied wallpaper if present. Its compact initial-scroll calculation hardcodes four cards even though `visibleCards` is configurable. The lab uses `visibleCards` for both calculations; its default remains four. `WallpaperCardDelegate.qml` uses PreserveAspectCrop, an asynchronous Image, an antialiased MultiEffect mask, bottom gradient and selected border/title. ThemedSearchBar and Island focus/routing contracts were inspected. WallpaperManager was inspected only as source: its process, filesystem, cache and real application paths are not imported or run.

The executable lab substitutes eight fixed-ID, project-created fixtures and a local applied ID for all operational services. It does not accept arbitrary fixture image paths. The empty-library text explicitly describes the synthetic library instead of implying a personal directory was searched. The synthetic application signal updates in-memory state and closes the panel. Reopening resets the query and selects the synthetic applied ID. `F8` uses the existing host focus and loader lifecycle in Three-Pill and Single.

## Rendering and limits

The original `MultiEffect`/`ShaderEffectSource` mask and three-stop gradient are retained for compatible Qt graphics backends. A controlled Qt 6.12 offscreen **software** render produced blank image layers with that effect. To make the isolated preview usable, this backend uses separately generated 240 × 162 transparent-corner PNG variants with a precomposited bottom gradient; the source image is center-cropped when these variants are generated. This fallback is not a runtime MultiEffect validation and its two-stop gradient is not pixel-identical to the original. Image-ready fade applies to the original effect path, not the software fallback. The effect path, antialiasing, animation timing and crop on a compatible graphics backend require separate isolated verification. No GPU equivalence is claimed.

The 8 PNGs are mathematical color fields and geometric markers generated for this laboratory, with no third-party image sources. Original sizes are 480 × 270, 270 × 480 and 320 × 320, repeated in a deterministic sequence. `preview/wallpapers/generate.py` records the Python standard-library generation and ImageMagick-derived software variants; ImageMagick is a generation tool, not a runtime dependency. Project-authored fixtures are distributed under the laboratory GPLv3 license. Geist is requested but not bundled. The search glyph is a textual substitute.

Offscreen/software, 1× captures at 1280 × 720 use a dark fixed palette, requested Geist and animations disabled; [initial](../../experiments/visual/preview/references/wallpaper-initial.png), [scroll](../../experiments/visual/preview/references/wallpaper-scroll.png), [search](../../experiments/visual/preview/references/wallpaper-search.png), [empty search](../../experiments/visual/preview/references/wallpaper-empty.png), [empty library](../../experiments/visual/preview/references/wallpaper-library.png), [hover](../../experiments/visual/preview/references/wallpaper-hover.png), [single](../../experiments/visual/preview/references/wallpaper-single.png), and 1× [full detail](../../experiments/visual/preview/references/detail-wallpaper-initial.png) are isolated QML renders. Their contents and selected image were inspected; they do not prove GPU effect fidelity. `capture-wallpaper.sh` recreates the captures in isolated HOME/XDG with an inaccessible D-Bus address.

At widths 320, 640 and 1024 the unchanged 1040-unit capsule extends outside the viewport; geometry tests cover 320, 640, 1024, 1280 and 1920. They do not establish a compact responsive design or the visual overlap policy. The preview window demonstrates Qt focus only; layer-shell/compositor focus remains unvalidated. Additional temporal interruption, complete 12-image, missing-resource and all-corner alpha coverage remain pending. No production wallpaper manager, theme changes, personal directory reads or shell integration are provided.

## Provenance

The GPLv3 Minflair source and notices are preserved unmodified under `experiments/visual/original` and their SHA-256 values are checked by the existing provenance test:

- `Modules/WallpaperSelector/WallpaperSelectorContent.qml`: `58b3d9db4aff852ae3f145cb2382eb0c6e277a38fb54eef099760fbd42ccb9fe`.
- `Modules/WallpaperSelector/Components/WallpaperCardDelegate.qml`: `96bcf177e686dfee5d33c543bf04e639c984389493dbcabe4e1e7ad528764f50`.

The adaptation removes Quickshell process/service imports and operational effects; local fixture IDs, plain Qt search and the explicitly documented software fallback replace them. The previously preserved ThemedSearchBar reference is not duplicated. See [decision 0001](../decisions/0001-visual-reuse-gplv3.md) and [visual assets](visual-assets-and-licenses.md).

## Verification record

Starting state: `main` at `84fd91f44e21453f559bb0b4e3b68792ea18c03a`, clean and synchronized with `origin/main`; the reference checkout matched the pinned revision. Baseline `python -m unittest discover -s tests -v` completed 12 Python tests, with 47 differential Qt passes, one pre-existing shadow-raster skip and 79 integrated Qt passes; the pre-existing WidgetLoader `enabled` property-cache warning was emitted.

After implementation, the same command completed 12 Python tests, 47 differential Qt passes, the same single shadow-raster skip, and 88 integrated Qt passes with no failures; the same WidgetLoader warning remained. The seven capture scenarios plus setup/cleanup reported nine passes and zero failures/skips. Tests send actual key and mouse events, sample a visible fixture pixel against a corner, verify fixed asset IDs, and exercise animated-scroll interruption. These are bounded checks, not proof of every requested scenario or temporal equivalence. `git diff --check` passed. The offscreen effect limitation above remains open.

## Stage 46 — isolated backend assessment (environment blocked)

At project revision `34b4d164132d8ca4a77bb19edb40b44b18dfd8f1`, with the
previously audited Minflair revision `d2d47d005932455ba5dadf82d7b7fec48c0d0ad6`,
the initial official suite reported 17 Python, 47 differential Qt, 138 integrated
Qt and 16 compact Qt passes, no failures, and the known single differential
shadow skip. The nested aggregate is 218, not independent cases. The skip says
the offscreen fixture did not show a shadow; fidelity is unvalidated. The known
WidgetLoader property-cache warning and Wallpaper incubation/context-destruction
messages occurred. No Python tests were skipped.

The installed Qt Quick Test reports Qt 6.12.0. Qt 6's platform directory contains
offscreen, minimal, EGLFS, Linux framebuffer, VNC, Wayland and XCB plugins. Mesa
EGL and the swrast driver files are present, as are other DRI driver files; file
presence does not establish a usable context, implementation or acceleration.
No hardware renderer, GL version, supported RHI APIs or actual Mesa renderer was
established. The previous stage 17 normal-window observation does not prove a
safe headless backend here and was not reproduced against the functional session.

A disposable, synthetic red-rectangle Qt Quick Test was run with a 12-second
process limit. A private user/network namespace and bubblewrap mount, PID and IPC
namespaces exposed `/usr` read-only, a private `/dev`, `/proc`, temporary home,
XDG and runtime directories (runtime mode 0700), and the fixture only. `/run`
and the original home were not mounted; session and system D-Bus addresses
pointed to nonexistent private paths. DISPLAY and WAYLAND_DISPLAY were absent
from the explicitly cleared environment. The separate network namespace also
prevents reaching the original network-namespace abstract Unix sockets. This is
operational isolation for this inert probe, not a general security guarantee.
No GPU devices were passed through. Temporary resources were removed on exit.
The first bubblewrap `--unshare-all` attempt failed creating its loopback netlink
socket; nesting bubblewrap inside `unshare --user --map-root-user --net` worked.

| QPA requested | Scene graph / RHI request | Observed | Control |
|---|---|---|---|
| offscreen | `QT_QUICK_BACKEND=software` | `GraphicsInfo.api=1` (Software) | Red center pixel passed |
| offscreen | `QSG_RHI_BACKEND=opengl`, Mesa software requested | `GraphicsInfo.api=1` (Software) | Red center pixel passed |
| offscreen | same, `EGL_PLATFORM=surfaceless` | `GraphicsInfo.api=1` (Software) | Red center pixel passed |

The numeric enumeration was checked in the installed Qt 6.12
`qsgrendererinterface.h`: 1 is Software, 3 OpenGL. `LIBGL_ALWAYS_SOFTWARE=1`
was requested for all three; because the observed API was Software, no Mesa GL
implementation was demonstrated. The regular rectangle checks an 80-pixel image width and red channel greater
than 0.9 at (40, 40); it is only a basic capture control, not an image, texture,
mask or gradient test. These observations do not
establish why Qt Quick Test used software. A separate isolated `qmlscene` trial
with `QT_QUICK_BACKEND=opengl` exited 134 without an explanatory diagnostic;
its software trial exited 0 but did not produce the expected frame log. Neither
is evidence of effect rendering or a diagnosed driver defect. An isolated missing
fontconfig configuration warning was also emitted. No experiment attached to the
functional X11 or Wayland display or either functional D-Bus.

The mask-positive, mask-negative, empty-layer and gradient controls, integrated
Wallpaper validation, three-aspect-ratio crop checks and original differential
comparison were **not executed** because no compatible RHI path was demonstrated.
There are no new screenshots, hashes, pixel ROIs or effect tolerances to classify;
the existing historical images retain their prior evidence classifications. The
red-rectangle observation is insufficient for the stage 38 A/B/C screenshot
policy and is not evidence of deterministic pixels. No equivalence with Minflair
is claimed. The existing software fallback and historical references were not
modified. This bounded assessment is **ENVIRONMENT BLOCKED**, not proof that no
other isolated setup could work. V32-01 remains open. A future investigation
could first establish a reproducible isolated RHI context using already available
resources, then apply the required positive/negative controls; any additional
installation or desktop access requires separate authorization.

Reproduce the three Qt Quick Test probes with
`python experiments/visual/preview/audit46/probe.py`. The small stage-specific
runner creates disposable fixtures and enforces the isolation described above.
Exit 2 means the prerequisites, controls or candidate backend were unavailable;
exit 0 only means OpenGL was observed and is not effect validation. The separate
`qmlscene` trial was exploratory and is not reproduced by this runner.

Publication was not possible in this execution: `.git` is mounted read-only,
so staging failed when creating `index.lock`; GitHub DNS lookup also failed.
The unrelated pre-existing working-tree changes were preserved. The Stage 46
files remain local and unstaged; after restoring write and network access, review
them, verify `origin/main`, then stage only the Stage 46 files and commit/push
without force. Do not include the unrelated local files.

**Publication update:** The Stage 46 work was subsequently committed in
[`41adfc4`](https://github.com/PedroAugustoOK/myarchlinux/commit/41adfc4) and is
on the published `main`. The technical status of V32-01 remains open.

Final official regression repeated the initial results: 17 Python, 47 differential
Qt with the same one shadow skip, 138 integrated Qt and 16 compact Qt passes,
zero failures and no Python skips. The known property-cache warning and Wallpaper
incubation messages remained. The standalone capability probe is separate and
not included in these totals. `git diff --check` passed; the fallback component,
software capture runner and tracked reference images have no working-tree diff.
All bounded probe subprocesses exited; no experiment was left running.

## Private Wayland validation

The Stage 46 result applies to its direct offscreen QPA route. A separate
server using the installed Qt Wayland Compositor module with a software,
offscreen output provides a private socket for an ordinary Qt Wayland client.
The small fixture uses an XDG shell surface, documented in the
[Qt Minimal QML example](https://doc.qt.io/qt-6/qtwaylandcompositor-minimal-qml-example.html).
The server and client share private user, network, mount, IPC and PID namespaces.
They have temporary HOME and runtime state, invalid bus addresses, a read-only
laboratory mount and no host display sockets or GPU device nodes. OpenGL is
requested with Mesa software rendering. Vulkan is restricted to the installed
Lavapipe ICD. No packages or system settings were changed.

Run `python experiments/visual/preview/audit-wayland/probe.py`. The command
uses Qt Quick Test, Qt Wayland Compositor, Mesa userspace drivers, unshare and
bubblewrap. It verifies the reported backend as well as the rendered controls.
In three fresh runs on Qt 6.12, OpenGL (API 3) and Vulkan (API 5) each reported
five passes with zero failures or skips per run. The controls distinguish an
unmasked red corner, a covered corner, a visible center and an empty layer.
Separate positive and negative gradient samples distinguish the shaded lower
region from the flat green field.

The integrated gallery was compared with the preserved Minflair card delegate
using fixed images, matched color and sizing inputs, and inert QML stubs.
Landscape, portrait and square fixtures exercised the aspect-crop contract.
The tests checked the integrated corner against its nearby backdrop and
compared selected interior and lower-gradient pixels with a 0.07 normalized
channel tolerance. One scene capture per item pair avoids comparing two
separately sampled frames. The harness waits for Loader opacity and image
readiness, and maps nested card coordinates into the captured scene. These
are region checks at scale 1 with animations disabled. They establish the
Wallpaper effects in this isolated CPU-RHI scope and do not establish
whole-image reproducibility, physical GPU behavior, real compositor behavior
or full-frame upstream equivalence. The production code and software fallback
are unchanged.

## Paired Wallpaper card title and border roles

The [paired fixture](../../tests/qml/tst_wallpaper_card.qml) compares
240 × 162 cards with the same fictional title, no artwork and an
inert current index. It checks the pinned
[WallpaperCardDelegate](../../experiments/visual/original/WallpaperCardDelegate.qml)
against the [lab card](../../experiments/visual/preview/panels/WallpaperCard.qml)
under Qt Quick Software.

Both titles use 12-unit centered Geist, bottom and side margins of
12, and matching painted widths. They use ordinary white when idle
or hovered and bold accent when selected. Sampled peak red ink agrees
within ten 8-bit levels. Both borders use radius 16, one unit when
idle or hovered and two accent units when selected. The source idle
border uses the theme role, and its hover uses 35% foreground. The
lab retains its opaque idle and hover colors for review. The empty
artwork input isolates title and border roles from the mask probe.

Qt 6.12.1 offscreen/software reported three focused passes. The
complete isolated suite reported 19 Python, 144 differential Qt,
148 integrated Qt and 16 compact Qt passes with zero failures and
the known software-shadow skip.

## Paired Wallpaper search text and focus

The [paired fixture](../../tests/qml/tst_wallpaper_search.qml)
configures the preserved search control from the pinned
[Wallpaper selector](../../experiments/visual/original/WallpaperSelectorContent.qml#L318)
with its 38-unit height and 14-unit text. The earlier lab input used
12 units. The lab now uses 14 units and retains the shared foreground,
placeholder wording and 14-unit surface radius.

The 1008- and 240-unit allocations keep both fields inside the search
surface after layout. The lab's larger row gap places its field seven
units farther right. It keeps the brighter placeholder and opaque
surface, consistent with the lab Launcher. The source uses the
40% foreground placeholder and translucent secondary surface.

Qt pointer focus and typing `ri` reach the inert source query signal.
The lab filters two in-memory names to the Ridge fixture without
emitting an apply intent. These data have no artwork paths. The
comparison covers the search field and leaves gallery composition,
clear-control geometry and artwork masks to their own evidence.

The Qt 6.12.1 offscreen/software Wallpaper pair reported seven
focused passes. The complete isolated suite reported 19 Python,
148 differential Qt, 148 integrated Qt and 16 compact Qt passes,
zero failures and the known software-shadow skip. Nine disposable
capture checks passed and produced nine valid images.

## Bounded Wallpaper Loader lifecycle diagnostic

The [compact lifecycle fixture](../../tests/compact35/tst_access.qml)
closes Wallpaper at 320 units in three phases. The immediate case
already has a Loader item but lacks a ready selected card image.
The Loader-ready and gallery-ready cases both observe a ready image
in the focused runs. Each closes cleanly and reopens with focus,
an empty query, the synthetic `wall-6` selection and a ready
software image. Query changes and final teardown also pass.

Three focused Qt 6.12.1 software runs reproduced the known
`Cannot create delegate` and `Object or context destroyed during
incubation` pair in the two ready cases. The messages appeared
between the first close-settled marker and the reopened-ready
marker. The immediate case had no such message in these focused
runs. These phases identify a reproducible condition without
establishing the emitting delegate or a functional failure.
The runtime and warning handling retain their existing behavior.

Each of the three focused runs reported five passes. The complete
isolated suite reported 19 Python, 163 differential Qt, 148
integrated Qt and 21 compact Qt passes, zero failures and the known
software-shadow skip.

## Short gallery keyboard bounds

The [compact fixture](../../tests/compact35/tst_access.qml) selects
the last synthetic card, resizes to 320 × 220 and continues using
the keyboard. The fixed gallery height overflowed that scene.
The first height-limited probe also left the selected card outside
the horizontal viewport when the delegate width changed.

The [gallery](../../experiments/visual/preview/panels/WallpaperSelector.qml)
keeps its search region and reduces the cards proportionally
within the host's available height. At 320 × 220 the selected
card is 157 × 106 logical units. The resized selection is measured
from the ListView's current horizontal origin. The card's border
and mask radius follow its resized geometry.

The focused case keeps the complete selected card and title in
view, checks that the bundled software image is ready, exercises
Left, Right and a search, and reports the local `wall-8` intent on
Enter. It passed in both host routes at scale factors 1, 1.25, 1.5
and 2 on Qt 6.12.1 offscreen/software. A disposable 320 × 220
capture showed the selected border, artwork and elided title
inside the shell. The short-window result concerns this software
rendering path.
