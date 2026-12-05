import QtQuick
import QtQuick.Window
import QtTest
import "../../experiments/visual/preview" as P
TestCase {
    id:test; name:"CompactAccessibility35"; width:1280; height:720; visible:true; when:windowShown
    Component { id:factory; P.PreviewScene { animationsEnabled:false; focus:true } }
    Component { id:negative; Item { width:100; height:100; clip:true; Rectangle { objectName:"outside"; x:110; y:10; width:20; height:20 } Rectangle { objectName:"inside"; x:10; y:10; width:20; height:20 } } }
    // Check the clickable center against the scene and every clipping ancestor.
    function reachable(item,scene) {
        if (!item || item.width<=0 || item.height<=0) return false
        let x=item.width/2,y=item.height/2, p=item.mapToItem(scene,x,y)
        if(p.x<0 || p.y<0 || p.x>=scene.width || p.y>=scene.height) return false
        for(let n=item;n && n!==scene;n=n.parent) {
            if(!n.visible || !n.enabled || n.opacity<0.01) return false
            if(n.clip) {let q=item.mapToItem(n,x,y); if(q.x<0 || q.y<0 || q.x>=n.width || q.y>=n.height) return false}
        }
        return true
    }
    function visibleChild(root,name) {
        if(root.objectName===name && root.visible) return root
        let nodes=root.children || []; for(let n of nodes) {let found=visibleChild(n,name); if(found) return found} return null
    }
    function sceneAt(w,single) {return createTemporaryObject(factory,test,{width:w,height:720,singlePill:single})}
    function open(s,name) {s.requestNamedPanel(name); let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); wait(80); return pill.activeItem}
    function test_negative_clip_control() {
        let box=createTemporaryObject(negative,test), a=findChild(box,"inside"), b=findChild(box,"outside")
        verify(reachable(a,box)); verify(!reachable(b,box)); b.x=30; verify(reachable(b,box)); box.destroy()
    }
    function test_scene_bounds_matrix() {
        console.info("Compact window device pixel ratio", test.Screen.devicePixelRatio)
        let sizes=[[320,720],[640,720],[1024,768],[1280,720],[1920,1080]]
        for(let single of [false,true]) for(let size of sizes) {
            let s=sceneAt(size[0],single); s.height=size[1]
            for(let name of ["dashboard","music","systemUsage","controlCenter","calendar","wallpaper","notificationsCenter","launcher","clipboard","powerMenu","screenshot","systemTray_0"]) {
                open(s,name); let pill=s.targetPill(s.controller.activeIslandTarget), pos=pill.mapToItem(s,0,0)
                verify(pos.x>=15 && pos.x+pill.width<=s.width-15 && pos.y>=0 && pos.y+pill.height<=s.height+0.5,
                       name+" outside "+size+" single="+single+" bounds="+JSON.stringify([pos.x,pos.y,pill.width,pill.height]))
                s.closePanel(); tryVerify(()=>!s.controller.isRemoving)
            }
            s.destroy()
        }
    }
    function test_dashboard_scroll_interactions() {
        for(let single of [false,true]) for(let w of [320,640,1280]) {
            let s=sceneAt(w,single), d=open(s,"dashboard"); let contrib=findChild(d,"contributionsScroll"); verify(contrib!==null)
            contrib.contentX=0; let vertical=d.contentY
            mouseDrag(contrib,contrib.width-20,40,-100,0,Qt.LeftButton); wait(80); verify(contrib.contentX>0,"horizontal contributions drag"); fuzzyCompare(d.contentY,vertical,2)
            if(d.contentHeight>d.height) {
                mouseDrag(d,5,d.height-30,0,-400,Qt.LeftButton); tryVerify(()=>d.contentY>0); tryVerify(()=>!d.moving,2000); wait(80)
                let quote=findChild(d,"quoteCard"); tryVerify(()=>reachable(quote,s),1500); let old=quote.quoteIndex; mouseClick(quote,quote.width/2,quote.height/2); compare(quote.quoteIndex,(old+1)%2)
            }
            s.closePanel(); tryVerify(()=>!s.controller.isRemoving); s.destroy()
        }
    }
    function test_dashboard_nested_wheel() {
        const scene = sceneAt(320, true)
        scene.height = 420
        const dashboard = open(scene, "dashboard")
        const grid = findChild(dashboard, "contributionsScroll")
        const maxY = dashboard.contentHeight - dashboard.height
        verify(maxY > 60, "the compact Dashboard has vertical travel")
        const top = grid.mapToItem(dashboard.contentItem, 0, 0).y
        dashboard.contentY = Math.min(maxY - 30, Math.max(0, top - dashboard.height / 2))
        verify(reachable(grid, scene), "the contribution grid receives the wheel")

        grid.contentX = 0
        const initialY = dashboard.contentY
        const x = grid.width / 2
        const y = grid.height / 2
        mouseWheel(grid, x, y, 0, -120, Qt.NoButton, Qt.NoModifier)
        compare(grid.contentX, 120)
        compare(dashboard.contentY, initialY)

        grid.contentX = grid.latestX
        mouseWheel(grid, x, y, 0, -120, Qt.NoButton, Qt.NoModifier)
        compare(grid.contentX, grid.latestX)
        tryVerify(() => dashboard.contentY > initialY, 800)
        scene.destroy()
    }
    function test_dashboard_keyboard_controls() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            scene.height = 420
            scene.forceActiveFocus()
            const dashboard = open(scene, "dashboard")
            const grid = findChild(dashboard, "contributionsScroll")
            const updates = findChild(dashboard, "updatesCard")
            const updateAction = findChild(updates, "syntheticUpdateButton")
            const quote = findChild(dashboard, "quoteCard")
            verify(!reachable(quote, scene), "the quote starts below the compact viewport")
            verify(!grid.activeFocus, "the grid does not autofocus")

            for (let tabs = 0; !grid.activeFocus && tabs < 12; ++tabs)
                keyClick(Qt.Key_Tab)
            verify(grid.activeFocus, "Tab reaches the contribution grid")
            verify(reachable(grid, scene), "focusing the grid reveals it")
            verify(!reachable(quote, scene), "the quote is still below the viewport")
            const vertical = dashboard.contentY
            grid.contentX = grid.latestX
            keyClick(Qt.Key_Left)
            compare(grid.contentX, grid.latestX - 14)
            keyClick(Qt.Key_Right)
            compare(grid.contentX, grid.latestX)
            keyClick(Qt.Key_Right)
            compare(grid.contentX, grid.latestX)
            grid.contentX = 0
            keyClick(Qt.Key_Left)
            compare(grid.contentX, 0)
            compare(dashboard.contentY, vertical)

            keyClick(Qt.Key_Tab)
            verify(updateAction.activeFocus, "Tab reaches the synthetic update action")
            verify(reachable(updateAction, scene), "focusing Updates reveals its action")
            const buttonTop = updateAction.mapToItem(dashboard, 0, 0).y
            verify(buttonTop >= 0 && buttonTop + updateAction.height <= dashboard.height)
            compare(updates.updateState, "available")
            keyClick(Qt.Key_Space)
            compare(updates.updateState, "current")
            compare(updateAction.text, "Check")
            keyClick(Qt.Key_Return)
            compare(updates.updateState, "available")
            mouseClick(updateAction)
            compare(updates.updateState, "current")
            keyClick(Qt.Key_Space)
            compare(updates.updateState, "available")

            keyClick(Qt.Key_Tab)
            verify(quote.activeFocus, "Tab reaches the next-quote action")
            verify(reachable(quote, scene), "focusing the quote reveals it")
            const quoteTop = quote.mapToItem(dashboard, 0, 0).y
            verify(quoteTop >= 0 && quoteTop + quote.height <= dashboard.height)
            verify(dashboard.contentY > vertical)
            const initialQuote = quote.quoteIndex
            keyClick(Qt.Key_Return)
            compare(quote.quoteIndex, (initialQuote + 1) % quote.quotes.length)
            keyClick(Qt.Key_Space)
            compare(quote.quoteIndex, initialQuote)
            keyClick(Qt.Key_Backtab)
            verify(updateAction.activeFocus, "reverse Tab returns to the update action")
            verify(reachable(updateAction, scene))
            keyClick(Qt.Key_Backtab)
            verify(grid.activeFocus, "reverse Tab returns to the contribution grid")
            verify(reachable(grid, scene))
            scene.destroy()
        }
    }
    function test_usage_popups() {
        for(let single of [false,true]) {
            let s=sceneAt(320,single), p=open(s,"systemUsage")
            for(let pair of [["storageSelector","diskIndex"],["gpuSelector","gpuIndex"]]) {
                let combo=findChild(p,pair[0]); verify(reachable(combo,s),pair[0]); mouseClick(combo,combo.width/2,combo.height/2); tryVerify(()=>combo.popup.visible)
                let content=combo.popup.contentItem, pos=content.mapToItem(s,0,0)
                verify(pos.x>=-0.5 && pos.y>=-0.5 && pos.x+content.width<=s.width+0.5 && pos.y+content.height<=s.height+0.5,"popup must remain within scene")
                if(pair[0]==="storageSelector") {keyClick(Qt.Key_Down); keyClick(Qt.Key_Return)}
                else {tryVerify(()=>content.itemAtIndex(1)!==null); let option=content.itemAtIndex(1); mouseClick(option,option.width/2,option.height/2)}
                tryCompare(p,pair[1],1)
            }
            s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
        }
    }
    function test_calendar_keyboard_navigation() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            scene.calendarLocaleName = single ? "pt_BR" : "en_US"
            scene.forceActiveFocus()
            const calendar = open(scene, "calendar")
            verify(!calendar.activeFocus, "opening Calendar preserves the current focus")
            compare(calendar.viewMonth, 10)
            compare(calendar.viewYear, 2026)

            for (let tabs = 0; !calendar.activeFocus && tabs < 12; ++tabs)
                keyClick(Qt.Key_Tab)
            verify(calendar.activeFocus, "Tab reaches the calendar")
            const focusRing = findChild(calendar, "calendarKeyboardFocus")
            verify(reachable(focusRing, scene), "the focus indicator fits the compact header")
            const focusOrigin = focusRing.mapToItem(scene, 0, 0)
            verify(focusOrigin.x >= 0 && focusOrigin.x + focusRing.width <= scene.width)
            verify(focusOrigin.y >= 0 && focusOrigin.y + focusRing.height <= scene.height)

            keyClick(Qt.Key_Right)
            compare(calendar.viewMonth, 11)
            compare(calendar.viewYear, 2026)
            keyClick(Qt.Key_Right)
            compare(calendar.viewMonth, 0)
            compare(calendar.viewYear, 2027)
            keyClick(Qt.Key_Left)
            compare(calendar.viewMonth, 11)
            compare(calendar.viewYear, 2026)
            keyClick(Qt.Key_Home)
            verify(calendar.isCurrentMonth)
            compare(findChild(calendar, "calendarTitle").text.toLowerCase(),
                    single ? "novembro 2026" : "november 2026")

            keyClick(Qt.Key_Right)
            scene.closePanel()
            tryVerify(() => scene.centerPill.activeItem === null)
            const reopened = open(scene, "calendar")
            verify(reopened.isCurrentMonth)
            verify(!reopened.activeFocus)
            scene.destroy()
        }
    }
    function test_calendar_shell_in_short_viewport() {
        for (const single of [false, true]) {
            for (const width of [320, 640]) {
                const scene = sceneAt(width, single)
                scene.height = 360
                scene.forceActiveFocus()
                const calendar = open(scene, "calendar")
                const pill = scene.targetPill(scene.controller.activeIslandTarget)
                const grid = findChild(calendar, "calendarGrid")
                const cells = () => grid.contentItem.children.filter(child => child.objectName.startsWith("calendarDay-"))
                tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                          600, "the Calendar shell fits the short scene")
                tryVerify(() => cells().length === 42)
                const monthFits = () => cells().every(cell => {
                    const top = cell.mapToItem(scene, 0, 0).y
                    const bottom = cell.mapToItem(scene, 0, cell.height).y
                    return top >= -0.5 && bottom <= scene.height + 0.5 && reachable(cell, scene)
                })
                verify(monthFits(), "all six calendar weeks remain visible")
                const contentWidth = calendar.width
                const contentHeight = calendar.height
                const cellHeight = cells()[0].height
                const shortShellHeight = pill.height
                for (let tabs = 0; !calendar.activeFocus && tabs < 12; ++tabs)
                    keyClick(Qt.Key_Tab)
                verify(calendar.activeFocus)
                keyClick(Qt.Key_Right)
                compare(calendar.viewMonth, 11)
                tryVerify(monthFits)
                keyClick(Qt.Key_Home)
                verify(calendar.isCurrentMonth)

                scene.height = 720
                tryCompare(pill, "height", contentHeight + 32)
                verify(pill.height > shortShellHeight)
                compare(calendar.width, contentWidth)
                compare(calendar.height, contentHeight)
                compare(cells()[0].height, cellHeight)
                verify(calendar.activeFocus)

                scene.animationsEnabled = true
                scene.height = 360
                tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5)
                tryVerify(monthFits)
                verify(calendar.activeFocus)
                scene.destroy()
            }
        }
    }

    function test_notification_history_header_keyboard() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            scene.forceActiveFocus()
            const panel = open(scene, "notificationsCenter")
            const mute = findChild(panel, "muteButton")
            const clear = findChild(panel, "clearButton")
            const state = scene.notificationHistory
            verify(state.history.length > 0)
            verify(!mute.activeFocus, "opening the history preserves keyboard focus")

            for (let tabs = 0; !mute.activeFocus && tabs < 12; ++tabs)
                keyClick(Qt.Key_Tab)
            verify(mute.activeFocus, "Tab reaches Mute")
            verify(reachable(mute, scene))
            const initialMute = state.dnd
            keyClick(Qt.Key_Space)
            compare(state.dnd, !initialMute)
            keyClick(Qt.Key_Return)
            compare(state.dnd, initialMute)

            keyClick(Qt.Key_Tab)
            verify(clear.activeFocus, "Tab reaches Clear All")
            verify(reachable(clear, scene))
            keyClick(Qt.Key_Backtab)
            verify(mute.activeFocus, "reverse Tab returns to Mute")
            keyClick(Qt.Key_Tab)
            verify(clear.activeFocus)

            if (single) {
                scene.animationsEnabled = true
                keyClick(Qt.Key_Return)
                verify(panel.isClearingAll && !clear.enabled)
                verify(mute.activeFocus, "focus returns during the clear animation")
                const arrival = { notificationId: 99, appName: "New fixture", summary: "Arrived during clear",
                                  body: "", timestamp: 99 }
                state.history = state.history.concat([arrival])
                tryCompare(panel, "isClearingAll", false)
                compare(state.history.length, 1)
                compare(state.history[0].notificationId, arrival.notificationId)
                scene.animationsEnabled = false
                keyClick(Qt.Key_Tab)
                verify(clear.activeFocus)
            }

            keyClick(Qt.Key_Return)
            compare(state.history.length, 0)
            verify(!clear.enabled)
            verify(mute.activeFocus, "focus returns to Mute after clearing history")
            keyClick(Qt.Key_Tab)
            verify(!clear.activeFocus, "Tab skips the disabled clear action")
            scene.destroy()
        }
    }
    function test_notification_group_keyboard_toggle() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            const state = scene.notificationHistory
            const extra = Array.from({ length: 8 }, (_, index) => ({
                notificationId: 100 + index, appName: "Fixture " + index,
                summary: "Synthetic event", body: "", timestamp: index
            }))
            state.history = state.history.concat(extra)
            const ids = state.history.map(entry => entry.notificationId)
            scene.forceActiveFocus()
            const panel = open(scene, "notificationsCenter")
            const list = findChild(panel, "historyList")
            tryVerify(() => list.contentHeight > list.height + 32)
            const group = findChild(panel, "historyGroup-example mail")
            const toggle = findChild(group, "historyGroupToggle")
            verify(toggle && toggle.visible)
            list.contentY = list.originY + 32
            verify(toggle.mapToItem(list, 0, 0).y < 0, "the group header starts partially clipped")

            for (let tabs = 0; !toggle.activeFocus && tabs < 16; ++tabs)
                keyClick(Qt.Key_Tab)
            verify(toggle.activeFocus, "Tab reaches the group header")
            tryVerify(() => toggle.mapToItem(list, 0, 0).y >= 0)
            verify(toggle.mapToItem(list, 0, 0).y + toggle.height <= list.height)

            const chevron = findChild(group, "groupChevron")
            keyClick(Qt.Key_Return)
            verify(group.expanded)
            verify(toggle.activeFocus)
            compare(chevron.rotation, 180)
            keyClick(Qt.Key_Space)
            verify(!group.expanded)
            verify(toggle.activeFocus)
            compare(chevron.rotation, 0)
            compare(state.history.map(entry => entry.notificationId), ids)
            scene.destroy()
        }
    }
    function notificationItem(root, notificationId) {
        if (root.notification?.notificationId === notificationId)
            return root
        for (const child of root.children) {
            const match = notificationItem(child, notificationId)
            if (match)
                return match
        }
        return null
    }

    function addEarlierMail(state) {
        const olderIds = [5, 6]
        state.history = state.history.concat(olderIds.map(id => ({
            notificationId: id, appName: "Example Mail", summary: "Earlier note " + id,
            body: "A synthetic message with enough text to exercise the body toggle in the compact fixture.",
            timestamp: id
        })))
        return [3, ...olderIds]
    }

    function test_notification_group_child_keyboard() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            scene.height = 360
            const state = scene.notificationHistory
            const childIds = addEarlierMail(state)
            const ids = state.history.map(entry => entry.notificationId)
            const panel = open(scene, "notificationsCenter")
            const list = findChild(panel, "historyList")
            const group = findChild(panel, "historyGroup-example mail")
            const toggle = findChild(group, "historyGroupToggle")
            const children = childIds.map(id => notificationItem(group, id))
            verify(children.every(child => child !== null))
            const pill = scene.targetPill(scene.controller.activeIslandTarget)
            verify(pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                   "the compact history panel fits vertically")

            toggle.forceActiveFocus(Qt.TabFocusReason)
            keyClick(Qt.Key_Tab)
            verify(children.every(child => !child.activeFocus), "Tab skips clipped children")
            toggle.forceActiveFocus(Qt.TabFocusReason)
            keyClick(Qt.Key_Return)
            verify(group.expanded)
            const last = children[children.length - 1]
            verify(!reachable(last, scene), "the last child starts below the viewport")
            for (const child of children) {
                keyClick(Qt.Key_Tab)
                verify(child.activeFocus, "Tab reaches the next expanded-group child")
                tryVerify(() => reachable(child, scene), 500, "focusing the child reveals its row")
                compare(child.border.width, 1)
            }
            verify(list.contentY > list.originY, "focusing an offscreen child scrolls the list")
            keyClick(Qt.Key_Return)
            verify(last.expanded && last.activeFocus)
            keyClick(Qt.Key_Space)
            verify(!last.expanded && last.activeFocus)

            scene.animationsEnabled = true
            panel.toggleGroup("example mail")
            verify(!group.expanded)
            verify(toggle.activeFocus, "collapsing the group restores focus to its header")
            tryVerify(() => reachable(toggle, scene), 500, "the header remains in view")
            keyClick(Qt.Key_Tab)
            verify(children.every(child => !child.activeFocus), "reclipped rows stay out of the Tab sequence")
            toggle.forceActiveFocus(Qt.TabFocusReason)
            keyClick(Qt.Key_Return)
            const first = children[0]
            tryVerify(() => reachable(first, scene), 500, "the first child becomes reachable again")
            mouseClick(first, first.width / 3, 8)
            verify(first.expanded, "a pointer click still toggles the child body")
            compare(state.history.map(entry => entry.notificationId), ids)
            scene.destroy()
        }
    }

    function test_notification_child_focus_on_resize() {
        for (const single of [false, true]) {
            const scene = sceneAt(640, single)
            const childIds = addEarlierMail(scene.notificationHistory)
            const panel = open(scene, "notificationsCenter")
            const list = findChild(panel, "historyList")
            const group = findChild(panel, "historyGroup-example mail")
            const toggle = findChild(group, "historyGroupToggle")
            toggle.forceActiveFocus(Qt.TabFocusReason)
            keyClick(Qt.Key_Return)
            const children = childIds.map(id => notificationItem(group, id))
            for (const child of children) {
                keyClick(Qt.Key_Tab)
                verify(child.activeFocus)
            }
            const focused = children[children.length - 1]
            verify(reachable(focused, scene))
            const initialHeight = list.height

            scene.height = 360
            tryVerify(() => list.height < initialHeight)
            verify(focused.activeFocus)
            tryVerify(() => reachable(focused, scene), 600, "the focused child stays in view after shrinking")

            scene.animationsEnabled = true
            keyClick(Qt.Key_Space)
            verify(focused.expanded)
            const beforeWrap = focused.height
            scene.width = 320
            tryVerify(() => list.width <= 256)
            tryVerify(() => focused.height > beforeWrap)
            tryVerify(() => {
                const top = focused.mapToItem(list, 0, 0).y
                return top >= -0.5 && top + focused.height <= list.height + 0.5
            }, 600, "the focused child stays in view after reflow")
            verify(focused.activeFocus)
            keyClick(Qt.Key_Space)
            verify(!focused.expanded)
            scene.height = 720
            tryCompare(list, "height", initialHeight)
            verify(focused.activeFocus)
            tryVerify(() => reachable(focused, scene))

            const mute = findChild(panel, "muteButton")
            mute.forceActiveFocus(Qt.TabFocusReason)
            list.contentY = list.originY
            scene.height = 360
            tryVerify(() => list.height < initialHeight)
            wait(300)
            verify(mute.activeFocus)
            fuzzyCompare(list.contentY, list.originY, 0.5, "an unfocused row does not scroll the viewport")
            scene.destroy()
        }
    }

    function test_notification_child_keyboard_dismissal() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            scene.height = 360
            const state = scene.notificationHistory
            const childIds = addEarlierMail(state)
            let remainingIds = state.history.map(entry => entry.notificationId)
            const panel = open(scene, "notificationsCenter")
            const mute = findChild(panel, "muteButton")
            const historyGroup = () => findChild(panel, "historyGroup-example mail")
            const activeHeader = () => findChild(historyGroup(), "historyGroupToggle")
            scene.animationsEnabled = true

            for (const notificationId of childIds) {
                const group = historyGroup()
                const header = activeHeader()
                header.forceActiveFocus(Qt.TabFocusReason)
                if (!group.expanded) {
                    keyClick(Qt.Key_Return)
                    tryVerify(() => notificationItem(group, notificationId).activeFocusOnTab)
                }
                const row = notificationItem(group, notificationId)
                keyClick(Qt.Key_Tab)
                verify(row.activeFocus)
                const animated = notificationId !== 6
                scene.animationsEnabled = animated
                keyClick(Qt.Key_Delete)
                if (animated) {
                    verify(row.removing, "Delete uses the notification removal animation")
                    verify(header.activeFocus, "focus moves to the group header during removal")
                    keyClick(Qt.Key_Delete)
                }
                if (notificationId === 5)
                    mute.forceActiveFocus(Qt.TabFocusReason)
                remainingIds = remainingIds.filter(id => id !== notificationId)
                tryVerify(() => state.history.length === remainingIds.length)
                compare(state.history.map(entry => entry.notificationId), remainingIds)
                if (notificationId === 3) {
                    tryVerify(() => activeHeader() && activeHeader().activeFocus)
                    verify(reachable(activeHeader(), scene))
                } else {
                    tryVerify(() => mute.activeFocus)
                }
            }
            verify(!historyGroup().isGroup, "the remaining notification becomes a standalone row")
            scene.destroy()
        }
    }

    function test_launcher_clipboard_keyboard() {
        let s=sceneAt(320,false), l=open(s,"launcher"); tryVerify(()=>l.initialFocusItem.activeFocus)
        keyClick(Qt.Key_Right); compare(l.expandedIndex,0); compare(l.actionIndex,0)
        let row=findChild(l,"launcherResult-0"); verify(reachable(row,s)); keyClick(Qt.Key_Return)
        compare(s.lastLauncherIntent.action,"New window"); verify(!s.controller.isOpen)
        tryVerify(()=>s.centerPill.activeItem===null); let c=open(s,"clipboard"); tryVerify(()=>c.initialFocusItem.activeFocus)
        for(let i=0;i<8;i++) keyClick(Qt.Key_Down)
        compare(c.selectedIndex,8); let last=findChild(c,"clipboardItem-a7"); verify(reachable(last,s),"selected last clipboard item")
        keyClick(Qt.Key_Delete); compare(s.clipboardHistory.history.length,8); verify(c.initialFocusItem.activeFocus)
        keyClick(Qt.Key_Escape); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
    }
    function test_clipboard_keyboard_in_short_viewport() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            const entries = Array.from({ length: 11 }, (_, index) => ({
                itemId: "short-" + index, text: "Synthetic text " + index, isImage: false
            }))
            scene.clipboardHistory.history = entries
            const clipboard = open(scene, "clipboard")
            const list = findChild(clipboard, "clipboardList")
            const pill = scene.targetPill(scene.controller.activeIslandTarget)
            const currentRow = () => list.itemAtIndex(clipboard.selectedIndex)
            verify(clipboard.initialFocusItem.activeFocus)
            const beforeResize = 7
            for (let index = 0; index < beforeResize; ++index)
                keyClick(Qt.Key_Down)
            compare(clipboard.selectedIndex, beforeResize)
            tryVerify(() => reachable(currentRow(), scene))

            const initialHeight = list.height
            scene.height = 360
            tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                      600, "the Clipboard panel fits the short window")
            verify(list.height < initialHeight)
            verify(clipboard.initialFocusItem.activeFocus)
            compare(clipboard.selectedIndex, beforeResize)
            tryVerify(() => reachable(currentRow(), scene), 600, "resizing keeps the selected row visible")
            keyClick(Qt.Key_Up)
            compare(clipboard.selectedIndex, beforeResize - 1)
            tryVerify(() => reachable(currentRow(), scene))
            for (let index = beforeResize - 1; index < entries.length - 1; ++index)
                keyClick(Qt.Key_Down)
            compare(clipboard.selectedIndex, entries.length - 1)
            tryVerify(() => reachable(currentRow(), scene))
            keyClick(Qt.Key_Return)
            compare(scene.lastClipboardIntent.itemId, entries[entries.length - 1].itemId)
            compare(scene.lastClipboardIntent.type, "text")
            verify(!scene.controller.isOpen)
            compare(scene.clipboardHistory.history.map(entry => entry.itemId),
                    entries.map(entry => entry.itemId))

            const reopened = open(scene, "clipboard")
            verify(reopened.initialFocusItem.activeFocus)
            keyClick(Qt.Key_8)
            tryCompare(reopened, "query", "8")
            compare(reopened.filtered.length, 1)
            keyClick(Qt.Key_Return)
            compare(scene.lastClipboardIntent.itemId, entries[8].itemId)
            scene.destroy()
        }
    }

    function test_launcher_action_in_short_viewport() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            const launcher = open(scene, "launcher")
            const list = findChild(launcher, "launcherList")
            const pill = scene.targetPill(scene.controller.activeIslandTarget)
            const actionFits = () => {
                const row = list.itemAtIndex(launcher.selectedIndex)
                const action = row && findChild(row, "launcherAction-" + launcher.actionIndex)
                if (!reachable(action, scene))
                    return false
                const top = action.mapToItem(list, 0, 0).y
                const rowY = action.mapToItem(row, 0, 0).y
                return top >= -0.5 && top + action.height <= list.height + 0.5
                    && rowY + action.height <= row.height + 0.5
            }
            verify(launcher.initialFocusItem.activeFocus)
            keyClick(Qt.Key_Right)
            keyClick(Qt.Key_Down)
            compare(launcher.actionIndex, 1)
            tryVerify(actionFits)

            scene.animationsEnabled = true
            scene.height = 220
            tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                      800, "the Launcher fits the short window")
            compare(launcher.actionIndex, 1)
            tryVerify(actionFits, 600, "the selected action is fully visible after resizing")
            verify(launcher.initialFocusItem.activeFocus)
            keyClick(Qt.Key_Up)
            compare(launcher.actionIndex, 0)
            tryVerify(actionFits)
            keyClick(Qt.Key_Left)
            keyClick(Qt.Key_Right)
            keyClick(Qt.Key_Down)
            compare(launcher.actionIndex, 1)
            tryVerify(actionFits, 600, "the selected action is fully visible after animated expansion")
            keyClick(Qt.Key_Return)
            compare(scene.lastLauncherIntent.name, "Workshop Browser")
            compare(scene.lastLauncherIntent.action, "Private window")
            tryVerify(() => !scene.controller.isOpen)
            scene.destroy()
        }
    }

    function test_usage_selectors_in_short_viewport() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            scene.height = 360
            scene.forceActiveFocus()
            const usage = open(scene, "systemUsage")
            const pill = scene.targetPill(scene.controller.activeIslandTarget)
            const storage = findChild(usage, "storageSelector")
            const gpu = findChild(usage, "gpuSelector")
            verify(storage && gpu)
            verify(pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                   "the System Usage panel fits the short window")
            verify(!reachable(gpu, scene), "the lower selector starts outside the scroll viewport")
            for (let tabs = 0; !storage.activeFocus && tabs < 12; ++tabs)
                keyClick(Qt.Key_Tab)
            verify(storage.activeFocus && reachable(storage, scene))
            keyClick(Qt.Key_Tab)
            verify(gpu.activeFocus)
            tryVerify(() => reachable(gpu, scene), 600, "keyboard focus reveals the lower selector")

            keyClick(Qt.Key_Space)
            tryVerify(() => gpu.popup.visible)
            tryVerify(() => {
                const content = gpu.popup.contentItem
                const y = content.mapToItem(scene, 0, 0).y - gpu.popup.padding
                return content.height >= 64 && y >= -0.5 && y + gpu.popup.height <= scene.height + 0.5
            }, 600, "the GPU popup remains within the short scene")
            keyClick(Qt.Key_Down)
            keyClick(Qt.Key_Return)
            tryCompare(usage, "gpuIndex", 1)
            tryVerify(() => gpu.activeFocus && !gpu.popup.visible)
            compare(usage.gpu.name, "Workshop GPU")

            scene.height = 300
            tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5)
            tryVerify(() => gpu.activeFocus && reachable(gpu, scene))
            keyClick(Qt.Key_Backtab)
            tryVerify(() => storage.activeFocus && reachable(storage, scene))
            compare(usage.diskIndex, 0)
            scene.destroy()
        }
    }

    function test_long_tray_menu_in_short_viewport() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            const parentIndex = 12
            const roots = Array.from({ length: 16 }, (_, index) => ({
                id: "root-" + index, text: "Synthetic action " + index, enabled: index !== 4
            }))
            const leaves = Array.from({ length: 16 }, (_, index) => ({
                id: "leaf-" + index, text: "Synthetic nested action " + index
            }))
            roots[parentIndex].children = leaves
            scene.trayApplications = [{ id: "short-tray", title: "Synthetic tray menu", children: roots }]
            scene.trayVisible = true
            const menu = open(scene, "systemTray_0")
            const pill = scene.targetPill(scene.controller.activeIslandTarget)
            const scroll = findChild(menu, "trayScroll")
            function selectedRowFits() {
                const entry = menu.displayedItems[menu.selectedIndex]
                const row = entry && findChild(menu, "trayItem-" + entry.id)
                if (!reachable(row, scene))
                    return false
                const top = row.mapToItem(scroll, 0, 0).y
                return top >= -0.5 && top + row.height <= scroll.height + 0.5
            }

            tryVerify(() => menu.activeFocus)
            for (let key = 0; menu.selectedIndex < parentIndex && key < roots.length; ++key)
                keyClick(Qt.Key_Down)
            compare(menu.selectedIndex, parentIndex)
            tryVerify(selectedRowFits)
            scene.animationsEnabled = true
            scene.height = 360
            tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                      800, "the long tray menu fits the short window")
            compare(menu.selectedIndex, parentIndex)
            tryVerify(selectedRowFits)

            keyClick(Qt.Key_Right)
            compare(menu.menuStack.length, 2)
            for (let index = 1; index < leaves.length; ++index)
                keyClick(Qt.Key_Down)
            compare(menu.selectedIndex, leaves.length - 1)
            tryVerify(selectedRowFits)
            keyClick(Qt.Key_Left)
            compare(menu.menuStack.length, 1)
            compare(menu.selectedIndex, parentIndex)
            tryVerify(selectedRowFits)

            keyClick(Qt.Key_Right)
            compare(menu.selectedIndex, 0)
            tryVerify(selectedRowFits)
            keyClick(Qt.Key_Return)
            compare(scene.lastTrayIntent.applicationId, "short-tray")
            compare(scene.lastTrayIntent.itemId, leaves[0].id)
            compare(scene.lastTrayIntent.path, [roots[parentIndex].id])
            tryVerify(() => !scene.controller.isOpen)
            scene.destroy()
        }
    }

    function test_wallpaper_gallery_in_short_viewport() {
        for (const single of [false, true]) {
            const scene = sceneAt(320, single)
            const panel = open(scene, "wallpaper")
            const pill = scene.targetPill(scene.controller.activeIslandTarget)
            const gallery = findChild(panel, "wallpaperGallery")
            const selectedCard = () => findChild(panel, "wallpaperCard-" + panel.selectedIndex)
            function selectedCardFits() {
                const card = selectedCard()
                if (!card || !reachable(card, scene))
                    return false
                const top = card.mapToItem(gallery, 0, 0)
                const title = findChild(card, "wallpaperTitle")
                return top.x >= -0.5 && top.x + card.width <= gallery.width + 0.5
                    && top.y >= -0.5 && top.y + card.height <= gallery.height + 0.5
                    && reachable(title, scene) && wallpaperCardReady(panel)
            }

            verify(panel.initialFocusItem.activeFocus)
            keyClick(Qt.Key_End)
            compare(panel.selectedIndex, panel.results.length - 1)
            tryVerify(selectedCardFits)
            const normalWidth = selectedCard().width
            const normalHeight = selectedCard().height
            scene.animationsEnabled = true
            scene.height = 220
            tryVerify(() => pill.mapToItem(scene, 0, pill.height).y <= scene.height + 0.5,
                      800, "the Wallpaper shell fits the short scene")
            tryVerify(selectedCardFits, 800, "the full selected card follows the resized gallery")
            verify(panel.initialFocusItem.activeFocus && reachable(panel.initialFocusItem, scene))
            compare(panel.selectedIndex, panel.results.length - 1)
            const card = selectedCard()
            verify(card.width < normalWidth && card.height < normalHeight)
            fuzzyCompare(card.width / card.height, normalWidth / normalHeight, 0.01)

            keyClick(Qt.Key_Left)
            compare(panel.selectedIndex, panel.results.length - 2)
            tryVerify(selectedCardFits)
            keyClick(Qt.Key_Right)
            compare(panel.selectedIndex, panel.results.length - 1)
            tryVerify(selectedCardFits)
            keyClick(Qt.Key_B)
            keyClick(Qt.Key_L)
            keyClick(Qt.Key_U)
            compare(panel.query, "blu")
            compare(panel.results.length, 1)
            compare(panel.results[0].id, "wall-2")
            tryVerify(selectedCardFits)
            for (let index = 0; index < 3; ++index)
                keyClick(Qt.Key_Backspace)
            compare(panel.query, "")
            keyClick(Qt.Key_End)
            tryVerify(selectedCardFits)
            keyClick(Qt.Key_Return)
            compare(scene.lastWallpaperIntent.id, "wall-8")
            compare(scene.wallpaperState.appliedId, "wall-8")
            tryVerify(() => !scene.controller.isOpen)
            scene.destroy()
        }
    }

    function test_popup_resize() {
        let s=sceneAt(320,false), p=open(s,"systemUsage"), combo=findChild(p,"gpuSelector")
        mouseClick(combo,combo.width/2,combo.height/2); tryVerify(()=>combo.popup.visible)
        for(let w of [640,1280,320]) {
            s.width=w; wait(100); verify(combo.popup.visible)
            let item=combo.popup.contentItem, pt=item.mapToItem(s,0,0)
            verify(pt.x>=-0.5 && pt.y>=-0.5 && pt.x+item.width<=s.width+0.5 && pt.y+item.height<=s.height+0.5,"popup bounds after resize "+w)
        }
        keyClick(Qt.Key_Escape); verify(!combo.popup.visible); s.closePanel(); s.destroy()
    }
    function test_music_controls() {
        for(let route of ["center","right","single"]) {
            let s=sceneAt(320,route==="single"); s.mediaMode=1; s.rightMode=route==="right" ? "music" : "control_center"; s.syntheticState.longTitle="A long synthetic title to exercise compact elision"
            let p=open(s,"music"), next=findChild(p,"music-next"), previous=findChild(p,"music-previous"), play=findChild(p,"music-play"), shuffle=findChild(p,"music-shuffle"), loop=findChild(p,"music-loop"), slider=findChild(p,"musicProgress")
            for(let item of [next,previous,play,shuffle,loop,slider]) verify(reachable(item,s),"music control "+item.objectName)
            mouseClick(next,next.width/2,next.height/2); compare(s.syntheticState.track,1); mouseClick(previous,previous.width/2,previous.height/2); compare(s.syntheticState.track,0)
            mouseClick(play,play.width/2,play.height/2); compare(s.mediaMode,2); mouseClick(shuffle,shuffle.width/2,shuffle.height/2); verify(s.syntheticState.shuffle)
            mouseClick(loop,loop.width/2,loop.height/2); verify(s.syntheticState.loop)
            let old=s.syntheticState.position; mouseDrag(slider,slider.handle.x+slider.handle.width/2,slider.height/2,30,0,Qt.LeftButton); verify(s.syntheticState.position>old)
            s.closePanel(); tryVerify(()=>!s.controller.isRemoving); s.destroy()
        }
    }
    function test_music_keyboard_seek() {
        for (const route of ["center", "right", "single"]) {
            const scene = sceneAt(320, route === "single")
            scene.mediaMode = 1
            scene.rightMode = route === "right" ? "music" : "control_center"
            scene.forceActiveFocus()
            const panel = open(scene, "music")
            const slider = findChild(panel, "musicProgress")
            verify(reachable(slider, scene), route + " slider is inside the scene")
            verify(!slider.activeFocus, route + " Music does not autofocus")

            let tabs = 0
            while (!slider.activeFocus && tabs < 12) {
                keyClick(Qt.Key_Tab)
                ++tabs
            }
            verify(slider.activeFocus, route + " slider reachable through Tab")
            console.info("Music slider tabs", route, tabs)
            const initial = scene.syntheticState.position
            keyClick(Qt.Key_Right)
            verify(scene.syntheticState.position > initial)
            keyClick(Qt.Key_Left)
            fuzzyCompare(scene.syntheticState.position, initial, 0.001)

            scene.mediaMode = 0
            verify(!slider.enabled)
            keyClick(Qt.Key_Right)
            compare(scene.syntheticState.position, initial)
            scene.closePanel()
            tryVerify(() => !scene.controller.isRemoving)
            scene.destroy()
        }
    }
    function test_control_wrapper_mouse() {
        let s=sceneAt(320,false), p=open(s,"controlCenter"); verify(p.contentWidth>p.width)
        let volume=findChild(p,"volumeSlider"), mute=findChild(volume,"muteIcon"); verify(reachable(mute,s),"volume mute before scroll")
        mouseClick(mute,mute.width/2,mute.height/2); verify(s.syntheticState.volumeMuted)
        mouseDrag(p,200,100,-180,0,Qt.LeftButton); tryVerify(()=>p.contentX>0); tryVerify(()=>!p.moving,2000)
        let performance=findChild(p,"performanceSelect"); verify(reachable(performance,s),"bottom control after drag")
        let bt=findChild(p,"bluetoothTile"); verify(reachable(bt,s),"right-side tile after drag"); mouseClick(bt,bt.width-20,bt.height/2); compare(p.activePageIndex,2)
        s.closePanel(); tryVerify(()=>!s.controller.isRemoving); s.destroy()
    }
    function test_tray_nested_mouse() {
        let s=sceneAt(320,false), p=open(s,"systemTray_0")
        let output=findChild(p,"trayItem-output"); verify(reachable(output,s)); mouseClick(output,40,16); compare(p.menuStack.length,2); wait(80)
        let advanced=findChild(p,"trayItem-advanced"); verify(reachable(advanced,s)); mouseClick(advanced,40,16); compare(p.menuStack.length,3); wait(80)
        let action=findChild(p,"trayItem-example"); verify(reachable(action,s)); mouseClick(action,40,16); compare(s.lastTrayIntent.itemId,"example"); verify(!s.controller.isOpen)
        tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
    }
    function test_long_tray_scroll_and_close() {
        let s=sceneAt(320,false), entries=[]; for(let i=0;i<18;i++) entries.push({id:"entry"+i,text:"Synthetic item "+i,enabled:true})
        s.trayApplications=[{id:"long",title:"Long synthetic menu",children:entries}]; let p=open(s,"systemTray_0"), scroll=findChild(p,"trayScroll")
        verify(scroll.contentHeight>scroll.height); let flick=scroll.contentItem
        for(let i=0;i<12 && flick.contentY<flick.contentHeight-flick.height-2;i++) {mouseWheel(scroll,40,scroll.height/2,0,-120,Qt.NoButton,Qt.NoModifier); wait(80)}
        tryVerify(()=>!flick.moving,2000); let last=findChild(p,"trayItem-entry17"); verify(reachable(last,s),"last tray item must be reachable by scrolling")
        mouseClick(last,40,16); compare(s.lastTrayIntent.itemId,"entry17"); verify(!s.controller.isOpen); s.destroy()
    }
    function test_animated_resize_and_reopen() {
        for(let name of ["dashboard","music","systemUsage","controlCenter","wallpaper"]) {
            let s=sceneAt(1280,false); s.animationsEnabled=true; s.requestNamedPanel(name)
            let pill=s.targetPill(s.controller.activeIslandTarget); tryVerify(()=>pill.activeItem!==null); tryVerify(()=>pill.openProgress>0 && pill.openProgress<1,1000)
            s.width=320
            for(let i=0;i<3;i++) {wait(80); let pos=pill.mapToItem(s,0,0); verify(pos.x>=15 && pos.x+pill.width<=s.width-15,name+" animated bounds")}
            tryVerify(()=>pill.openProgress>0.99,1500); s.closePanel(); tryVerify(()=>s.controller.isRemoving); wait(50); s.width=640; s.requestNamedPanel("calendar")
            tryVerify(()=>s.controller.currentPanel==="calendar" && s.controller.isOpen,2500); s.animationsEnabled=false
            tryVerify(()=>s.centerPill.activeItem!==null); s.width=1280; s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
        }
    }
    function test_latest_input_focus() {
        const scene = sceneAt(320, true)
        scene.animationsEnabled = true
        const wallpaper = open(scene, "wallpaper")
        const center = scene.centerPill
        tryCompare(center, "openProgress", 1, 1200)
        tryVerify(() => wallpaper.initialFocusItem.activeFocus)
        keyClick(Qt.Key_C)
        compare(wallpaper.query, "c")

        const loaded = []
        center.activeItemChanged.connect(() => {
            if (center.activeItem)
                loaded.push(center.activeItem.objectName)
        })
        scene.requestNamedPanel("launcher")
        verify(scene.controller.isRemoving)
        compare(scene.pendingPanel, "launcher")
        scene.requestNamedPanel("clipboard")
        compare(scene.pendingPanel, "clipboard")
        tryCompare(scene.controller, "currentPanel", "clipboard", 1800)
        tryVerify(() => center.activeItem && center.activeItem.objectName === "clipboardPanel")
        const clipboard = center.activeItem
        tryVerify(() => clipboard.initialFocusItem.activeFocus)
        verify(loaded.includes("clipboardPanel") && !loaded.includes("launcher"))
        compare(scene.pendingPanel, "")
        keyClick(Qt.Key_N)
        keyClick(Qt.Key_O)
        compare(clipboard.query, "no")
        compare(scene.lastClipboardIntent, null)

        scene.closePanel()
        tryVerify(() => center.activeItem === null && !scene.controller.isRemoving, 1200)
        verify(!scene.controller.isOpen && scene.activeFocus)
        const reopened = open(scene, "wallpaper")
        tryVerify(() => reopened.initialFocusItem.activeFocus)
        compare(reopened.query, "")
        keyClick(Qt.Key_R)
        compare(reopened.query, "r")
        compare(scene.lastWallpaperIntent, null)
        scene.closePanel()
        tryVerify(() => center.activeItem === null && !scene.controller.isRemoving, 1200)
        scene.destroy()
    }
    function wallpaperCardReady(panel) {
        const card = panel && findChild(panel, "wallpaperCard-" + panel.selectedIndex)
        const image = card && findChild(card, "wallpaperSoftwareImage")
        return image && image.visible && image.status === Image.Ready
    }

    function test_wallpaper_loader_lifecycle_data() {
        return [{ tag: "immediate" }, { tag: "loader-ready" }, { tag: "gallery-ready" }]
    }

    function test_wallpaper_loader_lifecycle(data) {
        const scene = sceneAt(320, true)
        scene.wallpaperState.appliedId = "wall-6"
        scene.requestNamedPanel("wallpaper")
        if (data.tag !== "immediate")
            tryVerify(() => scene.centerPill.activeItem !== null)
        if (data.tag === "gallery-ready")
            tryVerify(() => wallpaperCardReady(scene.centerPill.activeItem))
        console.info("Wallpaper close readiness",
                     scene.centerPill.activeItem !== null,
                     !!wallpaperCardReady(scene.centerPill.activeItem))
        scene.closePanel()
        tryVerify(() => scene.centerPill.activeItem === null && !scene.controller.isRemoving)
        verify(!scene.controller.isOpen)
        console.info("Wallpaper first close settled")

        scene.requestNamedPanel("wallpaper")
        tryVerify(() => scene.centerPill.activeItem !== null)
        const panel = scene.centerPill.activeItem
        tryVerify(() => panel.initialFocusItem.activeFocus)
        tryVerify(() => wallpaperCardReady(panel))
        compare(panel.query, "")
        compare(panel.results[panel.selectedIndex].id, "wall-6")
        console.info("Wallpaper reopened with ready selection")
        panel.query = "No matching fixture"
        compare(panel.results.length, 0)
        panel.query = ""
        compare(panel.results[panel.selectedIndex].id, "wall-6")
        console.info("Wallpaper final close after query reset")
        scene.closePanel()
        tryVerify(() => scene.centerPill.activeItem === null && !scene.controller.isRemoving)
        scene.destroy()
    }
    function test_compact_transient_gesture_priority() {
        let s=sceneAt(320,false), t=s.transientState; mouseMove(s,5,700)
        t.showOsd("Volume","50%",0.5,false,true,"♫",5000); t.showNotification("Demo","Critical","Synthetic long message for narrow layout.",true); wait(80)
        verify(t.notificationActive && t.osdOpacity===0); verify(!s.leftPill.visible && !s.rightPill.visible)
        t.showOsd("Brightness","70%",0.7,false,true,"☼",5000); verify(t.notificationActive && t.osdOpacity===0)
        let area=findChild(t,"notificationMouse"); verify(reachable(area,s)); mouseDrag(area,area.width/2,area.height/2,-120,0,Qt.LeftButton); tryVerify(()=>!t.notificationActive); tryVerify(()=>s.centerPill.hasActiveOsd)
        t.clear(); s.destroy()
    }
    function test_history_long_scroll() {
        let s=sceneAt(320,true), items=[]
        for(let i=0;i<15;i++) items.push({notificationId:100+i,appName:"Synthetic "+i,summary:"A deliberately long fictional title for item "+i,body:"Synthetic long text for layout validation.",timestamp:i})
        s.notificationHistory.history=items; let p=open(s,"notificationsCenter"), list=findChild(p,"historyList"); verify(list.contentHeight>list.height)
        for(let i=0;i<40 && list.contentY<list.contentHeight-list.height-2;i++) {mouseWheel(list,list.width/2,list.height/2,0,-120,Qt.NoButton,Qt.NoModifier); wait(60)}
        tryVerify(()=>!list.moving,2000); let last=findChild(p,"historyGroup-synthetic 14"); verify(reachable(last,s),"last notification reachable after mouse scrolling")
        let item=visibleChild(last,"historyItem"), remove=visibleChild(item,"removeItemButton"); verify(reachable(remove,s)); mouseClick(remove,remove.width/2,remove.height/2); compare(s.notificationHistory.history.length,14)
        s.closePanel(); tryVerify(()=>s.centerPill.activeItem===null); s.destroy()
    }
    function test_history_expansion_removal_and_clear() {
        let s=sceneAt(320,false), p=open(s,"notificationsCenter"), g=findChild(p,"historyGroup-example mail"); verify(reachable(g,s)); mouseClick(g,30,30); verify(p.expandedGroups["example mail"]); wait(50)
        let item=visibleChild(g,"historyItem"), button=visibleChild(item,"removeItemButton"); verify(reachable(button,s),"expanded notification remove"); mouseClick(button,button.width/2,button.height/2); compare(s.notificationHistory.history.length,3)
        let mute=findChild(p,"muteButton"), clear=findChild(p,"clearButton"); verify(reachable(mute,s)); mouseClick(mute,mute.width/2,mute.height/2); verify(s.notificationHistory.dnd)
        verify(reachable(clear,s)); mouseClick(clear,clear.width/2,clear.height/2); compare(s.notificationHistory.history.length,0); verify(findChild(p,"emptyHistory").visible)
    }
}
