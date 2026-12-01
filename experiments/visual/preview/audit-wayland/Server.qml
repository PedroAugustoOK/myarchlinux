import QtQuick
import QtQuick.Window
import QtWayland.Compositor
import QtWayland.Compositor.XdgShell

WaylandCompositor {
    id: server
    socketName: "wayland-test"
    useHardwareIntegrationExtension: false
    property var clientSurface: null
    XdgShell {
        onToplevelCreated: (toplevel, surface) => server.clientSurface = surface
    }
    WaylandOutput {
        sizeFollowsWindow: true
        window: Window {
            width: 640
            height: 480
            visible: true
            ShellSurfaceItem {
                shellSurface: server.clientSurface
                onSurfaceDestroyed: server.clientSurface = null
            }
        }
    }
}
