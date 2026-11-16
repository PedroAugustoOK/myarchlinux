import QtQuick
// Modified from Minflair Core/Components/ThemedText.qml, commit d2d47d005932455ba5dadf82d7b7fec48c0d0ad6.
// Source and license: ../README.md and ../LICENSE.
// Experimental equivalent of ThemedText's font and color inputs.
Text { property int customSize: 12; property real fontScale: 1; font.pixelSize: Math.round(customSize * fontScale) }
