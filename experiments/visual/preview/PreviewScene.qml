import QtQuick
import "../adapted" as Visual
import "dashboard" as Dashboard
import "panels" as Panels

Rectangle {
    id: scene
    color: "#292630"
    property alias leftPill: left
    property alias centerPill: center
    property alias rightPill: right
    property alias controller: host
    property alias notificationHistory: notificationHistory
    property alias syntheticState: synthetic
    property alias clock: center.clock
    property alias transientState: center.transientState
    property var lastWallpaperIntent: null
    property alias wallpaperState: wallpaperFixture
    property var lastLauncherIntent: null
    property var lastClipboardIntent: null
    property var lastActionIntent: null
    property alias clipboardHistory: clipboardHistory
    property alias usageState: usageFixture
    property var lastTrayIntent:null
    property var pinnedTrayApp:null
    property var pendingTrayApp:null
    property var trayApplications: [
        {id:"demo-audio",title:"Audio Workshop",children:[
            {id:"open",text:"Open",enabled:true,icon:"◇"},{isSeparator:true},
            {id:"mute",text:"Mute notifications",enabled:true,checked:true},
            {id:"disabled",text:"Unavailable option",enabled:false},
            {id:"output",text:"Output Device",enabled:true,children:[
                {id:"headphones",text:"Studio Headphones",enabled:true,checked:true},
                {id:"advanced",text:"Advanced",enabled:true,children:[{id:"example",text:"Example Option",enabled:true},{id:"reset",text:"Reset selection",enabled:true}]}
            ]}, {isSeparator:true},{id:"quit",text:"Quit",enabled:true}
        ]},
        {id:"demo-sync",title:"Sync Laboratory",children:[
            {id:"sync",text:"Sync Now",enabled:true,icon:"↻"},{id:"pause",text:"Pause Sync",enabled:true},
            {id:"recent",text:"Recent Activity",enabled:true,children:[{id:"today",text:"Today",enabled:true},{id:"history",text:"History",enabled:true}]},
            {isSeparator:true},{id:"preferences",text:"Preferences",enabled:true},{id:"quit",text:"Quit",enabled:true}
        ]},
        {id:"demo-empty",title:"Empty Demo",children:[]}
    ]
    function trayForPanel(name) { let match=/^systemTray_(0|[1-9][0-9]*)$/.exec(name); if(!match) return null; let i=Number(match[1]); return i<trayApplications.length ? trayApplications[i] : null }
    function hasTrayApp(id) { return trayApplications.some(a=>a.id===id) }
    function recordTrayAction(appId,itemId,path,checked) {
        lastTrayIntent={applicationId:appId,itemId:itemId,path:path}
        if(itemId!=="mute") return
        let next=JSON.parse(JSON.stringify(trayApplications)), app=next.find(a=>a.id===appId)
        if(app) { let item=app.children.find(n=>n.id===itemId); if(item) item.checked=!checked; trayApplications=next }
    }
    onTrayApplicationsChanged: {
        if(pendingTrayApp && !hasTrayApp(pendingTrayApp.id)) { pendingTrayApp=null; pendingTarget=""; pendingPanel="" }
        if(pinnedTrayApp && !hasTrayApp(pinnedTrayApp.id) && host.isOpen && host.currentPanel.startsWith("systemTray_")) closePanel()
    }
    property int syntheticOsdStep: 0
    function showSyntheticNotification() { transientState.showNotification("Example App","New message","This is a synthetic notification.",false) }
    function showSecondNotification() {
        transientState.showNotification("Example App", "Another message",
            "This synthetic replacement uses a project-generated image and a two-line message to demonstrate the notification artwork.",
            false, undefined, true)
    }
    function showCriticalNotification() { transientState.showNotification("Example App","Critical alert","This fictional alert remains until dismissed.",true) }
    function cycleVolumeOsd() {
        let values=[20,40,70,0], value=values[syntheticOsdStep%4]; syntheticOsdStep++
        transientState.showOsd("Volume",value===0 ? "Muted" : value+"%",value/100,value===0,true,"♫")
    }
    function showDiscreteOsd() { transientState.showOsd("Caps Lock","Enabled",1,false,false,"⇧") }
    property alias clockSeconds: center.clock.clockSeconds
    property alias clock24h: center.clock.clock24h
    property alias clockShowDate: center.clock.clockShowDate
    signal calendarRequested()
    property bool animationsEnabled: true
    property bool singlePill: false
    property string rightMode: "auto"
    property bool resetting: false
    property string pendingPanel: ""
    property string calendarLocaleName: "en_US"
    property bool showWorkspaces: false
    property int activeWorkspace: 1
    property int mediaMode: 0 // keyboard fixture: 0 none, 1 paused, 2 playing
    property bool mediaAvailable: mediaMode !== 0 // synthetic metadata available
    property bool mediaPlaying: mediaMode === 2
    property bool trayVisible: false
    property string pendingTarget: ""
    onAnimationsEnabledChanged: {
        if (!animationsEnabled && host.isRemoving) Qt.callLater(function() {
            if (!scene.animationsEnabled && host.isRemoving) {
                targetPill(host.activeIslandTarget).openProgress=0
                host.checkFinishClosing()
            }
        })
    }
    onSinglePillChanged: {
        if (host.needsInputFocus(host.currentPanel)) scene.forceActiveFocus()
        resetting=true; pendingTarget=""; pendingPanel=""; pendingTrayApp=null
        host.isOpen=false; host.isRemoving=false
        left.openProgress=0; center.openProgress=0; right.openProgress=0
        host.currentPanel=""; resetting=false
    }
    function targetPill(target) { return target === "left" ? left : target === "right" ? right : center }
    function targetForPanel(panel) {
        if (singlePill) return "center"
        if (panel === "dashboard") return "left"
        if (panel === "music") return host.showMediaOnRight ? "right" : "center"
        if (panel === "controlCenter") return host.showMediaOnRight ? "center" : "right"
        return "center"
    }
    function startTarget(target, panel, trayApp) {
        if (trayApp) pinnedTrayApp=trayApp
        host.activeIslandTarget=target; host.currentPanel=panel || (target === "left" ? "dashboard" : target === "center" ? "calendar" : (host.showMediaOnRight ? "music" : "controlCenter"))
        host.isRemoving=false; host.isOpen=true; targetPill(target).openProgress=1
        if (host.needsInputFocus(panel)) Qt.callLater(function() { if (host.isOpen && host.currentPanel === panel && center.activeItem && center.activeItem.initialFocusItem) center.activeItem.initialFocusItem.forceActiveFocus() })
    }
    function openPanel() { requestNamedPanel("dashboard") }
    function closePanel() {
        if (host.needsInputFocus(host.currentPanel)) scene.forceActiveFocus()
        host.isOpen=false; host.isRemoving=true
        targetPill(host.activeIslandTarget).openProgress=0
        if (!animationsEnabled) host.checkFinishClosing()
    }
    function requestNamedPanel(panel) {
        if (panel.startsWith("systemTray_") && !trayForPanel(panel)) return
        if (metrics.getComponent(panel) === null) return
        let trayApp=trayForPanel(panel)
        let target=targetForPanel(panel)
        if (host.isRemoving) {
            if (host.activeIslandTarget===target && host.currentPanel===panel && (!trayApp || (pinnedTrayApp && trayApp.id===pinnedTrayApp.id))) { pendingTarget=""; pendingPanel=""; pendingTrayApp=null; startTarget(target,panel,trayApp) }
            else { pendingTarget=target; pendingPanel=panel; pendingTrayApp=trayApp }
        } else if (host.isOpen) {
            if (host.activeIslandTarget===target && host.currentPanel===panel && (!trayApp || (pinnedTrayApp && trayApp.id===pinnedTrayApp.id))) { pendingTarget=""; pendingPanel=""; pendingTrayApp=null; closePanel() }
            else { pendingTarget=target; pendingPanel=panel; pendingTrayApp=trayApp; closePanel() }
        } else startTarget(target,panel,trayApp)
    }
    function requestPanel(target) { requestNamedPanel(target === "left" ? "dashboard" : target === "center" ? "calendar" : (host.showMediaOnRight ? "music" : "controlCenter")) }
    function togglePanel() { requestNamedPanel("dashboard") }
    function toggleRight() { requestNamedPanel(host.showMediaOnRight ? "music" : "controlCenter") }
    function toggleCenter() { requestNamedPanel("calendar") }
    // Deterministic sampling only; not a temporal animation measurement.
    function sample(progress) {
        animationsEnabled=false; host.isOpen=progress>0; host.isRemoving=false
        host.activeIslandTarget="left"; right.openProgress=0; center.openProgress=0; left.openProgress=progress
    }
    QtObject {
        id: wallpaperFixture
        property string appliedId: "wall-1"
        property var items: [
            {id:"wall-1",name:"Amber Horizon"},
            {id:"wall-2",name:"Blue Portrait"},
            {id:"wall-3",name:"Chromatic Square"},
            {id:"wall-4",name:"Distant Geometry"},
            {id:"wall-5",name:"Evening Circuit"},
            {id:"wall-6",name:"Fictional Light"},
            {id:"wall-7",name:"Gradient Study"},
            {id:"wall-8",name:"High Contrast Wallpaper With A Deliberately Long Synthetic Name"}
        ]
    }
    QtObject {
        id: usageFixture
        property var cpu: ({name:"Demo 8-Core Processor",usage:42,temp:"58°C",speed:"4.2 GHz",cores:"8"})
        property var memory: ({usage:30,usedGib:9.6,total:"32 GiB"})
        property var disks: [{name:"Demo System",usage:49,usedGib:125.4,totalGib:256.0,mount:"/"},{name:"Demo Archive",usage:75,usedGib:750.0,totalGib:1000.0,mount:"/mnt/archive"}]
        property bool hasGpu:true
        property var gpus: [{name:"Demo Graphics",usage:67,temp:"61°C",vram:"4 / 8 GiB"},{name:"Workshop GPU",usage:24,temp:"42°C",vram:"None"}]
    }
    QtObject {
        id: clipboardHistory
        property var history: [
            {itemId:"a1", text:"Sample configuration value", isImage:false},
            {itemId:"img1", text:"Synthetic image", isImage:true},
            {itemId:"a2", text:"A fictional command example", isImage:false},
            {itemId:"a3", text:"https://example.invalid/notes", isImage:false},
            {itemId:"a4", text:"QML layout experiment", isImage:false},
            {itemId:"img2", text:"Synthetic image two", isImage:true},
            {itemId:"a5", text:"Island animation checklist", isImage:false},
            {itemId:"a6", text:"Sample configuration value", isImage:false},
            {itemId:"a7", text:"A deliberately long synthetic text entry for examining truncation and alignment in the visual laboratory.", isImage:false}
        ]
    }
    QtObject {
        id: notificationHistory
        property double now: Date.UTC(2026, 10, 16, 12, 34, 56)
        property bool dnd: false
        property var history: [
            {notificationId:1, appName:"Example Mail", summary:"A note from the workshop", body:"Your fictional digest is ready to review.", timestamp:1794832496000, relative:"5 minutes ago"},
            {notificationId:2, appName:"Workshop Chat", summary:"Project update", body:"A synthetic message for the visual laboratory.", timestamp:1794832196000, relative:"10 minutes ago"},
            {notificationId:3, appName:"example mail", summary:"A second example", body:"No real notifications or private messages are used here.", timestamp:1794831896000, relative:"15 minutes ago"},
            {notificationId:4, appName:"System Demo", summary:"Reminder", body:"This is an illustrative notification.", timestamp:1794829196000, relative:"1 hour ago"}
        ]
    }
    QtObject {
        id: synthetic
        property bool recordingRunning: false
        property bool wifi: true; property bool bluetooth: true
        property string networkName: "Studio Network"; property string bluetoothDevice: "Studio Headphones"
        property bool wifiScanning: false; property bool bluetoothScanning: false
        property bool night: false; property bool caffeine: false; property bool game: false
        property bool battery: false; property bool batteryAvailable: true
        property real brightness: 0.65; property real volume: 0.55; property real mic: 0.4
        property bool volumeMuted: false; property bool micMuted: false
        property string performance: "balanced"; property bool powerSaver: performance === "power-saver"
        property bool playerConfigured: true; property bool media: scene.mediaAvailable; property bool playing: scene.mediaPlaying
        property bool artwork: true; property bool shuffle: false; property bool loop: false
        property int track: 0
        property string longTitle: ""
        readonly property string title: longTitle !== "" ? longTitle : ["Synthetic Horizons", "A Quiet Workshop", "Evening Signals"][track]
        readonly property string artist: "Fictional Artist"
        property real duration: 240; property real position: 75
        property var levels: [8, 18, 26, 45, 70, 54, 32, 16, 12, 24, 39, 63, 81, 65, 42, 25, 12, 20, 37, 52, 74, 60, 48, 29, 15, 27, 44, 61, 84, 68, 49, 32, 19, 12, 24, 35]
    }
    QtObject {
        id: host
        function needsInputFocus(name) { return name === "launcher" || name === "clipboard" || name === "powerMenu" || name === "screenshot" || name === "wallpaper" || name.startsWith("systemTray_") }
        property string activeIslandTarget: "left"
        readonly property bool showMediaOnRight: scene.rightMode === "music" || (scene.rightMode === "auto" && scene.mediaAvailable)
        property string currentPanel: ""
        readonly property string effectivePanel: currentPanel
        property bool isOpen: false
        property bool isRemoving: false
        readonly property real idleGlyph: 20
        readonly property real idleSpacing: 5
        readonly property real idleHeight: 36
        readonly property real idleRadius: 18
        readonly property real edgeMargin: 16
        readonly property real pillGap: 10
        function checkFinishClosing() {
            if (!isRemoving || isOpen || scene.targetPill(activeIslandTarget).openProgress > 0.001) return
            isRemoving=false
            if (scene.pendingTarget !== "") { let next=scene.pendingTarget, panel=scene.pendingPanel, app=scene.pendingTrayApp; scene.pendingTarget=""; scene.pendingPanel=""; scene.pendingTrayApp=null; if (!app || scene.hasTrayApp(app.id)) scene.startTarget(next,panel,app) }
        }
    }
    Component {
        id: dashboard
        Dashboard.DashboardContent { animationsEnabled: scene.animationsEnabled; availableWidth: Math.min(714, Math.max(0, scene.width - 64)); availableHeight: Math.max(0, scene.height - 60) }
    }
    Component { id: musicPanel; Panels.Music {
        state: synthetic; animationsEnabled: scene.animationsEnabled; availableWidth: Math.max(0, scene.width - 64)
        onIntent: (action,value) => {
            if (action === "seek") synthetic.position=Math.max(0,Math.min(synthetic.duration,value))
            else if (action === "play") scene.mediaMode=scene.mediaMode===2 ? 1 : 2
            else if (action === "shuffle") synthetic.shuffle=!synthetic.shuffle
            else if (action === "loop") synthetic.loop=!synthetic.loop
            else if (action === "next" || action === "previous") synthetic.track=(synthetic.track+(action === "next" ? 1 : 2))%3
        }
    } }
    Component { id: controlPanel; Panels.ControlCenterViewport { state: synthetic; animationsEnabled: scene.animationsEnabled; availableWidth:Math.max(0,scene.width - 64); availableHeight:Math.max(0,scene.height - 60) } }
    Component {
        id: calendarPanel
        Visual.CalendarWidget {
            objectName: "calendarPanel"
            today: scene.clock.currentTime
            calendarLocale: Qt.locale(scene.calendarLocaleName)
            calendarWidth: Math.min(320, Math.max(0, scene.width - 64))
        }
    }
    Component {
        id: notificationCenterPanel
        Panels.NotificationCenter {
            state: notificationHistory
            animationsEnabled: scene.animationsEnabled
            availableHeight: Math.max(0, scene.height - 60)
        }
    }
    Component { id: launcherPanel; Panels.Launcher {
        animationsEnabled:scene.animationsEnabled
        availableHeight: Math.max(0, scene.height - 60)
        onActivationRequested: intent => scene.lastLauncherIntent=intent
        onCloseRequested: scene.closePanel()
    } }
    Component { id: clipboardPanel; Panels.Clipboard {
        historyState:clipboardHistory; animationsEnabled:scene.animationsEnabled
        availableHeight: Math.max(0, scene.height - 60)
        onCopyRequested: intent => scene.lastClipboardIntent=intent
        onCloseRequested: scene.closePanel()
    } }
    Component { id: powerMenuPanel; Panels.PowerMenu {
        animationsEnabled:scene.animationsEnabled
        onIntent: actionId => scene.lastActionIntent={panel:"powerMenu",action:actionId}
        onCloseRequested:scene.closePanel()
    } }
    Component { id: screenshotPanel; Panels.ScreenCapture {
        syntheticState:synthetic; animationsEnabled:scene.animationsEnabled
        onIntent: actionId => scene.lastActionIntent={panel:"screenshot",action:actionId}
        onCloseRequested:scene.closePanel()
    } }
    Component { id: wallpaperPanel; Panels.WallpaperSelector {
        wallpaperState:wallpaperFixture; animationsEnabled:scene.animationsEnabled; availableWidth:Math.max(0,scene.width - 64)
        availableHeight: Math.max(0, scene.height - 60)
        onWallpaperRequested: wallpaperId => { scene.lastWallpaperIntent={id:wallpaperId}; wallpaperFixture.appliedId=wallpaperId }
        onCloseRequested:scene.closePanel()
    } }
    Component {
        id: systemUsagePanel
        Panels.SystemUsage {
            usageState: usageFixture
            animationsEnabled: scene.animationsEnabled
            availableWidth: Math.max(0, scene.width - 64)
            availableHeight: Math.max(0, scene.height - 60)
        }
    }
    Component { id: trayMenuPanel; Panels.TrayMenu {
        app:scene.pinnedTrayApp; animationsEnabled:scene.animationsEnabled
        availableHeight: Math.max(0, scene.height - 60)
        onVisibleChanged: {
            if (visible && host.isOpen && host.currentPanel.startsWith("systemTray_"))
                forceActiveFocus()
        }
        onActionRequested:(appId,itemId,path,checked)=>scene.recordTrayAction(appId,itemId,path,checked)
        onCloseRequested:scene.closePanel()
    } }
    QtObject {
        id: metrics
        function compactResizable(name) { return name === "dashboard" || name === "calendar" || name === "wallpaper" || name === "systemUsage" || name === "music" || name === "controlCenter" || name === "launcher" || name === "clipboard" || name === "notificationsCenter" || name === "powerMenu" || name === "screenshot" || name.startsWith("systemTray_") }
        function getTargetPadding(name) {
            if (name === "" || name === "powerMenu" || name === "screenshot")
                return 0
            const calendar = name === "calendar" ? center.activeItem : null
            if (calendar?.objectName === "calendarPanel") {
                const spareHeight = barArea.height - barArea.y - calendar.implicitHeight
                if (spareHeight >= 0)
                    return Math.min(16, Math.floor(spareHeight / 2))
            }
            return 16
        }
        function getTargetWidth(name, item, ignored) { return (name === "dashboard" || name === "calendar" || name === "music" || name === "controlCenter" || name === "notificationsCenter" || name === "launcher" || name === "clipboard" || name === "powerMenu" || name === "screenshot" || name === "systemUsage" || name === "wallpaper" || name.startsWith("systemTray_")) ? (item && item.implicitWidth > 0 ? (compactResizable(name) ? Math.min(item.implicitWidth + getTargetPadding(name)*2, Math.max(0, scene.width-32)) : item.implicitWidth + getTargetPadding(name)*2) : 24) : 192 }
        function getTargetHeight(name, item) { return (name === "dashboard" || name === "calendar" || name === "music" || name === "controlCenter" || name === "notificationsCenter" || name === "launcher" || name === "clipboard" || name === "powerMenu" || name === "screenshot" || name === "systemUsage" || name === "wallpaper" || name.startsWith("systemTray_")) ? (item && item.implicitHeight > 0 ? item.implicitHeight + getTargetPadding(name)*2 : 36) : 122 }
        function getTargetRadius(name) { return name === "powerMenu" || name === "screenshot" ? 12 : 32 }
        function getContentWidth(name, item) { return (name === "dashboard" || name === "calendar" || name === "music" || name === "controlCenter" || name === "notificationsCenter" || name === "launcher" || name === "clipboard" || name === "powerMenu" || name === "screenshot" || name === "systemUsage" || name === "wallpaper" || name.startsWith("systemTray_")) ? (item ? (compactResizable(name) ? Math.min(item.implicitWidth, Math.max(0,scene.width-32-getTargetPadding(name)*2)) : item.implicitWidth) : 0) : 160 }
        function getContentHeight(name, item) { return (name === "dashboard" || name === "calendar" || name === "music" || name === "controlCenter" || name === "notificationsCenter" || name === "launcher" || name === "clipboard" || name === "powerMenu" || name === "screenshot" || name === "systemUsage" || name === "wallpaper" || name.startsWith("systemTray_")) ? (item ? item.implicitHeight : 0) : 90 }
        function getComponent(name) { if ((name===host.currentPanel && scene.pinnedTrayApp && scene.hasTrayApp(scene.pinnedTrayApp.id) && name.startsWith("systemTray_")) || scene.trayForPanel(name)) return trayMenuPanel; return name === "dashboard" ? dashboard : name === "calendar" ? calendarPanel : name === "music" ? musicPanel : name === "controlCenter" ? controlPanel : name === "notificationsCenter" ? notificationCenterPanel : name === "launcher" ? launcherPanel : name === "clipboard" ? clipboardPanel : name === "powerMenu" ? powerMenuPanel : name === "screenshot" ? screenshotPanel : name === "systemUsage" ? systemUsagePanel : name === "wallpaper" ? wallpaperPanel : null }
    }
    Item {
        id: barArea
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        anchors.topMargin: 8; height: parent.height - 8
        Visual.IslandCenterPartial {
            id: center
            visible: !(left.isTarget && left.x + left.width + host.pillGap > center.x || right.isTarget && right.x < center.x + center.width + host.pillGap) || center.hasActiveNotifications || center.hasActiveOsd
            singlePill: scene.singlePill; mediaPlaying: scene.mediaPlaying
            onDashboardRequested: scene.requestNamedPanel("dashboard")
            onMusicRequested: scene.requestNamedPanel("music")
            islandBar: host; islandComponents: metrics; islandContainer: barArea
            color: "#030107"; enableShadow: false; animationsEnabled: scene.animationsEnabled && !scene.resetting
            onCalendarRequested: { scene.calendarRequested(); scene.toggleCenter() }
        }
        Visual.IslandRightPill {
            id: right
            visible: !scene.singlePill && !((center.isTarget || center.hasActiveNotifications || center.hasActiveOsd) && right.x < center.x + center.width + host.pillGap) && !(left.isTarget && left.x + left.width + host.pillGap > right.x)
            islandBar: host; islandComponents: metrics; islandContainer: barArea; centerPill: center
            color: "#030107"; enableShadow: false
            animationsEnabled: scene.animationsEnabled && !scene.resetting
            mediaAvailable: scene.mediaAvailable; mediaPlaying: scene.mediaPlaying
            trayEnabled: scene.trayVisible; syntheticTrayAvailable: scene.trayVisible
            onPanelRequested: scene.toggleRight()
            onTrayRequested: index => scene.requestNamedPanel("systemTray_"+index)
        }
        Visual.IslandLeftPill {
            id: left
            visible: !scene.singlePill && !((center.isTarget || center.hasActiveNotifications || center.hasActiveOsd) && left.x + left.width + host.pillGap > center.x) && !(right.isTarget && right.x < left.x + left.width + host.pillGap)
            islandBar: host; islandComponents: metrics; centerPill: center
            color: "#030107"; enableShadow: false
            animationsEnabled: scene.animationsEnabled && !scene.resetting && !scene.singlePill
            showWorkspaceIndicators: scene.showWorkspaces
            activeWorkspace: scene.activeWorkspace
            onWorkspaceRequested: workspace => scene.activeWorkspace=workspace
            onDashboardRequested: scene.togglePanel()
        }
    }
}
