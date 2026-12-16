#!/usr/bin/env bash
# Rebuild the December 15 notebook session from published sources for comparison.
# No root, deployment, user settings, old themes or generated files.
set -euo pipefail
umask 077
cd -- "$(dirname -- "$0")/.."
base=e31883a9cc9dfd413327b23af282dc373c4e9298
geometry=7db477989fd4ff435713bf7e8e493cf9362950e1
selector=db80e85aef7728d1974470c0800e5b823fa38907
for revision in "$base" "$geometry" "$selector"; do
    git cat-file -e "$revision^{commit}" || { echo "Use a full clone with the December history." >&2; exit 1; }
done

visual=experiments/visual
bar=$visual/straight-bar
stage=$(mktemp -d /tmp/myarch-reviewed.XXXXXXXX)
echo "Private comparison tree: $stage" >&2
git archive "$base" "$visual/LICENSE" "$visual/hyprland" "$visual/preview/wallpapers" \
    "$visual/greeter/shell.qml" "$visual/greeter/LoginView.qml" "$bar" \
    ":(exclude)$bar/tests" ":(exclude)$bar/compact-wireless-preview" \
    ":(exclude)$bar/main.qml" ":(exclude)$bar/run.sh" ":(exclude)$bar/run_nested_pilot.py" \
    | tar -xf - -C "$stage"
for revision in "$geometry" "$selector"; do
    git diff --no-ext-diff --no-textconv "$revision^" "$revision" -- "$bar" \
        ":(exclude)$bar/tests" ":(exclude)$bar/main.qml" \
        | (cd "$stage" && git apply -)
done
# The reviewed installation also marked these three scripts executable.
chmod u+x "$stage/$bar"/{theme_catalog.py,shortcut_inventory.py,appearance/generate_theme_catalog.py}
printf '%s\n' "$stage"
