import QtQuick
import QtTest
import qs.Modules.Bar.Components as Fixtures
import "../../experiments/visual/preview" as P

TestCase {
    name: "IntegratedIslandPreview"
    visible: true; width: 1280; height: 720; when: windowShown
    Component { id: factory; P.PreviewScene { width: 640; height: 200 } }
    function test_layout_and_interactions() {
        let scene=createTemporaryObject(factory,this)
        verify(scene !== null && scene.visible)
        compare(scene.leftPill.width,36); compare(scene.leftPill.height,36)
        compare(scene.leftPill.radius,18)
        compare(scene.leftPill.x,Math.max(16,Math.round(scene.centerPill.x-10-scene.leftPill.width)))
        compare(scene.rightPill.x,Math.min(640-scene.rightPill.width-16,Math.round(scene.centerPill.x+scene.centerPill.width+10)))
        compare(scene.leftPill.parent.y,8)
        scene.animationsEnabled=false; mouseClick(scene.leftPill,18,18,Qt.LeftButton); wait(80)
        verify(scene.controller.isOpen)
        compare(scene.leftPill.width,scene.leftPill.activeItem.implicitWidth+32); compare(scene.leftPill.height,scene.leftPill.activeItem.implicitHeight+32)
        verify(scene.leftPill.activeItem !== null)
        mouseClick(scene.leftPill,18,18,Qt.LeftButton); verify(scene.controller.isOpen)
        scene.closePanel(); compare(scene.leftPill.width,36)
        verify(!scene.controller.isRemoving)
        scene.showWorkspaces=true; wait(100); verify(scene.leftPill.width>36)
        let baseWidth=scene.centerPill.width
        scene.clockSeconds=true; wait(80); verify(scene.centerPill.width>baseWidth)
        compare(scene.centerPill.width,scene.clock.implicitWidth+20)
        scene.clockShowDate=true; wait(80); verify(scene.centerPill.width>baseWidth)
        scene.clock24h=false; wait(80)
        compare(scene.leftPill.x,Math.max(16,Math.round(scene.centerPill.x-10-scene.leftPill.width)))
        scene.clockSeconds=false; scene.clockShowDate=false; scene.clock24h=true
        scene.width=320; wait(50)
        scene.sample(1); wait(80)
        verify(!scene.centerPill.visible, "overlapping inactive center is hidden")
        scene.sample(0); wait(80)
        fuzzyCompare(scene.centerPill.x,(320-scene.centerPill.width)/2,0.5)
        verify(scene.leftPill.x>=16)
        scene.width=1280; wait(50)
        fuzzyCompare(scene.centerPill.x,(1280-scene.centerPill.width)/2,0.5)
        scene.width=320; wait(50)
        let img=grabImage(scene); compare(img.width,320); compare(img.height,200)
        verify(img.pixel(Math.round(scene.centerPill.x+scene.centerPill.width/2),26).r < 0.2)
    }
    function test_right_modes_and_switch() {
        let scene=createTemporaryObject(factory,this)
        scene.animationsEnabled=false
        compare(scene.rightPill.width,36)
        mouseClick(scene.rightPill,10,18,Qt.LeftButton)
        compare(scene.controller.activeIslandTarget,"right"); verify(scene.controller.isOpen)
        scene.toggleRight(); verify(!scene.controller.isOpen)
        scene.mediaMode=1; compare(scene.rightPill.width,36)
        scene.mediaMode=2; compare(scene.rightPill.width,58)
        scene.trayVisible=true; wait(60); compare(scene.rightPill.width,92)
        scene.openPanel(); compare(scene.controller.activeIslandTarget,"left")
        scene.toggleRight(); compare(scene.controller.activeIslandTarget,"right")
        verify(scene.controller.isOpen && !scene.controller.isRemoving)
        compare(scene.leftPill.openProgress,0); compare(scene.rightPill.openProgress,1)
        tryVerify(function(){return scene.leftPill.activeItem===null && scene.rightPill.activeItem!==null})
        scene.togglePanel(); compare(scene.controller.activeIslandTarget,"left")
        compare(scene.rightPill.openProgress,0); compare(scene.leftPill.openProgress,1)
        scene.closePanel(); verify(!scene.controller.isOpen && !scene.controller.isRemoving)
        scene.width=320; scene.toggleRight(); wait(60)
        verify(!scene.centerPill.visible, "overlapping inactive center is hidden")
    }
    function test_animated_target_switch() {
        let scene=createTemporaryObject(factory,this)
        scene.openPanel(); tryCompare(scene.leftPill,"openProgress",1,1500)
        scene.toggleRight(); tryCompare(scene.rightPill,"openProgress",1,2000)
        compare(scene.controller.activeIslandTarget,"right"); compare(scene.leftPill.openProgress,0)
        scene.toggleRight(); wait(60); scene.toggleRight()
        tryCompare(scene.rightPill,"openProgress",1,1500); verify(scene.controller.isOpen)
        scene.toggleRight(); wait(50); scene.animationsEnabled=false
        tryVerify(function(){return !scene.controller.isRemoving}); compare(scene.rightPill.openProgress,0)
    }
    function test_center_geometry_and_loader() {
        let scene=createTemporaryObject(factory,this)
        scene.animationsEnabled=false
        let idle=scene.clock.implicitWidth+20
        compare(scene.centerPill.width,idle)
        mouseClick(scene.clock,scene.clock.width/2,scene.clock.height/2,Qt.LeftButton)
        compare(scene.controller.activeIslandTarget,"center"); compare(scene.controller.effectivePanel,"calendar")
        tryVerify(function(){return scene.centerPill.activeItem!==null})
        for (let progress of [0,0.15,0.5,0.85,1]) {
            scene.centerPill.openProgress=progress; wait(20)
            fuzzyCompare(scene.centerPill.width,idle+(scene.centerPill.activeItem.implicitWidth+32-idle)*progress,0.0001)
            fuzzyCompare(scene.centerPill.height,36+(scene.centerPill.activeItem.implicitHeight+32-36)*progress,0.0001)
            fuzzyCompare(scene.centerPill.radius,18+14*progress,0.0001)
            compare(scene.centerPill.x,Math.round((scene.width-scene.centerPill.width)/2))
            fuzzyCompare(scene.centerPill.idleOpacity,Math.min(1,Math.max(0,1-progress/0.15)),0.0001)
            fuzzyCompare(scene.centerPill.panelOpacity,Math.min(1,Math.max(0,(progress-0.2)/0.8)),0.0001)
            fuzzyCompare(scene.centerPill.panelScale,0.94+0.06*Math.min(1,Math.max(0,(progress-0.15)/0.85)),0.0001)
        }
        scene.controller.isOpen=false; scene.controller.isRemoving=true
        for (let progress of [0,0.15,0.5,0.85,1]) {
            scene.centerPill.openProgress=progress
            fuzzyCompare(scene.centerPill.panelOpacity,Math.min(1,Math.max(0,(progress-0.4)/0.6)),0.0001)
            fuzzyCompare(scene.centerPill.panelScale,0.94+0.06*Math.min(1,Math.max(0,(progress-0.3)/0.7)),0.0001)
        }
        scene.centerPill.openProgress=1; scene.closePanel()
        tryVerify(function(){return scene.centerPill.activeItem===null})
        compare(scene.centerPill.openProgress,0)
    }
    function test_three_target_coordination() {
        let scene=createTemporaryObject(factory,this); scene.animationsEnabled=false
        for (let pair of [["left","center"],["center","left"],["center","right"],["right","center"],["left","right"],["right","left"]]) {
            if (scene.controller.isOpen) scene.closePanel()
            scene.requestPanel(pair[0]); scene.requestPanel(pair[1]); wait(40)
            compare(scene.controller.activeIslandTarget,pair[1]); verify(scene.controller.isOpen)
            compare(scene.leftPill.openProgress,pair[1]==="left"?1:0)
            compare(scene.centerPill.openProgress,pair[1]==="center"?1:0)
            compare(scene.rightPill.openProgress,pair[1]==="right"?1:0)
            compare(scene.controller.effectivePanel,pair[1]==="left"?"dashboard":pair[1]==="center"?"calendar":"controlCenter")
        }
        scene.mediaMode=2; scene.requestPanel("right"); compare(scene.controller.effectivePanel,"music")
        scene.clockShowDate=true; wait(100)
        compare(scene.centerPill.width,scene.clock.implicitWidth+20)
        for(let width of [320,640,1280,1920]) {
            scene.width=width; scene.requestPanel("center"); wait(30)
            compare(scene.centerPill.x,Math.round((width-scene.centerPill.width)/2))
            if (width === 320) verify(!scene.rightPill.visible, "inactive pill is hidden when it would overlap")
            scene.closePanel()
        }
    }
    function test_center_interruption_and_pending() {
        let scene=createTemporaryObject(factory,this)
        scene.toggleCenter(); wait(50); scene.clockSeconds=true; scene.clockShowDate=true
        tryCompare(scene.centerPill,"openProgress",1,1500)
        scene.closePanel(); wait(50); verify(scene.centerPill.openProgress>0 && scene.centerPill.openProgress<1)
        scene.toggleCenter(); wait(50); scene.clockSeconds=true; scene.clockShowDate=true
        tryCompare(scene.centerPill,"openProgress",1,1500)
        verify(scene.controller.isOpen && !scene.controller.isRemoving)
        scene.requestPanel("left"); wait(40)
        scene.controller.checkFinishClosing(); verify(scene.controller.isRemoving)
        scene.requestPanel("right")
        tryCompare(scene.rightPill,"openProgress",1,2500)
        compare(scene.controller.activeIslandTarget,"right"); compare(scene.pendingTarget,"")
        compare(scene.centerPill.openProgress,0); compare(scene.leftPill.openProgress,0)
        scene.requestPanel("center"); wait(50); scene.animationsEnabled=false
        tryVerify(function(){return scene.controller.activeIslandTarget==="center" && scene.controller.isOpen})
        compare(scene.centerPill.openProgress,1); compare(scene.rightPill.openProgress,0)
        scene.animationsEnabled=true; scene.closePanel(); tryCompare(scene.centerPill,"openProgress",0,1500)
        tryVerify(function(){return !scene.controller.isRemoving})
        tryCompare(scene.centerPill,"width",scene.clock.implicitWidth+20,1000)
    }
    function test_workspace_synthetic_states() {
        let scene=createTemporaryObject(factory,this); scene.animationsEnabled=false; scene.showWorkspaces=true
        wait(100)
        let one=findChild(scene.leftPill,"workspace-1"), two=findChild(scene.leftPill,"workspace-2"), three=findChild(scene.leftPill,"workspace-3")
        verify(one !== null && two !== null && three !== null)
        compare(one.width,18); compare(two.width,6); compare(one.height,6)
        scene.activeWorkspace=2; wait(30); compare(one.width,6); compare(two.width,18)
        let occupied=findChild(scene.leftPill,"indicator-3"), empty=findChild(scene.leftPill,"indicator-4")
        verify(occupied.color.a>empty.color.a)
        scene.activeWorkspace=3; scene.activeWorkspace=4; scene.activeWorkspace=5; wait(30)
        compare(findChild(scene.leftPill,"workspace-5").width,18)
    }
    function test_workspace_click_through_host() {
        let scene=createTemporaryObject(factory,this); scene.animationsEnabled=false; scene.showWorkspaces=true
        wait(100)
        let one=findChild(scene.leftPill,"workspace-1"), two=findChild(scene.leftPill,"workspace-2")
        verify(one !== null && two !== null && two.visible)
        let before=findChild(scene.leftPill,"indicator-1").color.a
        mouseClick(two,two.width/2,two.height/2,Qt.LeftButton); wait(50)
        compare(scene.activeWorkspace,2); compare(two.width,18); compare(one.width,6)
        verify(findChild(scene.leftPill,"indicator-1").color.a !== before)
        mouseClick(two,two.width/2,two.height/2,Qt.LeftButton); compare(scene.activeWorkspace,2)
        scene.animationsEnabled=true
        let three=findChild(scene.leftPill,"workspace-3"), four=findChild(scene.leftPill,"workspace-4")
        mouseClick(three,three.width/2,three.height/2,Qt.LeftButton); wait(40)
        mouseClick(four,four.width/2,four.height/2,Qt.LeftButton); wait(40)
        scene.animationsEnabled=false; wait(50)
        compare(scene.activeWorkspace,4); compare(four.width,18); compare(three.width,6)
    }
    Component { id: mediaFactory; Fixtures.SyntheticMedia { width:42; height:36; showMedia:true; playing:true; animationsEnabled:false } }
    function test_media_deterministic_levels() {
        let media=createTemporaryObject(mediaFactory,this)
        let bars=findChild(media,"visualizer"), first=findChild(media,"bar-0"), second=findChild(media,"bar-1")
        verify(bars !== null && bars.visible && first !== null && second !== null)
        media.levels=[0,50,100,0]; wait(30)
        compare(first.height,3); compare(second.height,11.5); compare(findChild(media,"bar-2").height,20)
        media.levels=[100,0,50,100]; compare(first.height,20); compare(second.height,3)
        media.playing=false; verify(!bars.visible)
    }
    function test_workspace_animated_changes() {
        let scene=createTemporaryObject(factory,this); scene.showWorkspaces=true; wait(350)
        scene.activeWorkspace=2; wait(50); scene.activeWorkspace=4; wait(400)
        compare(findChild(scene.leftPill,"workspace-4").width,18)
        compare(findChild(scene.leftPill,"workspace-2").width,6)
    }
    function test_single_idle_and_routing() {
        let scene=createTemporaryObject(factory,this); scene.animationsEnabled=false
        scene.showWorkspaces=true; scene.trayVisible=true; scene.activeWorkspace=3
        scene.singlePill=true; wait(100)
        verify(!scene.leftPill.visible && !scene.rightPill.visible)
        let star=findChild(scene.centerPill,"singleStar"), bars=findChild(scene.centerPill,"singleVisualizer")
        verify(star !== null && star.visible && scene.clock.visible && bars !== null && !bars.visible)
        compare(scene.centerPill.width,scene.centerPill.clock.implicitWidth+20+8+20)
        let idle=scene.centerPill.width
        scene.mediaMode=1; wait(20); verify(!bars.visible)
        scene.mediaMode=2; wait(20); verify(bars.visible); compare(scene.centerPill.width,idle+8+14)
        scene.clockSeconds=true; wait(20); verify(scene.centerPill.width>idle+8+14)
        let beforeDate=scene.centerPill.width; scene.clockShowDate=true; wait(20); verify(scene.centerPill.width>beforeDate)
        scene.clock24h=false; wait(20)
        for (let width of [320,640,1280,1920]) { scene.width=width; wait(20); compare(scene.centerPill.x,Math.round((width-scene.centerPill.width)/2)) }
        scene.width=640; wait(20)
        mouseClick(star,10,10,Qt.LeftButton); compare(scene.controller.activeIslandTarget,"center"); compare(scene.controller.effectivePanel,"dashboard")
        scene.closePanel(); mouseClick(scene.clock,scene.clock.width/2,scene.clock.height/2,Qt.LeftButton)
        compare(scene.controller.effectivePanel,"calendar"); scene.closePanel()
        mouseClick(bars,7,8,Qt.LeftButton); compare(scene.controller.effectivePanel,"music"); scene.closePanel()
        scene.requestNamedPanel("controlCenter"); compare(scene.controller.activeIslandTarget,"center"); compare(scene.controller.effectivePanel,"controlCenter"); scene.closePanel()
        scene.singlePill=false; wait(20); verify(scene.leftPill.visible && scene.rightPill.visible)
        verify(scene.showWorkspaces && scene.trayVisible); compare(scene.activeWorkspace,3)
        scene.rightMode="control_center"; verify(!scene.controller.showMediaOnRight)
        scene.rightMode="music"; scene.mediaMode=0; verify(scene.controller.showMediaOnRight)
        scene.rightMode="auto"; verify(!scene.controller.showMediaOnRight); scene.mediaMode=1; verify(scene.controller.showMediaOnRight)
        scene.mediaAvailable=false; scene.mediaPlaying=true; scene.singlePill=true; wait(30)
        verify(!scene.controller.showMediaOnRight && bars.visible, "metadata and playback are independent")
    }
    function test_single_mode_during_transition() {
        let scene=createTemporaryObject(factory,this)
        scene.openPanel(); wait(80); scene.singlePill=true; wait(100)
        verify(!scene.controller.isOpen && !scene.controller.isRemoving); compare(scene.leftPill.openProgress,0); compare(scene.pendingTarget,"")
        scene.requestNamedPanel("dashboard"); tryCompare(scene.centerPill,"openProgress",1,1500)
        scene.closePanel(); wait(60); scene.singlePill=false; wait(100)
        verify(!scene.controller.isOpen && !scene.controller.isRemoving); compare(scene.centerPill.openProgress,0)
        tryVerify(function(){return scene.centerPill.activeItem===null})
        scene.requestNamedPanel("calendar"); tryCompare(scene.centerPill,"openProgress",1,1500)
        verify(scene.controller.isOpen); scene.closePanel()
    }
    function test_dashboard_content_and_modes() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false
        scene.openPanel(); tryVerify(function(){return scene.leftPill.activeItem !== null})
        let d=scene.leftPill.activeItem
        compare(d.implicitWidth,714); compare(scene.leftPill.width,d.implicitWidth+32); compare(scene.leftPill.height,d.implicitHeight+32)
        let profile=findChild(d,"profileCard"), contrib=findChild(d,"contributionsCard"), updates=findChild(d,"updatesCard"), quote=findChild(d,"quoteCard")
        verify(profile !== null && contrib !== null && updates !== null && quote !== null)
        compare(profile.implicitWidth,280); compare(contrib.implicitWidth,420); compare(profile.radius,12); compare(contrib.cellCount,364)
        verify(profile.mapToItem(d,0,0).x < contrib.mapToItem(d,0,0).x)
        compare(contrib.cellSize,11); compare(contrib.cellSpacing,3)
        const gridScroll = contrib.scroll
        const earlier = findChild(contrib, "contributionsEarlierFade")
        const later = findChild(contrib, "contributionsLaterFade")
        verify(gridScroll.latestX > 120)
        tryCompare(gridScroll, "contentX", gridScroll.latestX)
        compare(earlier.width, 24)
        verify(earlier.visible && !later.visible)
        mouseWheel(gridScroll, gridScroll.width / 2, 40, 0, 120)
        compare(gridScroll.contentX, gridScroll.latestX - 120)
        verify(earlier.visible && later.visible)
        mouseWheel(gridScroll, gridScroll.width / 2, 40, 0, 1200)
        compare(gridScroll.contentX, 0)
        verify(!earlier.visible && later.visible)
        mouseWheel(gridScroll, gridScroll.width / 2, 40, -120, 0)
        compare(gridScroll.contentX, 120)
        verify(earlier.visible && later.visible)
        const avatar = findChild(profile, "syntheticAvatar")
        const avatarRing = findChild(profile, "syntheticAvatarRing")
        const avatarBacking = findChild(profile, "syntheticAvatarBacking")
        const avatarContent = findChild(profile, "syntheticAvatarContent")
        const emptyAvatar = findChild(profile, "profileEmptyAvatar")
        compare(avatar.width, 54)
        compare(avatarBacking.width, 50)
        compare(avatarContent.width, 44)
        mouseMove(avatar, avatar.width / 2, avatar.height / 2)
        tryCompare(avatarRing, "scale", 1.06)
        compare(avatarBacking.scale, 1)
        compare(avatarContent.scale, 1)
        compare(findChild(profile, "profileName").font.pixelSize, 14)
        const biography = findChild(profile, "profileBiography")
        verify(biography.font.italic)
        compare(biography.maximumLineCount, 2)
        d.profileAvailable = false
        verify(!avatar.visible && emptyAvatar.visible)
        compare(emptyAvatar.width, 64)
        d.profileAvailable = true
        verify(avatar.visible && !emptyAvatar.visible)
        const updateBadge = findChild(updates, "updatesBadge")
        const updateMark = findChild(updates, "updatesStatusMark")
        const updateTitle = findChild(updates, "updatesStatusTitle")
        const updateDetail = findChild(updates, "updatesStatusDetail")
        d.updateState = "available"
        verify(updateBadge.visible)
        compare(findChild(updateBadge, "updatesBadgeText").text, "7 NEW")
        compare(updateTitle.text, "7 packages pending")
        compare(updateDetail.text, "Pacman: 5 | AUR: 2")
        d.updateState = "current"
        verify(!updateBadge.visible)
        compare(updateTitle.text, "System up to date")
        scene.animationsEnabled = true
        d.updateState = "checking"
        verify(!updateBadge.visible)
        compare(updateDetail.text, "Please wait")
        tryVerify(() => updateMark.rotation > 1, 750)
        scene.animationsEnabled = false
        tryCompare(updateMark, "rotation", 0)
        d.updateState = "updating"
        verify(!updateBadge.visible)
        compare(updateTitle.text, "Updating system...")
        d.quoteIndex=1; compare(quote.quoteIndex,1)
        mouseClick(quote,quote.width/2,quote.height/2,Qt.LeftButton); compare(quote.quoteIndex,0)
        let typed=findChild(quote,"quoteText"); verify(typed !== null); compare(typed._charCount,typed.text.length)
        quote.animationsEnabled=true; quote.quoteIndex=1; wait(60); verify(typed._charCount < typed.text.length)
        quote.animationsEnabled=false; compare(typed._charCount,typed.text.length)
        let button=findChild(updates,"syntheticUpdateButton"); verify(button !== null)
        mouseClick(button,button.width/2,button.height/2,Qt.LeftButton); compare(updates.updateState,"current")
        verify(scene.leftPill.height < scene.height); scene.closePanel(); tryVerify(function(){return scene.leftPill.activeItem===null})
        scene.singlePill=true; scene.openPanel(); tryVerify(function(){return scene.centerPill.activeItem!==null})
        compare(scene.centerPill.activeItem.implicitWidth,714); compare(scene.centerPill.width,746)
        scene.closePanel(); tryVerify(function(){return scene.centerPill.activeItem===null})
    }
    function test_dashboard_avatar_loading() {
        const scene = createTemporaryObject(factory, this)
        scene.width = 1280
        scene.height = 720
        scene.animationsEnabled = false
        scene.openPanel()
        tryVerify(() => scene.leftPill.activeItem !== null)
        const dashboard = scene.leftPill.activeItem
        const ring = findChild(dashboard, "syntheticAvatarRing")
        const backing = findChild(dashboard, "syntheticAvatarBacking")
        const avatar = findChild(dashboard, "syntheticAvatarContent")
        compare(ring.rotation, 0)
        dashboard.profileLoading = true
        compare(ring.rotation, 0)
        scene.animationsEnabled = true
        tryVerify(() => ring.rotation > 1)
        compare(backing.rotation, 0)
        compare(avatar.rotation, 0)

        dashboard.profileLoading = false
        tryCompare(ring, "rotation", 0)
        dashboard.profileLoading = true
        tryVerify(() => ring.rotation > 1)
        scene.animationsEnabled = false
        tryCompare(ring, "rotation", 0)
        dashboard.profileAvailable = false
        scene.animationsEnabled = true
        verify(!ring.visible)
        wait(80)
        compare(ring.rotation, 0)
        dashboard.profileAvailable = true
        tryVerify(() => ring.visible && ring.rotation > 1)
    }

    function test_dashboard_quote_transition() {
        const scene = createTemporaryObject(factory, this)
        scene.width = 1280
        scene.height = 720
        scene.singlePill = true
        scene.animationsEnabled = false
        scene.openPanel()
        tryVerify(() => scene.centerPill.activeItem !== null)
        const quote = findChild(scene.centerPill.activeItem, "quoteCard")
        const content = findChild(quote, "quoteContent")
        const typed = findChild(quote, "quoteText")
        scene.animationsEnabled = true

        mouseMove(scene, scene.width - 2, scene.height - 2)
        tryCompare(typed, "opacity", 0.85)
        mouseMove(quote, quote.width / 2, quote.height / 2)
        tryCompare(typed, "opacity", 1)

        mouseClick(quote, quote.width / 2, quote.height / 2)
        compare(quote.quoteIndex, 0)
        mouseClick(quote, quote.width / 2, quote.height / 2)
        tryVerify(() => content.opacity < 1 && quote.quoteIndex === 0, 500)
        tryCompare(quote, "quoteIndex", 1)
        tryCompare(content, "opacity", 1)

        mouseClick(quote, quote.width / 2, quote.height / 2)
        compare(quote.quoteIndex, 1)
        scene.animationsEnabled = false
        compare(quote.quoteIndex, 0)
        compare(content.opacity, 1)
        compare(typed._charCount, typed.text.length)
    }
    function test_calendar_navigation_and_lifecycle() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false
        scene.requestNamedPanel("calendar"); tryVerify(function(){return scene.centerPill.activeItem!==null})
        let cal=scene.centerPill.activeItem
        compare(cal.implicitWidth,320); verify(cal.implicitHeight>100)
        compare(scene.centerPill.width,352); compare(scene.centerPill.height,cal.implicitHeight+32)
        compare(cal.viewMonth,10); compare(cal.viewYear,2026); verify(cal.isCurrentMonth)
        let weekdays=findChild(cal,"calendarWeekdays"), grid=findChild(cal,"calendarGrid")
        verify(weekdays!==null && grid!==null && weekdays.visible && grid.visible)
        let today=findChild(cal,"calendarDay-2026-10-16")
        verify(today!==null && today.isToday && today.inMonth)
        compare(today.implicitWidth,40); compare(today.implicitHeight,36)
        let adjacent=findChild(cal,"calendarDay-2026-9-31")
        verify(adjacent!==null && !adjacent.inMonth); compare(findChild(adjacent,"calendarDayText").opacity,0.3)
        let prev=findChild(cal,"calendarPrevious"), next=findChild(cal,"calendarNext"), title=findChild(cal,"calendarTitleButton")
        mouseClick(prev,12,12,Qt.LeftButton); compare(cal.viewMonth,9)
        mouseClick(next,12,12,Qt.LeftButton); compare(cal.viewMonth,10)
        cal.viewMonth=11; cal.viewYear=2026; mouseClick(next,12,12,Qt.LeftButton); compare(cal.viewMonth,0); compare(cal.viewYear,2027)
        mouseClick(prev,12,12,Qt.LeftButton); compare(cal.viewMonth,11); compare(cal.viewYear,2026)
        mouseClick(title,title.width/2,title.height/2,Qt.LeftButton); compare(cal.viewMonth,10); compare(cal.viewYear,2026)
        mouseWheel(cal,160,150,0,120,Qt.NoButton,Qt.NoModifier); wait(30); compare(cal.viewMonth,9)
        mouseWheel(cal,160,150,0,-120,Qt.NoButton,Qt.NoModifier); wait(30); compare(cal.viewMonth,10)
        let hoverDay=findChild(cal,"calendarDay-2026-10-17"); verify(hoverDay!==null)
        mouseMove(hoverDay,hoverDay.width/2,hoverDay.height/2); wait(30)
        verify(findChild(hoverDay,"calendarDayFill").color.a>0, "current month hover must be visible")
        mouseMove(adjacent,adjacent.width/2,adjacent.height/2); wait(30)
        compare(findChild(adjacent,"calendarDayFill").color.a,0)
        scene.calendarLocaleName="pt_BR"; wait(60); compare(cal.calendarLocale.name,"pt_BR"); verify(findChild(cal,"calendarTitle").text.toLowerCase().indexOf("novembro")>=0); verify(findChild(weekdays,"calendarWeekday-0").text.toLowerCase().indexOf("dom")===0)
        scene.calendarLocaleName="en_US"; wait(60); compare(cal.calendarLocale.name,"en_US"); verify(findChild(cal,"calendarTitle").text.indexOf("November")>=0); verify(findChild(weekdays,"calendarWeekday-0").text.indexOf("Sun")===0)
        cal.shiftMonth(-1); scene.closePanel(); tryVerify(function(){return scene.centerPill.activeItem===null})
        scene.singlePill=true; scene.requestNamedPanel("calendar"); tryVerify(function(){return scene.centerPill.activeItem!==null})
        compare(scene.centerPill.activeItem.viewMonth,10); compare(scene.centerPill.activeItem.viewYear,2026)
        scene.closePanel(); tryVerify(function(){return scene.centerPill.activeItem===null})
    }
    function test_calendar_mode_switch_during_motion() {
        let scene=createTemporaryObject(factory,this)
        scene.requestNamedPanel("calendar"); wait(80); scene.singlePill=true; wait(80)
        verify(!scene.controller.isOpen && !scene.controller.isRemoving); compare(scene.centerPill.openProgress,0)
        tryVerify(function(){return scene.centerPill.activeItem===null})
        scene.requestNamedPanel("calendar"); tryCompare(scene.centerPill,"openProgress",1,1500)
        scene.closePanel(); wait(50); scene.singlePill=false; wait(80)
        verify(!scene.controller.isOpen && !scene.controller.isRemoving); compare(scene.centerPill.openProgress,0)
        tryVerify(function(){return scene.centerPill.activeItem===null})
        scene.requestNamedPanel("calendar"); tryCompare(scene.centerPill,"openProgress",1,1500)
        compare(scene.centerPill.activeItem.viewMonth,10); scene.closePanel()
    }
    function test_control_center_synthetic_interactions() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false
        scene.requestNamedPanel("controlCenter"); tryVerify(function(){return scene.rightPill.activeItem!==null})
        let cc=scene.rightPill.activeItem
        compare(cc.implicitWidth,500); compare(scene.rightPill.width,532); compare(scene.rightPill.height,cc.implicitHeight+32)
        let wifi=findChild(cc,"wifiTile"), bt=findChild(cc,"bluetoothTile"), perf=findChild(cc,"performanceWidget")
        verify(wifi!==null && bt!==null && perf.visible && scene.syntheticState.wifi)
        mouseClick(wifi,wifi.width-20,wifi.height/2,Qt.LeftButton); compare(cc.activePageIndex,1); verify(!perf.visible)
        mouseClick(findChild(cc,"backButton"),5,10,Qt.LeftButton); compare(cc.activePageIndex,0)
        let icon=findChild(wifi,"tileIcon"); mouseClick(icon,19,19,Qt.LeftButton); verify(!scene.syntheticState.wifi)
        mouseClick(icon,19,19,Qt.LeftButton); verify(scene.syntheticState.wifi)
        mouseClick(bt,bt.width-20,bt.height/2,Qt.LeftButton); compare(cc.activePageIndex,2)
        scene.closePanel(); tryVerify(function(){return scene.rightPill.activeItem===null})
        scene.requestNamedPanel("controlCenter"); tryVerify(function(){return scene.rightPill.activeItem!==null})
        cc=scene.rightPill.activeItem; compare(cc.activePageIndex,0)
        let night=findChild(cc,"nightTile"); mouseClick(findChild(night,"tileIcon"),19,19,Qt.LeftButton); verify(scene.syntheticState.night)
        for (let pair of [["caffeineTile","caffeine"],["gameTile","game"],["batteryTile","battery"]]) {
            let tile=findChild(cc,pair[0]), ticon=findChild(tile,"tileIcon"); mouseClick(ticon,19,19,Qt.LeftButton); verify(scene.syntheticState[pair[1]])
        }
        scene.syntheticState.batteryAvailable=false; verify(!findChild(cc,"batteryTile").available)
        let volume=findChild(cc,"volumeSlider"), volumeBar=findChild(volume,"labSlider")
        verify(volume!==null && volumeBar!==null); mouseDrag(volumeBar,volumeBar.handle.x+volumeBar.handle.width/2,volumeBar.height/2,volumeBar.width*0.3,0,Qt.LeftButton)
        verify(scene.syntheticState.volume>0.6)
        let mute=findChild(volume,"muteIcon"); mouseClick(mute,mute.width/2,mute.height/2,Qt.LeftButton); verify(scene.syntheticState.volumeMuted)
        let selector=findChild(cc,"performanceSelect"); verify(selector!==null); selector.activated(2); compare(scene.syntheticState.performance,"performance")
        scene.singlePill=true; scene.requestNamedPanel("controlCenter"); tryVerify(function(){return scene.centerPill.activeItem!==null})
        compare(scene.centerPill.activeItem.implicitWidth,500); compare(scene.centerPill.width,532)
    }
    function test_control_page_animation_and_reset() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720
        scene.requestNamedPanel("controlCenter"); tryCompare(scene.rightPill,"openProgress",1,1600)
        let cc=scene.rightPill.activeItem; verify(cc!==null); wait(200)
        let wifi=findChild(cc,"wifiTile"), main=findChild(cc,"quickSettingsMain")
        mouseClick(wifi,wifi.width-20,wifi.height/2,Qt.LeftButton); compare(cc.activePageIndex,1)
        wait(60); verify(main.x<0 && main.x>-cc.width, "page must move during animation")
        tryCompare(main,"x",-cc.width,1000)
        cc.activePageIndex=0; wait(60); scene.animationsEnabled=false; wait(30); compare(main.x,0)
        compare(findChild(cc,"secondaryPage").x,cc.width)
        scene.animationsEnabled=true; cc.activePageIndex=1; wait(60)
        scene.closePanel(); tryVerify(function(){return scene.rightPill.activeItem===null},1500)
        scene.requestNamedPanel("controlCenter"); tryCompare(scene.rightPill,"openProgress",1,1500)
        compare(scene.rightPill.activeItem.activePageIndex,0)
    }
    function test_music_synthetic_interactions() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false; scene.mediaMode=1
        scene.requestNamedPanel("music"); tryVerify(function(){return scene.rightPill.activeItem!==null})
        let music=scene.rightPill.activeItem; compare(music.implicitWidth,410); compare(scene.rightPill.width,442)
        verify(findChild(music,"musicArtwork")!==null && findChild(music,"musicBar-27")!==null)
        const artworkFallback = findChild(music, "musicArtworkFallback")
        if (findChild(music, "musicArtwork").software) {
            verify(artworkFallback.visible && artworkFallback.standIn)
            compare(findChild(music, "musicArtworkImage").source.toString(), "")
        }
        compare(findChild(music,"musicBar-0").height,2)
        let play=findChild(music,"music-play"); verify(play!==null); mouseMove(play,play.width/2,play.height/2); wait(30); compare(play.parent.scale,1.05)
        mouseClick(play,play.width/2,play.height/2,Qt.LeftButton)
        compare(scene.mediaMode,2); verify(scene.syntheticState.playing); verify(findChild(music,"musicBar-0").height>2)
        let next=findChild(music,"music-next"); mouseClick(next,next.width/2,next.height/2,Qt.LeftButton); compare(scene.syntheticState.track,1)
        let shuffle=findChild(music,"music-shuffle"); mouseClick(shuffle,shuffle.width/2,shuffle.height/2,Qt.LeftButton); verify(scene.syntheticState.shuffle)
        let loop=findChild(music,"music-loop"); mouseClick(loop,loop.width/2,loop.height/2,Qt.LeftButton); verify(scene.syntheticState.loop)
        scene.syntheticState.levels=Array(36).fill(100); compare(findChild(music,"musicBar-0").height,18)
        let seek=findChild(music,"musicProgress"); mouseDrag(seek,seek.handle.x+seek.handle.width/2,seek.height/2,seek.width*0.45,0,Qt.LeftButton); verify(scene.syntheticState.position>120)
        scene.syntheticState.performance="power-saver"; compare(findChild(music,"musicBar-0").height,2)
        scene.syntheticState.longTitle="A deliberately very long fictional track title for elision validation"; verify(findChild(music,"musicTitle").text.length>40)
        scene.syntheticState.artwork=false
        verify(artworkFallback.visible && !artworkFallback.standIn)
        scene.mediaMode=0; compare(findChild(music,"musicTitle").text,"No Music"); verify(!findChild(music,"musicProgress").enabled)
        scene.syntheticState.duration=0; verify(!findChild(music,"musicProgress").enabled)
        scene.singlePill=true; scene.requestNamedPanel("music"); tryVerify(function(){return scene.centerPill.activeItem!==null})
        compare(scene.centerPill.activeItem.implicitWidth,410); compare(scene.centerPill.width,442)
    }
    function test_transient_geometry_priority_and_lifecycle() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false
        mouseMove(scene,5,700); let t=scene.transientState, center=scene.centerPill
        t.showOsd("Volume","70%",0.7,false,true,"♫",700); wait(30)
        verify(t.osdActive && center.hasActiveOsd); compare(center.width,260); compare(center.height,36)
        let fill=findChild(t,"osdFill"), track=findChild(t,"osdTrack"); verify(fill!==null && fill.width>0); fuzzyCompare(fill.width,track.width*0.7,0.01)
        t.showNotification("Demo","Message","A short synthetic body",true); wait(30)
        verify(t.notificationActive && !center.hasActiveOsd); compare(center.width,380); compare(center.radius,20)
        verify(t.notificationHeight>=36 && t.notificationOpacity>0.9 && t.osdOpacity===0)
        let shortHeight=t.notificationHeight
        t.showNotification("Demo","Long message","A longer synthetic notification body that wraps into two lines for the controlled visual fixture.",true); wait(80)
        verify(t.slotBActive && t.notificationHeight>=shortHeight)
        t.dismissNotification(); wait(30); verify(!t.notificationActive && center.hasActiveOsd); compare(center.width,260)
        t.showOsd("Caps Lock","Enabled",1,false,false,"⇧",500); wait(30)
        verify(!t.showProgress && center.width===t.osdWidth && center.width!==260)
        t.clear(); wait(30); compare(center.width,center.smoothIdleW); compare(center.idleOpacity,1)
        t.showOsd("Volume","20%",0.2,false,true,"♫",80); t.showNotification("Demo","Critical","Blocks the OSD",true); wait(120)
        verify(!t.osdActive && t.notificationActive); t.dismissNotification(); wait(30); compare(center.width,center.smoothIdleW)
        scene.singlePill=true; t.showNotification("Demo","Critical","Until dismissed",true); wait(30)
        verify(t.notificationActive); scene.singlePill=false; verify(t.notificationActive)
        scene.requestNamedPanel("calendar"); wait(50); compare(center.openProgress,1); compare(t.notificationOpacity,0)
        scene.closePanel(); wait(30); verify(t.notificationOpacity>0.9); t.clear()
    }
    function test_transient_timer_hover_drag_and_replacement() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false
        mouseMove(scene,5,700); let t=scene.transientState
        compare(t.defaultDuration("Message",false),5500); compare(t.defaultDuration("Volume",false),1800); compare(t.defaultDuration("Power Menu",false),10000); compare(t.defaultDuration("Critical",true),0)
        t.showOsd("Volume","20%",0.2,false,true,"♫",300); wait(170)
        t.showOsd("Volume","70%",0.7,false,true,"♫",300); wait(170); verify(t.osdActive); wait(180); verify(!t.osdActive)
        t.showNotification("Demo","Short","Timed body",false,350); wait(70)
        let mouse=findChild(t,"notificationMouse"); verify(mouse!==null); mouseMove(mouse,mouse.width/2,mouse.height/2); wait(80)
        let held=t.remainingRatio; wait(400); verify(t.notificationActive); fuzzyCompare(t.remainingRatio,held,0.03)
        mouseMove(scene,5,700); wait(750); verify(!t.notificationActive)
        t.showNotification("Demo","Critical","Drag test",true); wait(30)
        mouseDrag(mouse,mouse.width/2,mouse.height/2,40,0,Qt.LeftButton); wait(180); verify(t.notificationActive); compare(t.dragOffset,0)
        mouseClick(mouse,mouse.width/2,mouse.height/2,Qt.LeftButton); verify(!t.notificationActive)
        t.showNotification("Demo","One","First",true); t.showNotification("Demo","Two","Second",true); t.showNotification("Demo","Three","Third",true)
        compare((t.slotBActive ? t.dataB : t.dataA).title,"Three"); t.clear()
    }
    function test_transient_motion_and_no_music() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; mouseMove(scene,5,700)
        let t=scene.transientState, center=scene.centerPill
        t.showOsd("Volume","50%",0.5,false,true,"♫",1000); wait(50)
        verify(center.osdProgress>0 && center.osdProgress<1); tryCompare(center,"osdProgress",1,1000)
        t.showNotification("Demo","Motion","Animated fixture",true); compare(t.osdOpacity,0); wait(70)
        verify(center.notifProgress>0 && center.notifProgress<1); tryCompare(center,"notifProgress",1,1000)
        t.dismissNotification(); wait(40); scene.animationsEnabled=false; wait(50)
        verify(!t.notificationActive && !t.removing); compare(center.notifProgress,0)
        scene.rightMode="music"; scene.mediaMode=0; scene.requestNamedPanel("music"); tryVerify(function(){return scene.rightPill.activeItem!==null})
        let music=scene.rightPill.activeItem, slider=findChild(music,"musicProgress")
        scene.syntheticState.playerConfigured=false
        compare(slider.value,0); verify(!slider.enabled); compare(findChild(music,"musicElapsed").text,"0:00"); compare(findChild(music,"musicDuration").text,"0:00")
        scene.syntheticState.playerConfigured=true; compare(slider.value,0); compare(findChild(music,"musicDuration").text,"0:00")
        scene.mediaMode=1; compare(slider.value,75/240); compare(findChild(music,"musicElapsed").text,"1:15"); compare(findChild(music,"musicDuration").text,"4:00")
        scene.mediaMode=2; compare(slider.value,75/240); scene.mediaMode=0; compare(slider.value,0); compare(scene.syntheticState.position,75); compare(scene.syntheticState.duration,240)
    }
    function test_notification_replacement_motion_and_gestures() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; mouseMove(scene,5,700)
        let t=scene.transientState, center=scene.centerPill
        t.showNotification("Demo","First","First synthetic body",true); tryCompare(center,"notifProgress",1,1000)
        t.showNotification("Demo","Second","Second synthetic body",true)
        let a=findChild(t,"notificationSlotA"), b=findChild(t,"notificationSlotB")
        tryVerify(() => a.opacity>0 && a.opacity<1 && b.opacity>0 && b.opacity<1, 250, "replacement must crossfade")
        tryCompare(b,"opacity",1,1000); compare(t.dataB.title,"Second")
        t.dismissNotification(); wait(40); t.showNotification("Demo","Third","Replacement during removal",true)
        wait(200); verify(t.notificationActive && !t.removing); compare((t.slotBActive?t.dataB:t.dataA).title,"Third")
        scene.animationsEnabled=false; wait(30); let mouse=findChild(t,"notificationMouse")
        mouseDrag(mouse,mouse.width/2,mouse.height/2,140,0,Qt.LeftButton); wait(40); verify(!t.notificationActive,"horizontal threshold dismisses")
        t.showNotification("Demo","Vertical","Swipe upward",true); wait(30)
        mouseDrag(mouse,mouse.width/2,mouse.height/2,0,-25,Qt.LeftButton); wait(40); verify(!t.notificationActive,"vertical gesture dismisses")
    }
    function test_notification_replacement_roles_and_interruption() {
        const scene = createTemporaryObject(factory, this)
        const overlay = scene.transientState
        const a = findChild(overlay, "notificationSlotA")
        const b = findChild(overlay, "notificationSlotB")
        compare(findChild(overlay, "notificationIncomingDelay").duration, 30)

        overlay.showNotification("Demo", "First", "A", true)
        overlay.showNotification("Demo", "Second", "B", true)
        compare(b.opacity, 0)
        compare(b.slide, 4)
        overlay.showNotification("Demo", "Burst", "C", true)
        compare(a.opacity, 1)
        compare(b.opacity, 0)
        compare(overlay.dataB.title, "Burst")
        tryVerify(() => a.opacity > 0 && a.opacity < 1 && b.opacity > 0 && b.opacity < 1, 250)
        tryCompare(b, "opacity", 1)
        compare(a.opacity, 0)
        compare(a.slide, -4)
        compare(b.slide, 0)

        overlay.showNotification("Demo", "Reverse", "D", true)
        compare(a.opacity, 0)
        compare(a.slide, 4)
        tryVerify(() => b.opacity > 0 && b.opacity < 1 && a.opacity > 0 && a.opacity < 1, 250)
        tryCompare(a, "opacity", 1)
        compare(b.opacity, 0)
        compare(b.slide, -4)

        overlay.showNotification("Demo", "Skip animation", "E", true)
        scene.animationsEnabled = false
        compare(b.opacity, 1)
        compare(b.slide, 0)
        compare(a.opacity, 0)
        compare(overlay.dataB.title, "Skip animation")
        overlay.dismissNotification()
        verify(!overlay.notificationActive)
    }
    function test_notification_replacement_measures_before_fade() {
        const scene = createTemporaryObject(factory, this)
        const overlay = scene.transientState
        overlay.showNotification("Demo", "Short", "", true)
        tryCompare(scene.centerPill, "notifProgress", 1)
        const shortHeight = overlay.notificationHeight

        const message = "The incoming body wraps at the allocated width. ".repeat(25)
        overlay.showNotification("Demo", "Long", message, true)
        const incoming = findChild(overlay, "notificationSlotB")
        compare(incoming.opacity, 0)
        const targetHeight = overlay.notificationHeight
        verify(targetHeight > shortHeight, "long content must be measured during the pause")
        tryCompare(incoming, "opacity", 1)
        compare(overlay.notificationHeight, targetHeight)
    }
    function test_osd_values_and_panel_suppression() {
        let scene=createTemporaryObject(factory,this); scene.width=1280; scene.height=720; scene.animationsEnabled=false
        let t=scene.transientState, center=scene.centerPill
        for (let sample of [["Volume",-0.2,0],["Microphone",0.5,0.5],["Brightness",1.5,1]]) {
            t.showOsd(sample[0],"Test",sample[1],false,true,"•",1000); compare(t.level,sample[2]); compare(center.width,260)
        }
        for (let title of ["Caps Lock","Touchpad","Keyboard Layout"]) {
            t.showOsd(title,"Enabled",1,false,false,"•",1000); compare(t.osdTitle,title); verify(t.osdWidth>0)
        }
        t.clear(); scene.requestNamedPanel("calendar"); wait(30)
        t.showOsd("Volume","40%",0.4,false,true,"♫",1000); wait(30)
        verify(t.osdActive && !center.hasActiveOsd); compare(t.osdOpacity,0); compare(scene.controller.effectivePanel,"calendar")
        scene.closePanel(); wait(30); verify(center.hasActiveOsd); t.clear()
        t.showOsd("Brightness","50%",0.5,false,true,"☼",1000); scene.destroy(); wait(30)
    }
    function test_animated_interruption() {
        let scene=createTemporaryObject(factory,this)
        scene.openPanel(); tryCompare(scene.leftPill,"openProgress",1,1500)
        verify(scene.leftPill.activeItem !== null); tryCompare(scene.leftPill,"width",scene.leftPill.activeItem.implicitWidth+32,1000)
        scene.closePanel(); wait(50)
        verify(scene.leftPill.openProgress>0 && scene.leftPill.openProgress<1)
        scene.openPanel(); tryCompare(scene.leftPill,"openProgress",1,1500)
        verify(scene.controller.isOpen)
        scene.closePanel(); tryCompare(scene.leftPill,"openProgress",0,1500)
        tryVerify(function(){return !scene.controller.isRemoving})
    }
}
