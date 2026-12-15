---
name: create-myarch-theme
description: Create, port, or refine a MyArchLinux color theme. Use for light and dark palettes, Omarchy-style theme directories, theme artwork, semantic colors, Foot compatibility, and isolated MyArch theme review.
---

# Create a MyArch theme

Read the [theme authoring guide](../../../docs/design/themes.md) and the
[shell patterns](../../../docs/design/shell.md). Inspect the relevant parts
of the directory resolver and adapters for the requested integrations.

1. Derive the palette from the requested colors, mood, or artwork. For a new
   family, make paired light and dark variants unless the request calls for
   one mode. Keep a recognizable accent and consistent role hierarchy across
   the pair. Use explicit modes and stable directory IDs.
2. Create the theme files in a separate work directory. Specify semantic
   colors for text, quiet text, frame, bar, hover, selection and feedback.
   Define ANSI colors for a complete terminal palette. Add optional assets
   or adapter overrides where the design needs them. Record the source and
   license of any imported colors or artwork and retain notices.
3. Run the repository review from its root with the directory containing the
   variants and an empty output directory.

   ```sh
   python .agents/skills/create-myarch-theme/scripts/review_theme.py /path/to/variants \
       --pair --captures /path/to/review
   ```

   Omit `--pair` for a requested single variant. Resolve parser errors and
   inspect compatibility and contrast findings. Review the bar and launcher
   at regular size, and use the 320 by 220 Wi-Fi captures to check the guest
   portal, hidden-network form and eduroam guide in both modes. Follow the
   keyboard focus through the compact form when controls continue below the
   visible frame. Inspect terminal colors and any requested app or wallpaper
   integration separately.
4. Deliver the variant directories, review evidence, provenance, and the
   integration results that were actually verified. Describe the remaining
   visual or adapter checks. Candidate previews use temporary slots in a
   private Qt process. Changing the curated picker or installed session
   requires separate authorization.
