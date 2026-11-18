# Synthetic Island wallpaper gallery (stage 31)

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
