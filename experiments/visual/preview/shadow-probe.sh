#!/bin/sh
# Short-lived ordinary window; captures only synthetic QML content.
set -u
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir -p "$tmp/imports/Original" "$tmp/imports/Adapted" "$tmp/imports/qs/Core/Components" "$tmp/imports/qs/Core/Services"
cp "$here/../original/IslandBackground.qml" "$tmp/imports/Original/"
cp "$here/../original/ThemedShadow.qml" "$tmp/imports/qs/Core/Components/"
cp "$here/../adapted/IslandBackground.qml" "$tmp/imports/Adapted/"
printf 'module Original\nIslandBackground 1.0 IslandBackground.qml\n' > "$tmp/imports/Original/qmldir"
printf 'module Adapted\nIslandBackground 1.0 IslandBackground.qml\n' > "$tmp/imports/Adapted/qmldir"
printf 'module qs.Core.Components\nThemedShadow 1.0 ThemedShadow.qml\n' > "$tmp/imports/qs/Core/Components/qmldir"
printf 'module qs.Core\nsingleton Theme 1.0 Theme.qml\nsingleton Constants 1.0 Constants.qml\n' > "$tmp/imports/qs/Core/qmldir"
printf 'pragma Singleton\nimport QtQuick\nQtObject { property color bg: "#888888"; property color shadow: "#cc000000" }\n' > "$tmp/imports/qs/Core/Theme.qml"
printf 'pragma Singleton\nimport QtQuick\nQtObject { property int animNormal: 0 }\n' > "$tmp/imports/qs/Core/Constants.qml"
printf 'module qs.Core.Services\nsingleton HyprlandService 1.0 HyprlandService.qml\nsingleton DisplayProfileService 1.0 DisplayProfileService.qml\nsingleton SystemInfoService 1.0 SystemInfoService.qml\n' > "$tmp/imports/qs/Core/Services/qmldir"
printf 'pragma Singleton\nimport QtQuick\nQtObject { property bool hyprShadow: true; property int hyprShadowRange: 20; property real hyprShadowRenderPower: 2 }\n' > "$tmp/imports/qs/Core/Services/HyprlandService.qml"
printf 'pragma Singleton\nimport QtQuick\nQtObject { property bool gameModeActive: false }\n' > "$tmp/imports/qs/Core/Services/DisplayProfileService.qml"
printf 'pragma Singleton\nimport QtQuick\nQtObject { property string powerProfile: "balanced" }\n' > "$tmp/imports/qs/Core/Services/SystemInfoService.qml"
cd "$tmp" || exit 1
timeout 8 /usr/lib/qt6/bin/qmlscene -I "$tmp/imports" "$here/shadow-probe.qml"
status=$?
case "$status" in 11) echo 'GraphicsInfo: OpenGL';; 12) echo 'GraphicsInfo: software; refusing OpenGL-labeled captures' >&2; exit 1;; 13) echo 'GraphicsInfo: other; refusing OpenGL-labeled captures' >&2; exit 1;; *) echo "Probe failed: $status" >&2; exit 1;; esac
# Compare corresponding 200×180 halves; nonzero AE detects a difference.
[ -s shadow-on.png ] && [ -s shadow-off.png ] || exit 1
magick shadow-on.png -crop 200x180+0+0 +repage original.png || exit 1
magick shadow-on.png -crop 200x180+200+0 +repage adapted.png || exit 1
magick shadow-off.png -crop 200x180+0+0 +repage original-off.png || exit 1
magick shadow-off.png -crop 200x180+200+0 +repage adapted-off.png || exit 1
compare -metric AE original.png adapted.png null: 2> equality.txt; equal=$?
compare -metric AE original.png original-off.png null: 2> toggle-original.txt; change_original=$?
compare -metric AE adapted.png adapted-off.png null: 2> toggle-adapted.txt; change_adapted=$?
magick original.png -crop 30x100+10+40 +repage original-margin.png || exit 1
magick original-off.png -crop 30x100+10+40 +repage original-margin-off.png || exit 1
compare -metric AE original-margin.png original-margin-off.png null: 2> toggle-margin.txt; change_margin=$?
if [ "$equal" -ne 0 ] || [ "$change_original" -ne 1 ] || [ "$change_adapted" -ne 1 ] || [ "$change_margin" -ne 1 ]; then
  echo "Shadow controls failed (equality=$equal original=$change_original adapted=$change_adapted margin=$change_margin)" >&2
  exit 1
fi
printf 'Original/adapted difference: '; cat equality.txt; printf '\nOriginal toggle: '; cat toggle-original.txt; printf '\nAdapted toggle: '; cat toggle-adapted.txt; printf '\nExterior margin toggle: '; cat toggle-margin.txt; printf '\n'
cp shadow-on.png "$here/references/shadow-opengl-on.png"
cp shadow-off.png "$here/references/shadow-opengl-off.png"
