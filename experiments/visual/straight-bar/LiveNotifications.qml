pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.Notifications

NotificationServer {
    id: server

    actionsSupported: true
    persistenceSupported: true
    // History and DND belong to this running shell generation.
    keepOnReload: false

    property bool quiet: false
    property var historyEntries: []
    property Notification banner: null
    readonly property var activeNotifications: trackedNotifications.values
    readonly property var recentEntries: activeNotifications
        .filter(notification => !notification.transient)
        .map(notification => snapshot(notification, true))
        .reverse()

    onNotification: notification => {
        if (quiet && notification.transient) {
            notification.expire()
            return
        }
        if (activeNotifications.length >= 30)
            activeNotifications[0].expire()

        notification.tracked = true
        notification.closed.connect(() => {
            if (!notification.transient)
                historyEntries = [snapshot(notification, false)].concat(historyEntries).slice(0, 50)
            if (banner === notification)
                banner = null
        })

        if (!quiet) {
            hideBanner()
            banner = notification
            // Quickshell 0.3.2 stores the D-Bus timeout in milliseconds.
            bannerTimeout.interval = notification.expireTimeout > 0
                ? Math.min(notification.expireTimeout, 60000)
                : 5000
            bannerTimeout.restart()
        }
    }

    onQuietChanged: {
        if (quiet)
            hideBanner()
    }

    property Timer bannerTimeout: Timer {
        onTriggered: server.hideBanner()
    }

    function snapshot(notification: Notification, includeActions: bool): var {
        return {
            id: String(notification.id),
            title: notification.summary || notification.appName || qsTr("Notificação"),
            message: notification.body,
            time: notification.appName,
            progress: typeof notification.hints?.value === "number" ? notification.hints.value : -1,
            glyph: "\ue7f5",
            actions: includeActions ? Array.from(notification.actions, action => ({
                label: action.text || qsTr("Abrir"),
                key: action.identifier
            })) : []
        }
    }

    function hideBanner(): void {
        const notification = banner
        banner = null
        bannerTimeout.stop()
        if (notification?.transient)
            notification.expire()
    }

    function archive(id: string): void {
        activeNotifications.find(notification => String(notification.id) === id)?.dismiss()
    }

    function archiveAll(): void {
        const notifications = activeNotifications.filter(notification => !notification.transient)
        for (const notification of notifications)
            notification.dismiss()
    }

    function invoke(id: string, key: string): void {
        const notification = activeNotifications.find(entry => String(entry.id) === id)
        if (notification)
            Array.from(notification.actions).find(action => action.identifier === key)?.invoke()
    }
}
