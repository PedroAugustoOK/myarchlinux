pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

NotificationServer {
    id: server

    actionsSupported: true
    imageSupported: true
    persistenceSupported: true
    keepOnReload: true
    extraHints: ["x-kde-origin-name"]

    property bool quiet: false
    property bool fullscreen: false
    property bool quietTouched: false
    property bool applyingStore: false
    property bool loadingState: true
    property bool storeReady: false
    property bool storeFailed: false
    property var pendingDelivery: []
    property var historyEntries: []
    property var recoveredEntries: []
    property Notification banner: null
    property Notification waitingBanner: null
    property bool bannerHovered: false
    property double hoverStartedAt: 0
    property double bannerDeadline: 0
    readonly property int bannerDuration: 5000
    property int bannerRemaining: bannerDuration
    property var expiresAt: ({})
    property var receivedAt: ({})
    property double now: Date.now()
    signal codeCopyFinished(bool success)
    readonly property var activeNotifications: trackedNotifications.values
    readonly property var recentEntries: activeNotifications
        .filter(notification => !notification.transient)
        .map(notification => snapshot(notification, true))
        .concat(recoveredEntries).sort((a, b) => b.timestamp - a.timestamp)
    readonly property var bannerEntry: banner ? snapshot(banner, true) : null
    readonly property int bannerGroupCount: {
        if (!banner) return 0
        return Math.max(0, groupedWith(banner).length - 1)
    }

    onQuietChanged: {
        if (!applyingStore) quietTouched = true
        if (quiet) hideBanner()
        scheduleSave()
    }
    onHistoryEntriesChanged: scheduleSave()
    onRecoveredEntriesChanged: scheduleSave()
    onReceivedAtChanged: scheduleSave()

    property Timer clockTimer: Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: {
            server.now = Date.now()
            const retained = server.historyEntries.filter(entry => (entry.timestamp ?? 0) >= server.now / 1000 - 86400)
            if (retained.length !== server.historyEntries.length) server.historyEntries = retained
            const recovered = server.recoveredEntries.filter(entry => (entry.timestamp ?? 0) >= server.now / 1000 - 86400)
            if (recovered.length !== server.recoveredEntries.length) server.recoveredEntries = recovered
        }
    }
    property Timer expirationTimer: Timer {
        interval: 500
        repeat: true
        running: Object.keys(server.expiresAt).length > 0
        onTriggered: server.expireDue()
    }
    property Timer saveTimer: Timer {
        interval: 150
        onTriggered: {
            if (server.storeReady && store.running)
                store.write(JSON.stringify({type: "save", quiet: server.quiet,
                    history: server.historyEntries.map(entry => server.persistable(entry)),
                    live: server.recentEntries.map(entry => server.persistable(entry))}) + "\n")
        }
    }
    property Process store: Process {
        command: ["/usr/bin/python3", decodeURIComponent(String(Qt.resolvedUrl("notification_store.py")).replace(/^file:\/\//, ""))]
        running: true
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                try {
                    const data = JSON.parse(line)
                    if (data.type === "ready") {
                        server.applyingStore = true
                        if (!server.quietTouched) server.quiet = data.quiet === true
                        server.applyingStore = false
                        const pending = server.historyEntries
                        server.historyEntries = pending.concat(Array.isArray(data.history) ? data.history.map(entry => server.restore(entry)) : []).slice(0, 100)
                        const carried = server.activeNotifications.filter(entry => entry.lastGeneration).map(entry => String(entry.id))
                        const live = Array.isArray(data.live) ? data.live.map(entry => server.restoreLive(entry)) : []
                        server.recoveredEntries = server.recoveredEntries.concat(live.filter(entry => !carried.includes(entry.originalId))).slice(0, 100)
                        server.loadingState = false
                        server.storeReady = true
                        server.storeFailed = false
                        server.scheduleSave()
                        server.flushPending()
                    } else {
                        server.storeReady = false
                        server.storeFailed = true
                        server.loadingState = false
                        server.flushPending()
                        console.warn("Notification history storage unavailable")
                    }
                } catch (error) {
                    server.storeReady = false
                    server.storeFailed = true
                    server.loadingState = false
                    server.flushPending()
                    console.warn("Invalid notification history response")
                }
            }
        }
        onExited: (code, status) => {
            server.storeFailed = true
            if (code !== 0) console.warn("Notification history storage stopped")
            server.storeReady = false
            server.loadingState = false
            server.flushPending()
        }
    }

    property Component codeCopyFactory: Component {
        Process {
            id: copyProcess
            property string code: ""
            command: ["/usr/bin/python3", decodeURIComponent(String(Qt.resolvedUrl("notification_copy_code.py")).replace(/^file:\/\//, ""))]
            stdinEnabled: true
            onStarted: {
                write(code)
                code = ""
                stdinEnabled = false
            }
            onExited: (code, status) => {
                server.codeCopyFinished(code === 0)
                copyProcess.destroy()
            }
        }
    }

    function scheduleSave(): void {
        if (storeReady) saveTimer.restart()
    }

    onNotification: notification => {
        if (activeNotifications.length >= 100)
            activeNotifications[0].expire()

        const id = String(notification.id)
        const oldDeadlines = Object.assign({}, expiresAt)
        delete oldDeadlines[id]
        expiresAt = oldDeadlines
        if (notification.lastGeneration)
            recoveredEntries = recoveredEntries.filter(entry => entry.originalId !== id)
        receivedAt = Object.assign({}, receivedAt, { [id]: Date.now() / 1000 })
        notification.tracked = true
        notification.closed.connect(() => {
            if (!notification.transient)
                historyEntries = [snapshot(notification, false)].concat(historyEntries).slice(0, 100)
            const remaining = Object.assign({}, receivedAt)
            delete remaining[id]
            receivedAt = remaining
            const deadlines = Object.assign({}, expiresAt)
            delete deadlines[id]
            expiresAt = deadlines
            if (banner === notification) {
                takeBanner()
                Qt.callLater(showWaitingBanner)
            }
            if (waitingBanner === notification) waitingBanner = null
        })

        if (loadingState) {
            pendingDelivery = pendingDelivery.concat([notification])
            return
        }
        deliver(notification)
    }

    function flushPending(): void {
        const pending = pendingDelivery
        pendingDelivery = []
        for (const notification of pending) {
            if (notification?.tracked) deliver(notification)
        }
    }

    function canShowBanner(notification: Notification): bool {
        return (!quiet && !fullscreen) || notification.urgency === NotificationUrgency.Critical
    }

    function deliver(notification: Notification): void {
        if (!canShowBanner(notification)) {
            Qt.callLater(() => notification.expire())
            return
        }
        if (notification.urgency !== NotificationUrgency.Critical && notification.expireTimeout !== 0) {
            const minimum = notification.urgency === NotificationUrgency.Low ? 5000 : 8000
            const requested = notification.expireTimeout > 0 ? notification.expireTimeout : minimum
            expiresAt = Object.assign({}, expiresAt, { [String(notification.id)]: Date.now() + Math.max(minimum, Math.min(requested, 30000)) })
        }
        if (bannerHovered && banner) {
            const previous = waitingBanner
            waitingBanner = notification
            if (previous?.transient) previous.expire()
            return
        }
        const previous = banner
        const waiting = waitingBanner
        waitingBanner = null
        showBanner(notification)
        if (previous?.transient) previous.expire()
        if (waiting?.transient) waiting.expire()
    }

    function showBanner(notification: Notification): void {
        banner = notification
        bannerRemaining = bannerDuration
        const id = String(notification.id)
        const visibleUntil = Date.now() + bannerRemaining
        if (expiresAt[id] && expiresAt[id] < visibleUntil)
            expiresAt = Object.assign({}, expiresAt, { [id]: visibleUntil })
        resumeBanner()
    }

    function resumeBanner(): void {
        bannerTimeout.interval = Math.max(1, bannerRemaining)
        bannerDeadline = Date.now() + bannerTimeout.interval
        bannerTimeout.restart()
    }

    function showWaitingBanner(): void {
        if (banner) return
        const next = waitingBanner
        waitingBanner = null
        if (next?.tracked && canShowBanner(next))
            showBanner(next)
        else if (next?.transient) next.expire()
    }

    property Timer bannerTimeout: Timer {
        onTriggered: server.advanceBanner()
    }

    function labelTime(timestamp: real): string {
        const date = new Date(timestamp * 1000)
        const minutes = Math.max(0, Math.floor((now - date.getTime()) / 60000))
        if (minutes < 1) return qsTr("agora")
        if (minutes < 60) return qsTr("%1 min").arg(minutes)
        return date.toLocaleTimeString(Qt.locale(), "HH:mm")
    }

    function bucketTime(timestamp: real): string {
        if (now - timestamp * 1000 < 3600000) return qsTr("Agora")
        return new Date(timestamp * 1000).toDateString() === new Date(now).toDateString() ? qsTr("Hoje") : qsTr("Ontem")
    }

    function safeImage(source: string): string {
        if (source.startsWith("image://") || source.startsWith("file://")) return source
        if (source.startsWith("/")) return "file://" + source
        return ""
    }

    function resolveIcon(name: string): string {
        if (!name) return ""
        const local = safeImage(name)
        return local || Quickshell.iconPath(name, true)
    }

    function initials(text: string): string {
        const words = text.trim().split(/\s+/).filter(word => word.length)
        if (words.length === 1) return words[0].slice(0, 2).toUpperCase()
        return words.slice(0, 2).map(word => word.charAt(0).toUpperCase()).join("")
    }

    function plainBody(text: string): string {
        return text.slice(0, 4096).replace(/\r\n?/g, "\n").replace(/<br\s*\/?\s*>/gi, "\n")
            .replace(/<\/?(?:b|i|u|a)(?:\s+[^>]*)?>/gi, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">")
            .replace(/&quot;/g, '"').replace(/&apos;/g, "'").replace(/&amp;/g, "&").trim()
    }

    function siteOrigin(text: string): string {
        const match = text.match(/^(https?:\/\/)?((?:[a-z0-9-]+\.)+[a-z0-9-]+|localhost)(:\d{1,5})?(?:[\/?#][^\s<>"']*)?$/i)
        if (!match) return ""
        return (match[1] || "https://").toLowerCase() + match[2].toLowerCase() + (match[3] || "")
    }

    function sourceDetails(notification: Notification): var {
        const app = String(notification.appName || "").slice(0, 256).trim()
        const desktop = String(notification.desktopEntry || "").slice(0, 256)
        let message = plainBody(String(notification.body || ""))
        let site = siteOrigin(plainBody(String(notification.hints?.["x-kde-origin-name"] ?? "")))
        if (site || /firefox|chromium|chrome|brave|helium|vivaldi|browser|zen-browser/i.test(app + " " + desktop)) {
            const parts = message.match(/^([^\n]+)\n[ \t]*\n+([\s\S]*)$/)
            const first = parts?.[1]?.trim() ?? (/^https?:\/\//i.test(message) ? message : "")
            const prefix = siteOrigin(first)
            if (prefix && (!site || site === prefix)) {
                site = prefix
                if (parts) message = parts[2].trim()
            }
        }
        const origin = site ? site.replace(/^https?:\/\//, "") : app
        const identity = (desktop || app).toLowerCase()
        const key = site ? "site:" + origin : identity && !/^(notify-send|myarch-action)$/i.test(identity)
            ? "app:" + identity.replace(/\.desktop$/, "") : "notification:" + notification.id
        return {origin, site, desktop, key, message}
    }

    function groupedWith(notification: Notification): var {
        const key = sourceDetails(notification).key
        return activeNotifications.filter(entry => sourceDetails(entry).key === key)
    }

    function verificationCode(text: string): string {
        if (!/(code|otp|verification|verify|pin|2fa|código|codigo|verificação|verificacao|senha)/i.test(text)) return ""
        const match = text.match(/(?:^|\D)(\d{4,10})(?!\d)/)
        return match ? match[1] : ""
    }

    function safeLink(text: string): string {
        const match = text.match(/https?:\/\/[^\s<>"']+/i)
        if (!match) return ""
        const link = match[0].replace(/[.,;:!?)}\]]+$/, "")
        return /^https?:\/\/[a-z0-9](?:[a-z0-9.-]*[a-z0-9])?(?::\d{1,5})?(?:[\/?#][^\s<>"']*)?$/i.test(link) ? link : ""
    }

    function snapshot(notification: Notification, includeActions: bool): var {
        const timestamp = receivedAt[String(notification.id)] ?? now / 1000
        const title = String(notification.summary || notification.appName || qsTr("Notificação")).slice(0, 512)
        const appName = String(notification.appName || "").slice(0, 256)
        const appIcon = String(notification.appIcon || "").slice(0, 512)
        const image = String(notification.image || "").slice(0, 2048)
        const person = /signal|telegram|whatsapp|discord|slack|element/i.test(appName)
        const source = sourceDetails(notification)
        const message = source.message
        return {
            id: String(notification.id), title: title, message: message,
            appName: appName, origin: source.origin, site: source.site, appIcon: appIcon, iconSource: resolveIcon(appIcon),
            imageSource: safeImage(image), initials: person ? initials(title) : "",
            time: labelTime(timestamp), bucket: bucketTime(timestamp), timestamp: timestamp,
            critical: notification.urgency === NotificationUrgency.Critical,
            code: includeActions ? verificationCode(title + " " + message) : "",
            link: includeActions ? safeLink(message) || source.site : "",
            progress: typeof notification.hints?.value === "number" ? notification.hints.value : -1,
            glyph: "\ue7f5",
            actions: includeActions ? Array.from(notification.actions).slice(0, 10).map(action => ({
                label: String(action.text || qsTr("Abrir")).slice(0, 128), key: String(action.identifier)
            })) : []
        }
    }

    function persistable(entry: var): var {
        const icon = String(entry.appIcon || "")
        return { id: entry.id, title: entry.title, message: entry.message,
            appName: entry.appName, origin: entry.origin,
            appIcon: /^[a-zA-Z0-9._+-]{1,256}$/.test(icon) ? icon : "",
            timestamp: entry.timestamp, progress: entry.progress, critical: entry.critical === true }
    }

    function restore(entry: var): var {
        const timestamp = Number(entry.timestamp) || now / 1000
        const app = String(entry.appName || "")
        const title = String(entry.title || qsTr("Notificação"))
        return { id: String(entry.id), title: title, message: String(entry.message || ""),
            appName: app, origin: String(entry.origin || app), appIcon: String(entry.appIcon || ""), iconSource: resolveIcon(String(entry.appIcon || "")),
            imageSource: "", initials: /signal|telegram|whatsapp|discord|slack|element/i.test(app) ? initials(title) : "",
            time: labelTime(timestamp), bucket: bucketTime(timestamp), timestamp: timestamp,
            critical: entry.critical === true, glyph: "\ue7f5", progress: Number(entry.progress ?? -1), actions: [] }
    }

    function restoreLive(entry: var): var {
        const item = restore(entry)
        const original = item.id.startsWith("restored:") ? item.id.slice(9) : item.id
        item.id = "restored:" + original
        item.originalId = original
        return item
    }

    function takeBanner(): Notification {
        const notification = banner
        banner = null
        bannerHovered = false
        bannerTimeout.stop()
        return notification
    }

    function advanceBanner(): void {
        const notification = banner
        const next = waitingBanner
        waitingBanner = null
        if (next?.tracked && canShowBanner(next)) {
            bannerHovered = false
            showBanner(next)
        } else {
            takeBanner()
            if (next?.transient) next.expire()
        }
        if (notification?.transient) notification.expire()
    }

    function hideBanner(): void {
        const waiting = waitingBanner
        waitingBanner = null
        if (waiting?.transient) waiting.expire()
        advanceBanner()
    }

    function dismissBanner(): void {
        if (!banner) return
        const notifications = groupedWith(banner)
        if (notifications.includes(waitingBanner)) waitingBanner = null
        takeBanner()
        for (const notification of notifications) notification.dismiss()
        showWaitingBanner()
    }

    function archive(id: string): void {
        const restored = recoveredEntries.find(entry => entry.id === id)
        if (restored) {
            recoveredEntries = recoveredEntries.filter(entry => entry.id !== id)
            historyEntries = [restored].concat(historyEntries).slice(0, 100)
            return
        }
        activeNotifications.find(notification => String(notification.id) === id)?.dismiss()
    }

    function archiveAll(): void {
        if (recoveredEntries.length) {
            historyEntries = recoveredEntries.concat(historyEntries).slice(0, 100)
            recoveredEntries = []
        }
        const notifications = activeNotifications.filter(notification => !notification.transient)
        for (const notification of notifications) notification.dismiss()
    }

    function clearHistory(): void {
        historyEntries = []
    }

    function copyCode(id: string): bool {
        const entry = recentEntries.find(item => item.id === id)
        if (!entry?.code) return false
        const process = codeCopyFactory.createObject(server, {code: entry.code})
        if (!process) return false
        process.running = true
        return true
    }

    function openLink(id: string): bool {
        const entry = recentEntries.find(item => item.id === id)
        return !!entry?.link && Qt.openUrlExternally(entry.link)
    }

    function invoke(id: string, key: string): void {
        const notification = activeNotifications.find(entry => String(entry.id) === id)
        if (notification) Array.from(notification.actions).find(action => action.identifier === key)?.invoke()
    }

    function activateBanner(): void {
        if (!banner) return
        const actions = Array.from(banner.actions)
        const action = actions.find(entry => entry.identifier === "default") ?? (actions.length === 1 ? actions[0] : null)
        if (action) action.invoke()
    }

    function openBannerSource(): bool {
        const notification = banner
        if (!notification) return false
        const actions = Array.from(notification.actions)
        const action = actions.find(entry => entry.identifier === "default")
            ?? actions.find(entry => ["open", "show", "view"].includes(entry.identifier))
        if (action) {
            action.invoke()
        } else {
            const source = sourceDetails(notification)
            if (source.site) {
                if (!Qt.openUrlExternally(source.site)) return false
            } else {
                if (!/^[a-zA-Z0-9._+-]+$/.test(source.desktop)) return false
                const desktop = DesktopEntries.byId(source.desktop.replace(/\.desktop$/, ""))
                if (!desktop || desktop.noDisplay) return false
                const helper = decodeURIComponent(String(Qt.resolvedUrl("desktop_entries.py")).replace(/^file:\/\//, ""))
                Quickshell.execDetached(["/usr/bin/python3", helper,
                    "--session", "launch", desktop.id + ".desktop"])
            }
        }
        if (banner === notification) advanceBanner()
        return true
    }

    function actLatest(): bool {
        if (banner?.transient) {
            const actions = Array.from(banner.actions)
            const action = actions.find(entry => entry.identifier === "default") ?? (actions.length === 1 ? actions[0] : null)
            if (action) action.invoke()
            else if (actions.length > 1) return false
            else banner.dismiss()
            return true
        }
        const latest = recentEntries[0]
        if (!latest) {
            return true
        }
        const actions = latest.actions ?? []
        const action = actions.find(entry => entry.key === "default") ?? (actions.length === 1 ? actions[0] : null)
        if (action) invoke(latest.id, action.key)
        else if (actions.length > 1) return false
        else archive(latest.id)
        return true
    }

    function dismissLatest(): void {
        if (banner?.transient) banner.dismiss()
        else if (recentEntries.length) archive(recentEntries[0].id)
    }

    function dismissAll(): void {
        archiveAll()
        for (const notification of Array.from(activeNotifications).filter(entry => entry.transient))
            notification.dismiss()
    }

    function setBannerHovered(hovered: bool): void {
        if (!banner) return
        if (hovered && !bannerHovered) {
            bannerHovered = true
            hoverStartedAt = Date.now()
            bannerRemaining = Math.max(0, bannerDeadline - hoverStartedAt)
            bannerTimeout.stop()
        } else if (!hovered && bannerHovered && banner) {
            const id = String(banner.id)
            const deadlines = Object.assign({}, expiresAt)
            if (deadlines[id]) deadlines[id] += Date.now() - hoverStartedAt
            expiresAt = deadlines
            bannerHovered = false
            resumeBanner()
        }
    }

    function expireDue(): void {
        const time = Date.now()
        const notifications = Array.from(activeNotifications)
        for (const notification of notifications) {
            const deadline = expiresAt[String(notification.id)]
            if (deadline && deadline <= time && waitingBanner !== notification && !(bannerHovered && banner === notification))
                notification.expire()
        }
    }
}
