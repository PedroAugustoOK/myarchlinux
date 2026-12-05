pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.SystemTray

QtObject {
    readonly property var model: SystemTray.items
    readonly property var items: model.values
}
