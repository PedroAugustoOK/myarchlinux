import QtQuick
import QtTest
import "../../experiments/visual/preview" as P
import "../../experiments/visual/preview/panels" as Panels

TestCase {
    id:test; name:"NotificationCenter"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { width:1280; height:720; animationsEnabled:false } }
    Component { id:historyFactory; Panels.NotificationCenter {} }
    function open(scene) { scene.requestNamedPanel("notificationsCenter"); tryVerify(()=>scene.centerPill.activeItem!==null); return scene.centerPill.activeItem }
    function test_grouping_and_geometry() {
        let s=createTemporaryObject(factory,test), c=open(s)
        compare(c.implicitWidth,400); compare(c.implicitHeight,450); compare(s.centerPill.width,432); compare(s.centerPill.height,482); compare(s.centerPill.radius,32)
        compare(c.groups.length,3); compare(c.groups[0].items.length,2); compare(c.groups[0].latest.notificationId,1)
        s.notificationHistory.history=[{notificationId:8,appName:"",summary:"No name",body:"",timestamp:1},{notificationId:9,appName:"OTHER",summary:"Recent",body:"",timestamp:2}]
        compare(c.groups.length,1); compare(c.groups[0].name,"Other"); compare(c.groups[0].latest.notificationId,9)
        c.toggleGroup("other"); verify(c.expandedGroups.other); c.toggleGroup("other"); verify(!c.expandedGroups.other)
        c.removeItem(8); compare(s.notificationHistory.history.length,1); c.removeGroup("other"); compare(s.notificationHistory.history.length,0)
        verify(findChild(c,"emptyHistory")!==null)
    }
    function test_clear_preserves_new_and_unknown() {
        let s=createTemporaryObject(factory,test), c=open(s)
        s.animationsEnabled=true; c.clearAll(); verify(c.isClearingAll); let list=findChild(c,"historyList"); wait(80); verify(list.x>0 && list.opacity<1)
        s.notificationHistory.history=s.notificationHistory.history.concat([{notificationId:99,appName:"New",summary:"New",body:"",timestamp:99}]); wait(220)
        compare(s.notificationHistory.history.length,1); compare(s.notificationHistory.history[0].notificationId,99)
        s.animationsEnabled=false; c.clearAll(); compare(s.notificationHistory.history.length,0)
        s.requestNamedPanel("unrecognized"); compare(s.controller.currentPanel,"notificationsCenter"); verify(s.controller.isOpen)
    }
    function test_clicks_and_scroll() {
        let s=createTemporaryObject(factory,test), c=open(s); wait(100)
        let mute=findChild(c,"muteButton"); mouseClick(mute,mute.width/2,mute.height/2); verify(s.notificationHistory.dnd)
        let group=findChild(c,"historyGroup-example mail"); verify(group!==null); mouseClick(group,30,30); verify(c.expandedGroups["example mail"])
        let remove=findChild(group,"removeGroupButton"); mouseClick(remove,remove.width/2,remove.height/2); compare(s.notificationHistory.history.length,2)
        let entries=[]; for(let i=0;i<15;i++) entries.push({notificationId:100+i, appName:"Application "+i, summary:"Synthetic "+i, body:"Demonstration", timestamp:i})
        s.notificationHistory.history=entries; wait(100); let list=findChild(c,"historyList"); verify(list.contentHeight>list.height); list.contentY=list.contentHeight-list.height; verify(list.contentY>0)
        s.showSyntheticNotification(); verify(s.controller.isOpen); compare(s.controller.currentPanel,"notificationsCenter")
    }
    function test_item_input_during_removal() {
        const scene = createTemporaryObject(factory, test)
        const panel = open(scene)
        tryVerify(() => findChild(panel, "historyGroup-workshop chat") !== null)
        const group = findChild(panel, "historyGroup-workshop chat")
        const item = findChild(group, "historyItem")
        const close = findChild(item, "removeItemButton")
        const originalCount = scene.notificationHistory.history.length
        verify(item && close)
        tryCompare(close, "visible", true)

        mouseClick(item, item.width / 3, 8)
        verify(item.expanded, "ordinary click expands the item")
        mouseClick(item, item.width / 3, 8)
        verify(!item.expanded)
        scene.animationsEnabled = true
        mouseClick(close, close.width / 2, close.height / 2)
        verify(item.removing)
        mouseClick(item, item.width / 3, 8)
        verify(!item.expanded, "the removing item ignores a second body click")
        tryVerify(() => scene.notificationHistory.history.length === originalCount - 1)
        verify(!scene.notificationHistory.history.some(entry => entry.notificationId === 2))
    }
    function test_pending_removals_survive_regrouping_data() {
        return [
            { tag: "overlap", overlap: true, finishImmediately: false },
            { tag: "arrival", overlap: false, finishImmediately: false },
            { tag: "disable-motion", overlap: true, finishImmediately: true }
        ]
    }

    function test_pending_removals_survive_regrouping(data) {
        const scene = createTemporaryObject(factory, test)
        const panel = open(scene)
        const state = scene.notificationHistory
        tryVerify(() => findChild(panel, "historyGroup-workshop chat") !== null
                        && findChild(panel, "historyGroup-system demo") !== null)
        const first = findChild(findChild(panel, "historyGroup-workshop chat"), "historyItem")
        const second = findChild(findChild(panel, "historyGroup-system demo"), "historyItem")
        const firstClose = findChild(first, "removeItemButton")
        const secondClose = findChild(second, "removeItemButton")
        verify(firstClose && secondClose)
        scene.animationsEnabled = true
        mouseClick(firstClose)
        verify(first.removing)
        if (data.overlap) {
            mouseClick(secondClose)
            verify(second.removing)
        } else {
            state.history = state.history.concat([{
                notificationId: 99, appName: "Workshop Chat", summary: "New synthetic entry",
                body: "Arrived during removal", timestamp: state.now
            }])
        }
        const expected = data.overlap ? [1, 3] : [1, 3, 4, 99]
        if (data.finishImmediately) {
            scene.animationsEnabled = false
            compare(state.history.length, expected.length)
        } else {
            tryVerify(() => state.history.length === expected.length, 800, "pending removals complete after regrouping")
        }
        compare(state.history.map(entry => entry.notificationId), expected)
    }

    function test_pending_removal_settles_on_teardown() {
        const scene = createTemporaryObject(factory, test)
        const state = scene.notificationHistory
        const panel = createTemporaryObject(historyFactory, test, { state })
        verify(panel)
        panel.requestItemRemoval(2, "")
        compare(state.history.length, 4)
        panel.destroy()
        tryCompare(state, "history", state.history.filter(entry => entry.notificationId !== 2), 600)
        compare(state.history.map(entry => entry.notificationId), [1, 3, 4])
    }

    function test_single_and_render() {
        let s=createTemporaryObject(factory,test); s.singlePill=true; let c=open(s); compare(s.controller.activeIslandTarget,"center"); wait(100)
        let img=grabImage(s); let count=0
        for(let y=30;y<460;y+=4) for(let x=440;x<840;x+=4) {let p=img.pixel(x,y); if(p.r>0.4 || p.b>0.45) count++}
        verify(count>30,"visible synthetic history must render")
        s.requestNamedPanel("notificationsCenter"); tryVerify(()=>s.centerPill.activeItem===null)
    }
}
