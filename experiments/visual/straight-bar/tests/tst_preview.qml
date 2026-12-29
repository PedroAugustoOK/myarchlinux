import QtQuick
import QtTest
import "../appearance" as Appearance
import "../SessionCommands.js" as SessionCommands

TestCase {
    id: test
    name: "StraightBarStyle"
    when: windowShown

    function contrast(a, b) {
        function linear(x) { return x <= 0.04045 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4) }
        function luminance(c) { return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b) }
        const first = luminance(a), second = luminance(b)
        return (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05)
    }

    function test_preview_data() {
        return [ { tag: "wide", width: 1100 }, { tag: "compact", width: 320 } ]
    }

    function test_capture_menu_data() {
        return test_wireless_data()
    }

    function test_capture_menu(data) {
        const windowComponent = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(windowComponent.status, Component.Ready, windowComponent.errorString())
        const preview = createTemporaryObject(windowComponent, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const menu = preview.panels.capture
        const record = preview.panels.record
        compare(menu.entries.map(entry => entry.target), ["screenshot", "record", "text", "color"])
        compare(menu.entries.map(entry => entry.glyph), ["\ue412", "\ue04b", "\ue5fa", "\ue3b8"])
        keyClick(Qt.Key_F12)
        tryCompare(menu, "opened", true)
        const captureList = findChild(menu.contentItem, "archMenuList")
        tryCompare(captureList, "activeFocus", true)
        tryVerify(() => {
            const last = captureList.itemAtIndex(3)
            return last && last.mapToItem(captureList, 0, last.height).y <= captureList.height + 1
        })
        keyClick(Qt.Key_Down)
        tryCompare(captureList, "currentIndex", 1)
        keyClick(Qt.Key_Down)
        tryCompare(captureList, "currentIndex", 2)
        keyClick(Qt.Key_Right)
        tryCompare(preview, "previewFeedback", "Reconhecimento de texto simulado")
        tryCompare(menu, "visible", false)
        keyClick(Qt.Key_F12)
        tryCompare(menu, "opened", true)
        keyClick(Qt.Key_End)
        keyClick(Qt.Key_Return)
        tryCompare(preview, "previewFeedback", "Seleção de cor simulada")
        keyClick(Qt.Key_F12)
        tryCompare(menu, "opened", true)
        keyClick(Qt.Key_Return)
        tryCompare(preview, "previewFeedback", "Captura de imagem simulada")
        keyClick(Qt.Key_F12)
        tryCompare(menu, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(record, "opened", true)
        const audio = findChild(record.contentItem, "recordAudioOptions")
        tryCompare(audio, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(preview, "sampleRecordingState", "recording")
        const indicator = findChild(preview, "recordingIndicator")
        tryCompare(indicator, "visible", true)
        keyClick(Qt.Key_F12)
        tryCompare(menu, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(record, "opened", true)
        const stop = findChild(record.contentItem, "recordStop")
        tryCompare(stop, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(indicator, "visible", false)
        compare(preview.previewFeedback, "Gravação simulada encerrada")
        keyClick(Qt.Key_F12)
        tryCompare(menu, "opened", true)
        keyClick(Qt.Key_Escape)
        tryCompare(menu, "visible", false)
    }

    function test_shell_borders_follow_theme() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test)
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const theme = findChild(preview, "themePicker")
        compare(bar.strokeWidth, 2)
        preview.togglePanel("themes")
        tryCompare(theme, "opened", true)
        compare(theme.background.border.width, 2)
        const original = Appearance.DesktopTheme.current
        try {
            Appearance.DesktopTheme.current = "oraculo-dark"
            const before = String(theme.background.border.color)
            const barBefore = String(bar.strokeColor)
            Appearance.DesktopTheme.current = "lula-dark"
            verify(String(theme.background.border.color) !== before)
            verify(String(bar.strokeColor) !== barBefore)
            compare(String(bar.strokeColor), Appearance.DesktopTheme.colors.barAccent)
        } finally {
            Appearance.DesktopTheme.current = original
        }
    }

    function test_rounded_core_controls_preserve_bounds_and_focus() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const previousStyle = Appearance.DesktopTheme.cornerStyle
        try {
            Appearance.DesktopTheme.cornerStyle = "sharp"
            preview.openLauncher()
            const launcher = findChild(preview, "straightBarLauncher")
            tryCompare(launcher, "opened", true)
            const search = findChild(launcher.contentItem, "straightLauncherInput")
            const frame = findChild(search, "panelSearchFrame")
            tryCompare(search, "activeFocus", true)
            compare(frame.radius, 0)
            const bounds = [launcher.x, launcher.y, launcher.width, launcher.height]
            Appearance.DesktopTheme.cornerStyle = "rounded"
            tryCompare(frame, "radius", 6)
            compare(launcher.background.radius, 12)
            compare([launcher.x, launcher.y, launcher.width, launcher.height], bounds)
            verify(search.activeFocus)
            keyClick(Qt.Key_Escape)
            tryCompare(launcher, "visible", false)

            preview.togglePanel("capture")
            const capture = preview.panels.capture
            tryCompare(capture, "opened", true)
            const list = findChild(capture.contentItem, "archMenuList")
            tryCompare(list, "activeFocus", true)
            tryVerify(() => list.itemAtIndex(0) !== null)
            const row = findChild(list.itemAtIndex(0), "archMenuRow")
            compare(row.background.radius, 6)
            compare(row.background.border.width, 2)
            keyClick(Qt.Key_Escape)
            const osd = findChild(preview, "levelOsd")
            osd.showBrightness(62)
            const track = findChild(osd, "levelOsdTrack")
            const handle = findChild(osd, "levelOsdHandle")
            compare(track.radius, 3)
            compare(handle.radius, 6)
            compare(osd.reading, "62%")
            Appearance.DesktopTheme.cornerStyle = "sharp"
            tryCompare(handle, "radius", 0)
            compare(track.radius, 0)
        } finally {
            Appearance.DesktopTheme.cornerStyle = previousStyle
        }
    }

    function test_selected_captions_use_foreground() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        const preview = createTemporaryObject(component, test, { width: 320, height: 360 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const previousTheme = Appearance.DesktopTheme.current
        try {
            for (const theme of ["lula-dark", "veredas-light"]) {
                Appearance.DesktopTheme.current = theme
                const ink = String(Appearance.DesktopTheme.colors.foreground)
                const quietInk = String(Appearance.DesktopTheme.colors.muted)

                preview.togglePanel("clipboard")
                const clipboard = preview.panels.clipboard
                tryCompare(clipboard, "opened", true)
                const history = findChild(clipboard.contentItem, "clipboardHistory")
                tryVerify(() => history.itemAtIndex(0) !== null)
                const imageEntry = history.itemAtIndex(0)
                verify(imageEntry.selected)
                compare(String(imageEntry.detailColor), ink)
                keyClick(Qt.Key_Down)
                tryCompare(imageEntry, "selected", false)
                compare(String(imageEntry.detailColor), quietInk)
                clipboard.close()

                const shortcuts = preview.panels.shortcuts
                shortcuts.entries = [{ keys: "SUPER + A", description: "Ação", submap: "exemplo" }]
                preview.togglePanel("shortcuts")
                tryCompare(shortcuts, "opened", true)
                const bindings = findChild(shortcuts.contentItem, "shortcutList")
                tryVerify(() => bindings.itemAtIndex(0) !== null)
                const shortcut = bindings.itemAtIndex(0)
                compare(String(findChild(shortcut, "shortcutKeys").color), ink)
                compare(String(findChild(shortcut, "shortcutSubmap").color), ink)
                shortcuts.close()

                preview.togglePanel("packages")
                const packages = preview.panels.packages
                tryCompare(packages, "opened", true)
                const results = findChild(packages.contentItem, "packageResults")
                tryVerify(() => results.itemAtIndex(0) !== null)
                const repository = findChild(results.itemAtIndex(0), "packageResultSource")
                verify(repository.visible)
                compare(String(repository.color), ink)
                packages.close()

                preview.togglePanel("energy")
                const energy = preview.panels.energy
                tryCompare(energy, "opened", true)
                const balanced = findChild(energy.contentItem, "powerProfile-balanced")
                tryCompare(balanced, "activeFocus", true)
                verify(balanced.Accessible.checked)
                compare(String(balanced.contentItem.color), ink)
                keyClick(Qt.Key_Left)
                tryCompare(balanced, "activeFocus", false)
                verify(balanced.Accessible.checked)
                energy.close()
            }
        } finally {
            Appearance.DesktopTheme.current = previousTheme
        }
    }

    function test_custom_theme_validation_and_retry() {
        const original = Appearance.DesktopTheme.names.length
        const palette = JSON.parse(JSON.stringify(Appearance.DesktopTheme.palettes["oraculo-dark"]))
        const custom = { version: 1, themes: [{ id: "my-theme", name: "My theme", artwork: 1, colors: palette }] }
        verify(Appearance.DesktopTheme.loadCustom(JSON.stringify(custom)))
        compare(Appearance.DesktopTheme.names.length, original)
        verify(!Appearance.DesktopTheme.palettes["my-theme"])
        custom.themes[0].id = "oraculo-dark"
        verify(!Appearance.DesktopTheme.loadCustom(JSON.stringify(custom)))
        compare(Appearance.DesktopTheme.names.length, original)
        custom.themes[0].id = "bad-theme"
        custom.themes[0].colors.accent = "red; invalid"
        verify(!Appearance.DesktopTheme.loadCustom(JSON.stringify(custom)))
        compare(Appearance.DesktopTheme.names.length, original)
        verify(Appearance.DesktopTheme.loadCustom(""))
        compare(Appearance.DesktopTheme.names.length, original)

        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test)
        verify(preview)
        const picker = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../ThemePicker.qml")), test,
            { parent: preview.contentItem, width: 380, height: 300, fontFamily: "sans-serif", iconFamily: "sans-serif" })
        verify(picker)
        picker.open()
        tryCompare(picker, "opened", true)
        tryCompare(picker, "appliedKey", "oraculo-dark")
        compare(picker.choice.key, "oraculo-dark")
        compare(picker.canApply, false)
        picker.allowRetry = true
        compare(picker.canApply, true)
        const requests = []
        picker.themeRequested.connect(name => requests.push(name))
        picker.activateSelection()
        compare(requests, ["oraculo-dark"])
    }

    function test_launcher_uses_each_theme_palette() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test)
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const launcher = findChild(preview, "straightBarLauncher")
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        const bar = findChild(preview, "topBar")
        const list = findChild(launcher.contentItem, "straightLauncherResults")
        tryVerify(() => list.itemAtIndex(0) !== null)
        const caption = findChild(list.itemAtIndex(0), "launcherResultDetail")
        const originalTheme = Appearance.DesktopTheme.current
        try {
            for (const entry of Appearance.DesktopTheme.names) {
                Appearance.DesktopTheme.current = entry.key
                const colors = Appearance.DesktopTheme.colors
                compare(String(search.color), colors.foreground)
                compare(String(search.placeholderTextColor), colors.muted)
                compare(String(search.selectionColor), colors.selected)
                verify(bar.contrast(search.placeholderTextColor, Qt.color(colors.tile)) >= 4.5)
                verify(bar.contrast(caption.color, Qt.color(colors.selected)) >= 4.5)
            }
        } finally {
            Appearance.DesktopTheme.current = originalTheme
        }
    }

    function test_mono_preview_inherits_interface_font() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 400 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const bar = findChild(preview, "topBar")
        const logo = findChild(bar, "archLogo")
        const logoFamily = logo.font.family
        verify(preview.useMonoText)
        const expected = preview.monoAvailable ? "IBM Plex Mono" : "IBM Plex Sans"
        tryCompare(bar, "textFamily", expected)
        compare(logo.font.family, logoFamily)

        keyClick(Qt.Key_F2)
        const launcher = findChild(preview, "straightBarLauncher")
        tryCompare(launcher, "opened", true)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        tryCompare(search, "activeFocus", true)
        compare(search.font.family, expected)
        keyClick(Qt.Key_Escape)
        tryCompare(launcher, "visible", false)

        preview.togglePanel("wifi")
        const wifi = findChild(preview, "wifiPanel")
        tryCompare(wifi, "opened", true)
        compare(wifi.fontFamily, expected)
        const connection = findChild(wifi.contentItem, "wifiConnection")
        verify(findChild(connection.background, "radioSelectionMarker").visible)
        const institutional = findChild(wifi.contentItem, "wifiInstitutionalHelp")
        function labelFits(row, label) {
            return row.contentItem.children.some(group => group.children.some(
                item => item.text === label && item.width > 0 && item.truncated === false))
        }
        const originalTheme = Appearance.DesktopTheme.current
        try {
            for (const theme of ["oraculo-light", "oraculo-dark"]) {
                Appearance.DesktopTheme.current = theme
                tryVerify(() => labelFits(connection, connection.detail))
                tryVerify(() => labelFits(institutional, institutional.text))
            }
        } finally {
            Appearance.DesktopTheme.current = originalTheme
        }
        tryCompare(connection, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(wifi, "selectedNetwork", wifi.connectedNetwork)
        keyClick(Qt.Key_Left, Qt.AltModifier)
        tryCompare(connection, "activeFocus", true)

        preview.useMonoText = false
        tryCompare(wifi, "fontFamily", "IBM Plex Sans")
    }

    function test_screenrecord_options() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test)
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../ScreenRecordPanel.qml")),
            test, { parent: preview.contentItem, width: 340, height: 228, fontFamily: "sans-serif" })
        verify(panel)
        compare(panel.audioOptions.map(option => option.value), ["silent", "system", "both", "microphone"])
        const requests = []
        panel.requested.connect((mode, audio) => requests.push([mode, audio]))
        panel.open()
        tryCompare(panel, "opened", true)
        const list = findChild(panel.contentItem, "recordAudioOptions")
        tryCompare(list, "activeFocus", true)
        compare(list.currentIndex, 1)
        keyClick(Qt.Key_Up)
        tryCompare(list, "currentIndex", 0)
        keyClick(Qt.Key_Return)
        compare(requests, [["smart", "silent"]])
        tryCompare(panel, "visible", false)
        panel.open()
        tryCompare(panel, "opened", true)
        tryCompare(list, "activeFocus", true)
        compare(list.currentIndex, 1)
        keyClick(Qt.Key_Down)
        tryCompare(list, "currentIndex", 2)
        keyClick(Qt.Key_Space)
        compare(requests, [["smart", "silent"], ["smart", "both"]])
        tryCompare(panel, "visible", false)
        panel.height = 160
        panel.open()
        tryCompare(panel, "opened", true)
        tryCompare(list, "activeFocus", true)
        keyClick(Qt.Key_Down)
        tryCompare(list, "currentIndex", 2)
        keyClick(Qt.Key_Down)
        tryCompare(list, "currentIndex", 3)
        tryVerify(() => {
            const row = list.itemAtIndex(3)
            if (!row) return false
            const y = row.mapToItem(list, 0, 0).y
            return y >= 0 && y + row.height <= list.height
        })
        keyClick(Qt.Key_Return)
        compare(requests, [["smart", "silent"], ["smart", "both"], ["smart", "microphone"]])
        let stops = 0
        panel.stopRequested.connect(() => ++stops)
        panel.recordingState = "selecting"
        panel.open()
        tryCompare(panel, "opened", true)
        const stop = findChild(panel.contentItem, "recordStop")
        tryCompare(stop, "activeFocus", true)
        compare(stop.text, "Cancelar seleção")
        compare(list.visible, false)
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
        compare(stops, 0)
        panel.open()
        tryCompare(stop, "activeFocus", true)
        mouseClick(stop)
        compare(stops, 1)
    }

    function test_notification_stack_hover_and_dismissal_data() {
        return [{ tag: "light-sharp", width: 390, style: "sharp", theme: "veredas-light", animations: true },
            { tag: "dark-rounded", width: 320, style: "rounded", theme: "oraculo-dark", animations: false }]
    }

    function test_notification_stack_hover_and_dismissal(data) {
        const previousStyle = Appearance.DesktopTheme.cornerStyle
        const previousTheme = Appearance.DesktopTheme.current
        const previousMotion = Appearance.ShellStyle.animationsEnabled
        try {
            Appearance.DesktopTheme.cornerStyle = data.style
            Appearance.DesktopTheme.current = data.theme
            Appearance.ShellStyle.animationsEnabled = data.animations
            const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                { width: data.width, height: 330 })
            verify(preview)
            const component = Qt.createComponent(Qt.resolvedUrl("../NotificationBannerStack.qml"))
            compare(component.status, Component.Ready, component.errorString())
            const stack = createTemporaryObject(component, test, {
                parent: preview.contentItem, x: 24, y: 58, z: 3, width: data.width - 38,
                fontFamily: "sans-serif", iconFamily: "sans-serif", maximumHeight: 156,
                entries: [{id: "new", title: "New mail", message: "First visible card"},
                          {id: "older", title: "Earlier mail", message: "Second visible card"}]
            })
            verify(stack)
            stack.height = Qt.binding(() => stack.implicitHeight)
            mouseMove(preview.contentItem, 5, 5)
            tryVerify(() => stack.height > 0 && stack.height < 95)
            const collapsedHeight = stack.height
            compare(stack.expanded, false)
            let activated = ""
            let dismissed = ""
            let sourceDismissals = 0
            stack.activated.connect(id => activated = id)
            stack.dismissed.connect(id => dismissed = id)
            stack.sourceDismissed.connect(() => ++sourceDismissals)
            mouseMove(stack, 45, 15)
            tryCompare(stack, "expanded", true)
            tryVerify(() => stack.height > collapsedHeight + 20)
            const secondY = stack.height - 22
            mouseMove(stack, 45, secondY)
            compare(stack.expanded, true)
            mouseClick(stack, 45, secondY, Qt.RightButton)
            compare(dismissed, "older")
            compare(activated, "")
            mouseClick(stack, 45, secondY)
            compare(activated, "older")
            mouseClick(stack, 45, 15, Qt.RightButton)
            compare(dismissed, "new")
            mouseClick(findChild(stack, "notificationBannerDismiss"))
            compare(sourceDismissals, 1)

            stack.entries = stack.entries.concat(Array.from({length: 5}, (_, index) =>
                ({id: String(index), title: "Additional mail", message: "A message below the first two"})))
            const viewport = findChild(stack, "notificationStackViewport")
            tryCompare(stack, "height", 156)
            verify(viewport.contentHeight > stack.height)
            mouseWheel(stack, 45, 95, 0, -120)
            tryVerify(() => viewport.contentY > 0)
            mouseMove(preview.contentItem, 5, 5)
            tryCompare(stack, "expanded", false)
            tryCompare(viewport, "contentY", 0)
        } finally {
            Appearance.DesktopTheme.cornerStyle = previousStyle
            Appearance.DesktopTheme.current = previousTheme
            Appearance.ShellStyle.animationsEnabled = previousMotion
        }
    }

    function test_notification_banner_progress() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test)
        verify(preview)
        const component = Qt.createComponent(Qt.resolvedUrl("../NotificationBanner.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const banner = createTemporaryObject(component, test,
            { parent: preview.contentItem, x: 24, y: 58, z: 3, width: 304,
                fontFamily: "sans-serif", title: "Download", message: "Arquivo" })
        verify(banner)
        banner.height = Qt.binding(() => banner.implicitHeight)
        tryVerify(() => banner.height < 75)
        const shortHeight = banner.height
        const progress = findChild(banner, "notificationBannerProgress")
        const progressValue = findChild(banner, "notificationBannerProgressValue")
        const count = findChild(banner, "notificationGroupCount")
        const urgency = findChild(banner, "notificationBannerUrgency")
        verify(progress)
        verify(count)
        compare(count.visible, false)
        compare(urgency.visible, false)
        banner.groupCount = 3
        tryCompare(count, "visible", true)
        compare(count.text, "+3")
        compare(progress.visible, false)
        banner.progress = 50
        compare(progress.visible, true)
        compare(progressValue.text, "50%")
        tryVerify(() => Math.abs(progress.children[0].width - progress.width / 2) < 1)
        banner.progress = 150
        tryVerify(() => Math.abs(progress.children[0].width - progress.width) < 1)
        compare(progressValue.text, "100%")
        tryVerify(() => progressValue.mapToItem(banner, progressValue.width, progressValue.height).x
            <= banner.width && progressValue.mapToItem(banner, 0, progressValue.height).y <= banner.height)
        banner.critical = true
        tryCompare(urgency, "visible", true)
        verify(banner.Accessible.description.includes("Urgente"))
        verify(banner.Accessible.description.includes("100%"))
        let activations = 0
        let rightDismissals = 0
        let dismissals = 0
        banner.activated.connect(() => ++activations)
        banner.contextDismissed.connect(() => ++rightDismissals)
        banner.dismissed.connect(() => ++dismissals)
        mouseClick(banner)
        compare(activations, 1)
        mouseClick(banner, 40, 25, Qt.RightButton)
        compare(rightDismissals, 1)
        compare(activations, 1)
        mouseClick(findChild(banner, "notificationBannerDismiss"))
        compare(dismissals, 1)
        compare(activations, 1)
        banner.interactive = false
        mouseClick(banner)
        banner.Accessible.pressAction()
        compare(activations, 1)
        compare(banner.Accessible.role, Accessible.AlertMessage)
        banner.width = 352
        banner.groupCount = 0
        banner.progress = -1
        banner.origin = "mail.example.org"
        banner.message = "Resumo do e-mail que chega pelo navegador.\nSegunda linha do conteúdo.\nTerceira linha."
        const message = findChild(banner, "notificationBannerMessage")
        tryCompare(message, "lineCount", 3)
        tryVerify(() => banner.height > shortHeight && message.mapToItem(banner, 0, message.height).y <= banner.height - banner.inset)

        const animation = findChild(banner, "notificationBannerMotion")
        const previousMotion = Appearance.ShellStyle.animationsEnabled
        try {
            Appearance.ShellStyle.animationsEnabled = true
            banner.entryId = "one"
            compare(animation.running, false)
            banner.entryId = "two"
            compare(animation.running, true)
            Appearance.ShellStyle.animationsEnabled = false
            compare(animation.running, false)
            banner.entryId = "three"
            compare(animation.running, false)
        } finally {
            Appearance.ShellStyle.animationsEnabled = previousMotion
        }
    }

    function test_appearance_pickers() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test)
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const props = { parent: preview.contentItem, width: 380, height: 300, fontFamily: "sans-serif", iconFamily: "sans-serif" }
        const theme = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../ThemePicker.qml")), test, props)
        verify(theme)
        const themes = []
        theme.themeRequested.connect(name => themes.push(name))
        theme.open()
        tryCompare(theme, "opened", true)
        tryCompare(findChild(theme.contentItem, "appearanceSearch"), "activeFocus", true)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Return)
        compare(themes, ["veredas-dark"])
        theme.close()

        const wallpaper = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../WallpaperPicker.qml")), test, props)
        verify(wallpaper)
        const images = []
        wallpaper.wallpaperRequested.connect(source => images.push(String(source)))
        wallpaper.open()
        tryCompare(wallpaper, "opened", true)
        wallpaper.selectFile(Qt.resolvedUrl("../missing.png"), false)
        tryVerify(() => wallpaper.statusText !== "")
        wallpaper.activateSelection()
        compare(wallpaper.selectionReady, false)
        compare(images, [])
        const sample = Qt.resolvedUrl("../preview-26px.png")
        wallpaper.selectFile(sample, false)
        tryCompare(wallpaper, "selectionReady", true)
        wallpaper.activateSelection()
        compare(images, [String(sample)])
        tryCompare(wallpaper, "opened", false)
    }

    function test_appearance_cursor_survives_catalog_refresh() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 260 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const blue = { key: "blue", name: "Céu" }
        const green = { key: "green", name: "Verde" }
        const gold = { key: "gold", name: "Ouro" }
        const panel = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../AppearanceGallery.qml")), test,
            { parent: preview.contentItem, fontFamily: preview.monoFamily, iconFamily: "sans-serif",
              wallpaperMode: false, entries: [blue, green], appliedKey: "blue" })
        verify(panel)
        panel.open()
        tryCompare(panel, "opened", true)
        const search = findChild(panel.contentItem, "appearanceSearch")
        tryCompare(search, "activeFocus", true)
        compare(panel.choice.key, "blue")
        keyClick(Qt.Key_Right)
        compare(panel.choice.key, "green")
        panel.entries = [gold, green, blue]
        compare(panel.choice.key, "green")
        compare(panel.selectionIndex, 1)
        search.text = "ceu"
        compare(panel.choices.map(item => item.key), ["blue"])
        compare(panel.choice.key, "blue")
        search.clear()
        panel.entries = [gold, green]
        compare(panel.choice.key, "gold")
        compare(panel.selectionIndex, 0)
    }

    function test_launcher_data() {
        return test_preview_data()
    }

    function test_launcher(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const launcher = findChild(preview, "straightBarLauncher")
        verify(launcher && !launcher.visible)
        const requests = []
        launcher.activationRequested.connect(name => requests.push(name))

        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        const results = findChild(launcher.contentItem, "straightLauncherResults")
        tryCompare(search, "activeFocus", true)
        compare(search.text, "")
        compare(results.count, launcher.fixtureApplications.length)
        compare(results.currentIndex, 0)
        compare(launcher.width, Math.min(512, data.width - 16))
        compare(launcher.height, launcher.expandedHeight)
        fuzzyCompare(launcher.x + launcher.width / 2, data.width / 2, 1)
        verify(launcher.y >= bar.height + preview.windowGap)
        verify(launcher.x >= 8 && launcher.x + launcher.width <= data.width - 8)
        mouseMove(preview.contentItem, 4, 4)
        mouseClick(preview.contentItem, 4, 4)
        tryCompare(launcher, "visible", false)
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        tryCompare(search, "activeFocus", true)
        compare(results.currentIndex, 0)

        const searchY = launcher.y
        for (const key of [Qt.Key_F, Qt.Key_I, Qt.Key_R, Qt.Key_E])
            keyClick(key)
        tryCompare(results, "count", 2)
        compare(launcher.y, searchY)
        keyClick(Qt.Key_Down)
        compare(results.currentIndex, 1)
        keyClick(Qt.Key_Up)
        compare(results.currentIndex, 0)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(launcher, "visible", false)
        compare(requests, ["Firejail"])

        keyClick(Qt.Key_F2)
        tryCompare(search, "activeFocus", true)
        keyClick(Qt.Key_A, Qt.ControlModifier)
        keyClick(Qt.Key_T)
        compare(search.text, "t")
        compare(bar.twelveHourClock, false)
        keyClick(Qt.Key_Z)
        keyClick(Qt.Key_Z)
        tryCompare(results, "count", 0)
        keyClick(Qt.Key_Return)
        compare(launcher.visible, true)
        compare(requests, ["Firejail"])

        keyClick(Qt.Key_A, Qt.ControlModifier)
        for (const key of [Qt.Key_J, Qt.Key_A, Qt.Key_I, Qt.Key_L])
            keyClick(key)
        compare(search.text, "jail")
        tryCompare(results, "count", 1)
        compare(results.currentIndex, 0)
        keyClick(Qt.Key_Escape)
        tryCompare(launcher, "visible", false)
        compare(requests, ["Firejail"])

        keyClick(Qt.Key_F2)
        tryCompare(search, "activeFocus", true)
        compare(search.text, "")
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "visible", false)

        keyClick(Qt.Key_F2)
        tryVerify(() => launcher.opened && results.itemAtIndex(0) !== null)
        search.text = "firefox"
        tryCompare(results, "count", 1)
        tryVerify(() => results.itemAtIndex(0) !== null)
        const first = results.itemAtIndex(0)
        mouseClick(first, first.width / 2, first.height / 2)
        tryCompare(launcher, "visible", false)
        compare(requests, ["Firejail", "Firefox"])
    }

    function test_launcher_ten_visible_rows() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 900, height: 700 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const launcher = findChild(preview, "straightBarLauncher")
        launcher.desktopApplications = Array.from({ length: 15 }, (_, index) => ({
            id: "app" + index, name: "App " + index
        }))
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        const list = findChild(launcher.contentItem, "straightLauncherResults")
        compare(list.count, 15)
        compare(list.height, 10 * launcher.rowHeight)
        compare(launcher.visibleRows, 10)
        for (let index = 0; index < 12; index++)
            keyClick(Qt.Key_Down)
        compare(list.currentIndex, 12)
        tryVerify(() => list.contentY > 0)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        search.text = "App 14"
        compare(list.count, 1)
        compare(launcher.visibleRows, 2)
    }

    function test_launcher_metadata_search() {
        const component = Qt.createComponent(Qt.resolvedUrl("../LauncherPanel.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const launcher = createTemporaryObject(component, test, {parent: test.contentItem, fontFamily: "sans",
            desktopApplications: [{id:"org.example.Editor.desktop", name:"Escritor", genericname:"Editor de texto",
                comment:"Criar documentos", keywords:"notas escrita"}, {id:"second.desktop", name:"Outro"}]})
        launcher.open()
        tryCompare(launcher, "opened", true)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        const results = findChild(launcher.contentItem, "straightLauncherResults")
        for (const phrase of ["editor texto", "documentos", "notas", "org.example.editor"]) {
            search.text = phrase
            compare(results.count, 1)
            compare(launcher.results[0].name, "Escritor")
        }
        search.text = "notas ausente"
        compare(results.count, 0)
        launcher.close()
    }

    function test_launcher_desktop_activation() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const launcher = findChild(preview, "straightBarLauncher")
        const requests = []
        launcher.activationRequested.connect(id => requests.push(id))
        launcher.iconSource = icon => icon
        launcher.desktopApplications = [
            { id: "broken.desktop", name: "Focus Broken" },
            { id: "probe.desktop", name: "Focus Probe", icon: Qt.resolvedUrl("../preview-26px.png") },
            { id: "other.desktop", name: "Other App" }
        ]
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        const results = findChild(launcher.contentItem, "straightLauncherResults")
        tryCompare(search, "activeFocus", true)
        compare(search.text, "")
        compare(results.count, 3)
        keyClick(Qt.Key_F)
        tryCompare(results, "count", 2)
        tryVerify(() => results.itemAtIndex(0) && results.itemAtIndex(1))
        const fallback = findChild(results.itemAtIndex(0), "launcherIconFallback")
        const appIcon = findChild(results.itemAtIndex(1), "launcherAppIcon")
        tryCompare(fallback, "visible", true)
        tryCompare(appIcon, "status", Image.Ready)
        compare(findChild(results.itemAtIndex(1), "launcherIconFallback").visible, false)
        const heightBeforeActivation = launcher.height
        keyClick(Qt.Key_Return)
        keyClick(Qt.Key_Return)
        compare(requests, ["broken.desktop"])
        compare(launcher.activating, true)
        compare(launcher.statusText, "Abrindo Focus Broken…")
        compare(launcher.height, heightBeforeActivation)
        compare(launcher.opened, true)

        launcher.finishActivation(false)
        compare(launcher.statusText, "Falha ao abrir Focus Broken")
        compare(search.text, "f")
        compare(search.activeFocus, true)
        keyClick(Qt.Key_Down)
        compare(results.currentIndex, 1)
        keyClick(Qt.Key_Return)
        compare(requests, ["broken.desktop", "probe.desktop"])
        launcher.finishActivation(true)
        tryCompare(launcher, "visible", false)

        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        compare(search.text, "")
        compare(launcher.statusText, "")
        keyClick(Qt.Key_Return)
        compare(launcher.activating, true)
        keyClick(Qt.Key_Escape)
        tryCompare(launcher, "visible", false)
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        compare(launcher.activating, true)
        launcher.finishActivation(true)
        compare(launcher.opened, true)
    }

    function test_launcher_rank_accents_and_catalog_selection() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 300 })
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const launcher = findChild(preview, "straightBarLauncher")
        const entries = [
            { id: "catalog.desktop", name: "Catálogo", keywords: "edição" },
            { id: "interior.desktop", name: "Mesa de edição" },
            { id: "prefix.desktop", name: "Edição de fotos" },
            { id: "exact.desktop", name: "Edição" },
            { id: "second.desktop", name: "Edição" }
        ]
        launcher.desktopApplications = entries
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        const search = findChild(launcher.contentItem, "straightLauncherInput")
        const list = findChild(launcher.contentItem, "straightLauncherResults")
        const clear = findChild(launcher.contentItem, "launcherClear")
        tryCompare(search, "activeFocus", true)
        search.text = "edicao"
        tryCompare(list, "count", 5)
        compare(launcher.results.map(app => app.id), ["exact.desktop", "second.desktop", "prefix.desktop", "interior.desktop", "catalog.desktop"])
        compare(launcher.resultDetail(launcher.results[1]), "second.desktop")
        keyClick(Qt.Key_Down)
        compare(launcher.results[list.currentIndex].id, "second.desktop")
        launcher.desktopApplications = [entries[4], entries[3], entries[1], entries[2], entries[0]]
        tryCompare(list, "currentIndex", 0)
        compare(launcher.results[list.currentIndex].id, "second.desktop")
        launcher.desktopApplications = entries.slice(0, -1)
        tryCompare(list, "count", 4)
        compare(launcher.results[list.currentIndex].id, "exact.desktop")
        search.text = "ausente"
        tryVerify(() => findChild(launcher.contentItem, "straightLauncherEmpty").visible)
        compare(list.currentIndex, -1)
        clear.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(search, "text", "")
        tryCompare(search, "activeFocus", true)
        compare(list.count, 4)
    }

    function test_launcher_catalog_feedback_and_retry() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 240 })
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const launcher = findChild(preview, "straightBarLauncher")
        launcher.desktopApplications = []
        launcher.catalogLoading = true
        let retries = 0
        launcher.catalogRetryRequested.connect(() => retries++)
        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        compare(launcher.emptyTitle, "Carregando aplicativos…")
        const retry = findChild(launcher.contentItem, "launcherRetryCatalog")
        verify(!retry.visible)
        launcher.catalogLoading = false
        launcher.catalogError = "Falha ao carregar aplicativos"
        tryCompare(retry, "visible", true)
        retry.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(retries, 1)
        launcher.catalogError = ""
        launcher.desktopApplications = [{ id: "ok.desktop", name: "Editor de fotografia e ilustração digital" }]
        const list = findChild(launcher.contentItem, "straightLauncherResults")
        tryCompare(list, "count", 1)
        const title = findChild(list.itemAtIndex(0), "launcherResultTitle")
        tryCompare(title, "maximumLineCount", 2)
        compare(title.text, "Editor de fotografia e ilustração digital")
    }

    function test_wireless_data() {
        return [ { tag: "wide", width: 1100, height: 620 }, { tag: "compact", width: 320, height: 220 } ]
    }

    function test_clipboard_preview_controller() {
        const component = Qt.createComponent(Qt.resolvedUrl("../ClipboardPreviewController.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const control = createTemporaryObject(component, test)
        const requests = [], shown = []
        control.requested.connect(id => requests.push(id))
        control.ready.connect(entry => shown.push(entry.id))
        control.selectedId = "1"
        compare(requests.length, 0)
        control.active = true
        compare(requests, ["1"])
        control.selectedId = "2"
        control.complete("1", {id: "1", image: "data:image/png;base64,AAAA"})
        compare(requests, ["1", "2"])
        compare(shown.length, 0)
        control.complete("2", {id: "2", image: "data:image/png;base64,BBBB"})
        compare(shown, ["2"])
        control.selectedId = "1"
        compare(shown, ["2", "1"])
        compare(requests.length, 2)
        control.invalidate()
        tryCompare(control, "pendingId", "1")
        compare(requests.length, 3)
        control.invalidate()
        control.complete("1", {id: "1", image: "data:image/png;base64,AAAA"})
        tryVerify(() => requests.length === 4)
        compare(shown.length, 2)
        control.active = false
        control.complete("1", {id: "1", image: "data:image/png;base64,AAAA"})
        compare(control.order.length, 0)
        compare(shown.length, 2)
        control.active = true
        compare(requests.length, 5)
        control.complete("1", {id: "1", image: "data:image/png;base64,AAAA"})
        for (let n = 2; n <= 5; n++) {
            control.selectedId = String(n)
            control.complete(String(n), {id: String(n), image: "data:image/png;base64,AAAA"})
        }
        compare(control.order.length, 4)
        verify(control.cache["1"] === undefined)
        verify(control.cache["5"] !== undefined)
        control.active = false
        compare(control.order.length, 0)
    }

    function test_clipboard_data() {
        return test_wireless_data()
    }

    function test_emoji_data() {
        return test_wireless_data()
    }

    function test_resources_data() {
        return test_wireless_data()
    }

    function test_package_review_blocks_unavailable_transaction() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 360 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const packages = preview.panels.packages
        packages.live = true
        const search = findChild(packages.contentItem, "packageSearch")
        const details = findChild(packages.contentItem, "packageDetails")
        const action = findChild(packages.contentItem, "packageInstall")
        let requests = 0
        let launches = 0
        packages.launchRequested.connect(() => ++launches)
        packages.reviewRequested.connect(() => {
            ++requests
            packages.review = {
                rows: [packages.selection, { name: "yyjson", repository: "extra", version: "0.12.0", download: 8192 }],
                conflicts: requests === 1 ? ["fastfetch · fastfetch-git"] : [],
                canLaunch: requests > 1,
                toolsReady: true
            }
        })
        preview.togglePanel("packages")
        tryCompare(search, "activeFocus", true)
        search.text = "fastfetch"
        keyClick(Qt.Key_Return)
        tryCompare(details, "activeFocus", true)
        tryCompare(action, "enabled", false)
        const warning = findChild(details, "packageReviewWarning")
        tryCompare(warning, "visible", true)
        verify(warning.text.includes("fastfetch-git"))
        const catalog = packages.catalog
        packages.catalog = []
        tryCompare(details, "visible", true)
        compare(packages.reviewRows.length, 2)
        keyClick(Qt.Key_Return)
        compare(launches, 0)
        packages.catalog = catalog
        keyClick(Qt.Key_Escape)
        tryCompare(search, "activeFocus", true)
        compare(search.text, "fastfetch")
        compare(packages.marked, ["extra/fastfetch"])
        keyClick(Qt.Key_Return)
        tryCompare(action, "enabled", true)
        tryCompare(warning, "visible", false)
        keyClick(Qt.Key_Return)
        compare(launches, 1)
    }

    function test_installers_and_arch_menu_data() {
        return test_wireless_data()
    }

    function test_update_opens_only_the_terminal() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 640, height: 480 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const menu = findChild(preview, "archMenu")
        const list = findChild(menu.contentItem, "archMenuList")
        preview.togglePanel("archMenu")
        tryCompare(list, "activeFocus", true)
        const index = menu.entries.findIndex(entry => entry.target === "update")
        verify(index >= 0)
        verify(menu.isAvailable(menu.entries[index]))
        list.currentIndex = index
        keyClick(Qt.Key_Return)
        tryCompare(menu, "visible", false)
        tryCompare(preview, "previewFeedback", "Terminal de atualização simulado")
        verify(!preview.panels.packages.visible)
        preview.togglePanel("archMenu")
        tryCompare(list, "activeFocus", true)
        menu.availableTargets = ["packages"]
        verify(!menu.isAvailable(menu.entries[index]))
        menu.openEntry(index)
        verify(menu.opened)
    }

    function test_removal_routes_focus_the_confirmation_action() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1000, height: 700 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const menu = findChild(preview, "archMenu")
        const menuList = findChild(menu.contentItem, "archMenuList")
        for (const [target, name] of [["removePackages", "helium"], ["removeFlatpaks", "flatseal"]]) {
            preview.togglePanel("archMenu")
            tryCompare(menu, "opened", true)
            tryCompare(menuList, "activeFocus", true)
            menuList.currentIndex = menu.entries.findIndex(entry => entry.title === "Remover")
            verify(menuList.currentIndex >= 0)
            keyClick(Qt.Key_Right)
            compare(menu.entries.map(entry => entry.target), ["removePackages", "removeFlatpaks"])
            if (target === "removeFlatpaks")
                keyClick(Qt.Key_Down)
            keyClick(Qt.Key_Return)
            const remover = preview.panels[target]
            tryCompare(remover, "opened", true)
            const search = findChild(remover.contentItem, "packageSearch")
            const back = findChild(remover.contentItem, "packageBack")
            const action = findChild(remover.contentItem, "packageInstall")
            search.text = name
            compare(remover.results.length, 1)
            keyPress(Qt.Key_Return)
            tryCompare(action, "activeFocus", true)
            keyRelease(Qt.Key_Return)
            compare(remover.reviewRows.length, 1)
            compare(findChild(remover.contentItem, "packageReviewHeading").text, "Revisar remoção")
            keyClick(Qt.Key_Escape)
            tryCompare(search, "activeFocus", true)
            compare(search.text, name)
            keyClick(Qt.Key_Return)
            tryCompare(action, "activeFocus", true)
            const review = remover.review
            remover.review = Object.assign({}, review, {canLaunch: false})
            tryCompare(back, "activeFocus", true)
            verify(!action.enabled)
            remover.review = review
            tryCompare(action, "activeFocus", true)
            keyClick(Qt.Key_Return)
            tryCompare(search, "activeFocus", true)
            compare(remover.review, null)
            keyClick(Qt.Key_Escape)
            tryCompare(remover, "visible", false)
        }
    }

    function test_installers_and_arch_menu(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const menu = findChild(preview, "archMenu")
        const menuList = findChild(menu.contentItem, "archMenuList")
        const logo = findChild(preview, "archLogo")
        const packages = findChild(preview, "packagePanel")
        const aur = findChild(preview, "aurPanel")
        const flatpak = findChild(preview, "flatpakPanel")
        const officialSearch = findChild(packages.contentItem, "packageSearch")
        const aurSearch = findChild(aur.contentItem, "packageSearch")
        const flatpakSearch = findChild(flatpak.contentItem, "packageSearch")
        const list = findChild(aur.contentItem, "packageResults")
        const details = findChild(aur.contentItem, "packageDetails")
        const warning = findChild(details, "packageWarning")
        const recipe = findChild(details, "packageRecipe")
        const feedback = findChild(aur.contentItem, "packageFeedback")

        mouseClick(logo, logo.width / 2, logo.height / 2)
        tryCompare(menuList, "activeFocus", true)
        tryVerify(() => menuList.itemAtIndex(0) !== null)
        verify(findChild(menuList.itemAtIndex(0), "archMenuRow").outlineFocused)
        fuzzyCompare(menu.x + menu.width / 2, data.width / 2, 1)
        fuzzyCompare(menu.y + menu.height / 2, data.height / 2, 1)
        for (let row = 0; row < 4; row++)
            keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Right)
        compare(menu.groupIndex, 4)
        compare(menuList.count, 5)
        compare(menu.entries.slice(0, 2).map(entry => entry.title), ["Navegadores", "Editores de texto"])
        compare(menu.entries.slice(2).map(entry => entry.target), ["packages", "aur", "flatpak"])
        keyClick(Qt.Key_Escape)
        tryCompare(menu, "groupIndex", -1)
        keyClick(Qt.Key_Escape)
        tryCompare(menu, "visible", false)
        mouseClick(logo, logo.width / 2, logo.height / 2)
        tryCompare(menuList, "activeFocus", true)
        tryCompare(menu, "groupIndex", -1)
        for (let row = 0; row < 4; row++)
            keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        for (let row = 0; row < 3; row++)
            keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(menu, "visible", false)
        tryCompare(aurSearch, "activeFocus", true)
        verify(aur.results.length > 1)
        verify(aur.results.every(entry => entry.repository === "aur"))
        compare(aur.selection.name, "fastfetch-git")
        tryVerify(() => list.width > 180)
        compare(findChild(aur.contentItem, "packageSource"), null)

        keyClick(Qt.Key_Tab)
        compare(aur.marked, ["fastfetch-git"])
        if (data.width === 320) {
            compare(details.visible, false)
            keyClick(Qt.Key_D, Qt.ControlModifier)
        }
        tryCompare(details, "visible", true)
        tryCompare(warning, "visible", true)
        verify(warning.text.includes("fastfetch (extra)"))
        if (data.width === 320) {
            keyClick(Qt.Key_J, Qt.AltModifier)
            tryVerify(() => details.contentItem.contentY > 0)
        }
        keyClick(Qt.Key_B, Qt.AltModifier)
        tryCompare(recipe, "visible", true)
        verify(recipe.text.includes("pkgname=fastfetch-git"))
        keyClick(Qt.Key_B, Qt.AltModifier)
        tryCompare(recipe, "visible", false)
        keyClick(Qt.Key_Return)
        tryVerify(() => aur.review !== null)
        tryCompare(details, "activeFocus", true)
        compare(aur.reviewRows.map(entry => entry.name), ["fastfetch-git"])
        compare(list.visible, false)
        keyClick(Qt.Key_Escape)
        tryCompare(aurSearch, "activeFocus", true)
        compare(aur.marked, ["fastfetch-git"])
        keyClick(Qt.Key_Return)
        tryCompare(details, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(aurSearch, "activeFocus", true)
        compare(aur.marked.length, 0)
        compare(feedback.text, "Simulação concluída · 1 pacote")

        keyClick(Qt.Key_F8)
        tryCompare(aur, "visible", false)
        tryCompare(officialSearch, "activeFocus", true)
        officialSearch.text = "fastfetch"
        compare(packages.results.length, 1)
        compare(packages.selection.repository, "extra")
        keyClick(Qt.Key_F10)
        tryCompare(packages, "visible", false)
        tryCompare(flatpakSearch, "activeFocus", true)
        flatpakSearch.text = "org.gimp.gimp"
        compare(flatpak.results.length, 1)
        compare(flatpak.selection.repository, "Flathub")
        compare(flatpak.selection.name, "GIMP")
        const flatpakInstall = findChild(flatpak.contentItem, "packageInstall")
        mouseClick(flatpakInstall)
        tryVerify(() => flatpak.review !== null)
        const back = findChild(flatpak.contentItem, "packageBack")
        mouseClick(back)
        tryCompare(flatpakSearch, "activeFocus", true)
        compare(flatpak.marked, ["GIMP"])
        keyClick(Qt.Key_F9)
        tryCompare(flatpak, "visible", false)
        tryCompare(aurSearch, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        tryCompare(aur, "visible", false)

        menu.availableTargets = ["launcher", "clipboard", "wifi"]
        menu.showPreviewShortcuts = false
        keyClick(Qt.Key_F11)
        tryCompare(menuList, "activeFocus", true)
        compare(menuList.count, 8)
        compare(menu.rootEntries.map(entry => entry.title),
            ["Aplicativos", "Aparência", "Acionar", "Configuração", "Instalar", "Remover", "Atualizar", "Sistema"])
        menu.openEntry(7)
        compare(menu.entries.length, 7)
        verify(menu.entries.every(entry => !menu.isAvailable(entry)))
        menu.openEntry(0)
        compare(menu.groupIndex, 7)
        menu.goBack()
        menuList.currentIndex = 0
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Right)
        compare(menu.entries[0].target, "clipboard")
        verify(menu.isAvailable(menu.entries[0]))
        verify(!menu.isAvailable(menu.entries[1]))
        keyClick(Qt.Key_Escape)
        tryCompare(menu, "groupIndex", -1)
        keyClick(Qt.Key_Escape)
        tryCompare(menu, "visible", false)
        keyClick(Qt.Key_F11)
        tryCompare(menuList, "activeFocus", true)
        tryCompare(menu, "groupIndex", -1)
        for (let row = 0; row < 3; row++)
            keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Right)
        compare(menu.entries.filter(entry => entry.target).map(entry => entry.target),
            ["resources", "wifi", "bluetooth", "volume", "monitor", "energy", "shortcuts"])
        compare(menuList.currentIndex, 1)
        verify(menu.isAvailable(menu.entries[menuList.currentIndex]))
        keyClick(Qt.Key_Return)
        tryCompare(menu, "visible", false)
        tryCompare(findChild(preview, "wifiPanel"), "opened", true)
    }

    function test_resources(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const emoji = findChild(preview, "emojiPanel")
        const panel = findChild(preview, "resourcePanel")
        const overview = findChild(panel.contentItem, "resourceOverviewButton")
        const metrics = findChild(panel.contentItem, "resourceMetrics")
        const network = findChild(panel.contentItem, "resourceNetwork")
        const search = findChild(panel.contentItem, "resourceSearch")
        const list = findChild(panel.contentItem, "resourceProcessList")
        const ram = findChild(panel.contentItem, "resourceSort-ram")
        const pid = findChild(panel.contentItem, "resourceSort-pid")
        const empty = findChild(panel.contentItem, "resourceEmpty")

        keyClick(Qt.Key_F6)
        tryCompare(emoji, "opened", true)
        keyClick(Qt.Key_F7)
        tryCompare(emoji, "visible", false)
        tryCompare(panel, "opened", true)
        verify(panel.width <= data.width - 16)
        verify(panel.height <= data.height - 16)
        compare(metrics.visible, true)
        compare(panel.filteredProcesses[0].name, "Chromium")

        if (data.width === 320) {
            tryCompare(overview, "activeFocus", true)
            compare(search.visible, false)
            tryVerify(() => network.mapToItem(panel.contentItem, 0, network.height).y <= panel.availableHeight)
            keyClick(Qt.Key_Tab, Qt.ControlModifier)
            compare(metrics.visible, false)
        }
        tryCompare(search, "activeFocus", true)
        compare(list.count, 5)
        for (let row = 0; row < 4; row++)
            keyClick(Qt.Key_Down)
        compare(list.currentIndex, 4)
        if (data.width === 320) {
            tryVerify(() => {
                const row = list.itemAtIndex(4)
                return row && list.contentY > 0 && row.mapToItem(list, 0, row.height).y <= list.height + 1
            })
        }

        for (const key of [Qt.Key_1, Qt.Key_0, Qt.Key_4, Qt.Key_2])
            keyClick(key)
        tryCompare(list, "count", 1)
        compare(panel.filteredProcesses[0].name, "Quickshell")
        compare(list.currentIndex, 0)
        search.text = "hyPR"
        compare(panel.filteredProcesses[0].pid, 912)
        search.text = "zzz"
        tryCompare(empty, "visible", true)
        compare(list.currentIndex, -1)
        search.clear()
        tryCompare(list, "count", 5)

        ram.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(panel.sortKey, "ram")
        compare(panel.filteredProcesses[0].ram, 1229)
        keyClick(Qt.Key_Return)
        compare(panel.filteredProcesses[0].ram, 24)
        pid.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(panel.filteredProcesses.map(process => process.pid), [840, 912, 1042, 1620, 2841])

        if (data.width === 320) {
            keyClick(Qt.Key_Tab, Qt.ControlModifier)
            tryCompare(overview, "activeFocus", true)
            compare(metrics.visible, true)
        }
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
    }

    function test_shortcut_window_data() {
        return [{ tag: "wide", width: 1100, height: 620 },
                { tag: "compact", width: 320, height: 220 }]
    }

    function test_shortcut_window(data) {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = findChild(preview, "shortcutPanel")
        const search = findChild(panel.contentItem, "shortcutSearch")
        const list = findChild(panel.contentItem, "shortcutList")
        preview.togglePanel("archMenu")
        const menu = findChild(preview, "archMenu")
        tryCompare(menu, "opened", true)
        menu.openEntry(3)
        const shortcutIndex = menu.entries.findIndex(entry => entry.target === "shortcuts")
        verify(shortcutIndex >= 0)
        menu.openEntry(shortcutIndex)
        tryCompare(panel, "opened", true)
        tryCompare(search, "activeFocus", true)
        verify(panel.width <= data.width - 16)
        verify(panel.height <= data.height - 16)
        compare(list.count, 3)
        keyClick(Qt.Key_Down)
        compare(list.currentIndex, 1)
        const entries = panel.entries
        const selectedKey = panel.selectedKey
        panel.entries = [entries[0], entries[2], entries[1], entries[1]]
        tryCompare(list, "currentIndex", 2)
        compare(panel.selectedKey, selectedKey)
        keyClick(Qt.Key_Down)
        compare(list.currentIndex, 3)
        compare(panel.selectedKey, selectedKey)
        keyClick(Qt.Key_Home, Qt.ControlModifier)
        compare(list.currentIndex, 0)
        keyClick(Qt.Key_End, Qt.ControlModifier)
        compare(list.currentIndex, 3)
        keyClick(Qt.Key_PageUp)
        verify(list.currentIndex < 3)
        panel.entries = entries
        search.text = "arquivos"
        tryCompare(list, "count", 1)
        compare(panel.filteredEntries[0].keys, "SUPER + SHIFT + F")
        panel.entries = [{ keys: "SUPER + CTRL + SHIFT + LEFT",
            description: "<b>Área de trabalho e configuração de janelas</b>", submap: "organização" }]
        tryCompare(list, "count", 0)
        search.text = "super+ctrl"
        tryCompare(list, "count", 1)
        search.text = "organizacao"
        tryCompare(list, "count", 1)
        tryVerify(() => list.itemAtIndex(0) !== null)
        const description = findChild(list.itemAtIndex(0), "shortcutDescription")
        const keys = findChild(list.itemAtIndex(0), "shortcutKeys")
        compare(description.textFormat, Text.PlainText)
        if (data.width === 320) {
            tryVerify(() => description.lineCount > 1)
            verify(keys.mapToItem(list.itemAtIndex(0), 0, 0).y > description.y)
        }
        search.text = "não existe"
        compare(list.count, 0)
        panel.liveError = "Atalhos indisponíveis"
        const feedback = findChild(panel.contentItem, "shortcutFeedback")
        tryCompare(feedback, "text", "Atalhos indisponíveis")
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
    }

    function test_saver_preview_data() {
        return test_central_menu_search_data()
    }

    function test_saver_preview(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, {width: data.width, height: data.height})
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const previousStyle = Appearance.DesktopTheme.cornerStyle
        Appearance.DesktopTheme.cornerStyle = data.style
        const energy = preview.panels.energy
        preview.togglePanel("energy")
        tryCompare(energy, "opened", true)
        const saver = findChild(energy.contentItem, "idle-saver")
        const lock = findChild(energy.contentItem, "idle-lock")
        const off = findChild(energy.contentItem, "idle-off")
        compare(saver.value, 150)
        saver.forceActiveFocus()
        tryCompare(saver, "activeFocus", true)
        keyClick(Qt.Key_Right)
        compare(preview.samplePower.saver, 180)
        keyClick(Qt.Key_Down)
        tryCompare(lock, "activeFocus", true)
        keyClick(Qt.Key_Left)
        compare(preview.samplePower.lock, 240)
        compare(lock.previous, 0)
        keyClick(Qt.Key_Down)
        tryCompare(off, "activeFocus", true)
        keyClick(Qt.Key_Right)
        compare(preview.samplePower.off, 900)
        const hibernate = findChild(energy.contentItem, "idle-lockedHibernate")
        keyClick(Qt.Key_Down)
        tryCompare(hibernate, "activeFocus", true)
        compare(hibernate.value, 1800)
        keyClick(Qt.Key_Left)
        compare(preview.samplePower.lockedHibernate, 900)
        for (let i = 0; i < 3; ++i) keyClick(Qt.Key_Left)
        compare(hibernate.value, 0)
        compare(preview.samplePower.off, 900)
        findChild(energy.contentItem, "idle-motion").forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(preview.samplePower.motion, false)
        findChild(energy.contentItem, "idle-preview").forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(energy, "visible", false)
        const loader = findChild(preview, "saverPreview")
        tryCompare(loader, "active", true)
        const clock = findChild(loader.item, "saverClock")
        const battery = findChild(loader.item, "saverBattery")
        verify(battery.visible)
        verify(!loader.item.drifting)
        const previousTheme = Appearance.DesktopTheme.current
        try {
            for (const theme of Appearance.DesktopTheme.names) {
                Appearance.DesktopTheme.current = theme.key
                verify(contrast(loader.item.ink, loader.item.color) > 7)
                verify(contrast(loader.item.accent, loader.item.color) > 3)
                verify(clock.x >= 0 && clock.x + clock.width <= loader.width + 1)
                verify(clock.y >= 0 && clock.y + clock.height <= loader.height + 1)
            }
        } finally {
            Appearance.DesktopTheme.current = previousTheme
            Appearance.DesktopTheme.cornerStyle = previousStyle
        }
        preview.updateSamplePower("idle:battery:0")
        tryCompare(battery, "visible", false)
        keyClick(Qt.Key_Escape)
        tryCompare(loader, "active", false)
    }

    function test_live_power_controls() {
        const component = Qt.createComponent(Qt.resolvedUrl("../PowerPanel.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const panel = createTemporaryObject(component, test, { parent: test.contentItem,
            width: 384, height: 326, fontFamily: "sans", iconFamily: "sans",
            dataSource: {percent: 72, state: 1, source: "ac", limit: true, end: 80,
                profile: "balanced", profiles: ["power-saver", "balanced", "performance"]} })
        verify(panel !== null)
        let action = ""
        panel.requested.connect(value => action = value)
        panel.open()
        tryCompare(panel, "opened", true)
        compare(findChild(panel.contentItem, "powerPercentage").text, "72%")
        const profile = findChild(panel.contentItem, "powerProfile-power-saver")
        mouseClick(profile, profile.width / 2, profile.height / 2)
        compare(action, "power-saver")
        const limit = findChild(panel.contentItem, "powerChargeLimit")
        tryVerify(() => limit.width > 0 && limit.height > 0)
        limit.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(action, "limit")
        action = ""
        mouseClick(limit, limit.width / 2, limit.height / 2)
        compare(action, "limit")
        const extra = findChild(panel, "powerExtraMenu")
        mouseClick(panel.contentItem, 4, 4, Qt.RightButton)
        tryCompare(extra, "opened", true)
        const awake = findChild(extra.contentItem, "powerStayAwake")
        mouseClick(awake, awake.width / 2, awake.height / 2)
        compare(action, "awake")
        limit.forceActiveFocus()
        keyClick(Qt.Key_F10, Qt.ShiftModifier)
        tryCompare(extra, "opened", true)
        extra.close()
        panel.height = Qt.binding(() => panel.preferredHeight)
        const view = findChild(panel.contentItem, "powerScroll").contentItem
        panel.dataSource = Object.assign({}, panel.dataSource, {percent: 100, state: 4, limit: false})
        tryVerify(() => panel.height < 260 && Math.abs(view.height - view.contentHeight) <= 1)
        panel.dataSource = {source: "ac", profiles: []}
        tryVerify(() => panel.height < 160 && Math.abs(view.height - view.contentHeight) <= 1)
        panel.close()
    }

    function test_live_power_states() {
        const component = Qt.createComponent(Qt.resolvedUrl("../PowerPanel.qml"))
        const snapshot = {percent: 80, state: 1, source: "ac", limit: true, end: 80, atLimit: true,
            history: Array(8).fill({value: 100}), profile: "balanced", profiles: ["power-saver", "balanced"]}
        const panel = createTemporaryObject(component, test, { parent: test.contentItem,
            width: 304, height: 204, fontFamily: "sans", iconFamily: "sans", dataSource: snapshot })
        let action = ""
        panel.requested.connect(value => action = value)
        panel.open()
        tryCompare(panel, "opened", true)
        compare(panel.statusText, "limite de carga atingido")
        const saver = findChild(panel.contentItem, "powerProfile-power-saver")
        keyClick(Qt.Key_Right)
        tryCompare(saver, "activeFocus", true)
        panel.dataSource = JSON.parse(JSON.stringify(snapshot))
        verify(saver.activeFocus)
        keyClick(Qt.Key_Return)
        compare(action, "power-saver")
        const more = findChild(panel.contentItem, "powerMore")
        more.forceActiveFocus()
        tryCompare(findChild(panel.contentItem, "powerScroll").contentItem, "contentY", 0)
        mouseClick(more)
        const extra = findChild(panel, "powerExtraMenu")
        tryCompare(extra, "opened", true)
        verify(extra.width <= panel.availableWidth && extra.height <= panel.availableHeight)
        const history = findChild(extra.contentItem, "powerHistory")
        verify(history.lineCount > 1 && history.width <= extra.availableWidth)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        compare(action, "once")
        tryCompare(extra, "opened", false)
        panel.dataSource = {source: "ac", profiles: []}
        verify(!findChild(panel.contentItem, "powerChargeLimit").visible)
        verify(!findChild(panel.contentItem, "powerProfileGroup").visible)
        panel.close()
    }

    function test_live_power_percentage() {
        const component = Qt.createComponent(Qt.resolvedUrl("../PowerPanel.qml"))
        const state = {percent: 62, source: "ac", state: 1, end: 80, limit: true, chargeMinimum: 30,
            profile: "balanced", profiles: ["balanced"]}
        const panel = createTemporaryObject(component, test, { parent: test.contentItem,
            width: 384, height: 326, fontFamily: "sans", iconFamily: "sans", dataSource: state })
        const actions = []
        panel.requested.connect(value => actions.push(value))
        panel.open()
        tryCompare(panel, "opened", true)
        const slider = findChild(panel.contentItem, "powerThreshold")
        const label = findChild(panel.contentItem, "powerLimitValue")
        verify(slider.visible)
        compare(slider.value, 80)
        slider.forceActiveFocus()
        keyClick(Qt.Key_Left)
        keyClick(Qt.Key_Left)
        compare(label.text, "78%")
        tryVerify(() => actions.length === 1)
        compare(actions[0], "charge:78")
        panel.dataSource = Object.assign({}, state, {error: "denied"})
        tryCompare(slider, "value", 80)
        mousePress(slider, slider.width / 2, 12)
        mouseMove(slider, slider.width - 1, 12)
        wait(250)
        compare(actions.length, 1)
        mouseRelease(slider, slider.width - 1, 12)
        tryVerify(() => actions.length === 2)
        compare(actions[1], "charge:100")
        panel.dataSource = Object.assign({}, state, {end: 100, limit: false})
        compare(label.text, "100%")
        mouseClick(slider, 1, 12)
        tryVerify(() => actions.length === 3)
        compare(actions[2], "charge:30")
        panel.dataSource = {source: "ac", limit: true, end: 80}
        verify(!slider.visible)
        panel.dataSource = {source: "ac", profiles: ["balanced"], profile: "balanced"}
        verify(!findChild(panel.contentItem, "powerChargeLimit").visible)
        verify(findChild(panel.contentItem, "powerProfileGroup").visible)
        panel.close()
    }

    function test_live_power_compact() {
        const component = Qt.createComponent(Qt.resolvedUrl("../PowerPanel.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const panel = createTemporaryObject(component, test, { parent: test.contentItem,
            width: 304, height: 204, fontFamily: "sans", iconFamily: "sans",
            dataSource: {percent: 72, state: 1, source: "ac", limit: true, end: 80,
                profile: "balanced", profiles: ["power-saver", "balanced", "performance"]} })
        panel.open()
        tryCompare(panel, "opened", true)
        const limit = findChild(panel.contentItem, "powerChargeLimit")
        const percentage = findChild(panel.contentItem, "powerPercentage")
        const beforeY = percentage.mapToItem(panel.contentItem, 0, 0).y
        limit.forceActiveFocus()
        tryVerify(() => findChild(panel.contentItem, "powerScroll").contentItem.contentY > 0)
        compare(percentage.mapToItem(panel.contentItem, 0, 0).y, beforeY)
        let action = ""
        panel.requested.connect(value => action = value)
        keyClick(Qt.Key_Return)
        compare(action, "limit")
        panel.close()
    }

    function test_resource_live_snapshot() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 620 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = findChild(preview, "resourcePanel")
        panel.live = true
        const icon = findChild(findChild(preview, "topBar"), "resources")
        verify(icon !== null)
        mouseClick(icon, icon.width / 2, icon.height / 2)
        tryCompare(panel, "opened", true)
        const cpu = findChild(panel.contentItem, "resourceMetric-CPU")
        const gpu = findChild(panel.contentItem, "resourceMetric-GPU")
        const cpuReading = findChild(cpu, "resourceMetricReading")
        const gpuReading = findChild(gpu, "resourceMetricReading")
        compare(cpuReading.text, "—")
        compare(panel.processes.length, 0)
        panel.snapshot = { cpu: 24.1, cpuTemp: 48, gpu: null, gpuTemp: null,
            cpuHistory: [15, 24.1], gpuHistory: [], memory: {used: 1024, total: 2048},
            disk: {used: 1024, total: 4096}, network: {down: 2048, up: 1024},
            processes: [{name: "example", pid: 5, cpu: 1.2, ram: 12, glyph: ""},
                        {name: "other", pid: 8, cpu: 2, ram: 20, glyph: ""}] }
        compare(cpuReading.text, "24%")
        compare(gpuReading.text, "—")
        compare(panel.filteredProcesses[0].pid, 8)
        const list = findChild(panel.contentItem, "resourceProcessList")
        tryVerify(() => list.itemAtIndex(0) !== null)
        compare(findChild(list.itemAtIndex(0), "resourceProcessName").textFormat, Text.PlainText)
        list.currentIndex = 1
        compare(panel.selectedPid, 5)
        panel.snapshot = Object.assign({}, panel.snapshot, {processes: [
            {name: "example", pid: 5, cpu: 8, ram: 12, glyph: ""},
            {name: "other", pid: 8, cpu: 2, ram: 20, glyph: ""}]})
        compare(panel.filteredProcesses[list.currentIndex].pid, 5)
        const search = findChild(panel.contentItem, "resourceSearch")
        search.text = "other"
        compare(panel.filteredProcesses.length, 1)
        compare(panel.filteredProcesses[0].pid, 8)
    }

    function test_resource_selection_lifecycle() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 620 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = findChild(preview, "resourcePanel")
        const search = findChild(panel.contentItem, "resourceSearch")
        const list = findChild(panel.contentItem, "resourceProcessList")
        panel.live = true
        const first = {name: "Relatório", pid: 1, cpu: 5, ram: 10, glyph: ""}
        const second = {name: "second", pid: 2, cpu: 2, ram: 20, glyph: ""}
        panel.snapshot = {processes: [first, second]}
        keyClick(Qt.Key_F7)
        tryCompare(search, "activeFocus", true)
        compare(panel.selectedPid, 1)
        keyClick(Qt.Key_Down)
        compare(panel.selectedPid, 2)
        panel.snapshot = {processes: [Object.assign({}, first, {cpu: 1}), second]}
        compare(panel.filteredProcesses[list.currentIndex].pid, 2)
        compare(panel.selectedPid, 2)
        const ram = findChild(panel.contentItem, "resourceSort-ram")
        ram.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(panel.sortKey, "ram")
        compare(panel.filteredProcesses[list.currentIndex].pid, 2)
        compare(panel.selectedPid, 2)
        search.forceActiveFocus()
        search.text = "relatorio"
        compare(panel.filteredProcesses[list.currentIndex].pid, 1)
        compare(panel.selectedPid, 1)
        search.text = "none"
        compare(list.currentIndex, -1)
        compare(panel.selectedPid, -1)
        search.clear()
        compare(panel.filteredProcesses[list.currentIndex].pid, 2)
        compare(panel.selectedPid, 2)
        keyClick(Qt.Key_Down)
        compare(panel.selectedPid, 1)
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
        keyClick(Qt.Key_F7)
        tryCompare(panel, "opened", true)
        compare(list.currentIndex, 0)
        compare(panel.selectedPid, 2)
    }

    function test_resource_tall_narrow_layout() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")),
                                              test, { width: 320, height: 540 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = preview.panels.resources
        preview.togglePanel("resources")
        tryCompare(panel, "opened", true)
        verify(panel.compact)
        const overview = findChild(panel.contentItem, "resourceOverviewButton")
        const search = findChild(panel.contentItem, "resourceSearch")
        const list = findChild(panel.contentItem, "resourceProcessList")
        tryCompare(overview, "activeFocus", true)
        keyClick(Qt.Key_Tab, Qt.ControlModifier)
        tryCompare(search, "activeFocus", true)
        search.text = "quickshell"
        tryCompare(list, "count", 1)
        compare(panel.selectedPid, 1042)
    }

    function test_resource_overview_scrolls_in_short_work_area() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")),
                                              test, { width: 380, height: 154 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = preview.panels.resources
        preview.togglePanel("resources")
        tryCompare(panel, "opened", true)
        const overview = findChild(panel.contentItem, "resourceOverviewButton")
        const scroll = findChild(panel.contentItem, "resourceOverviewScroll")
        tryCompare(overview, "activeFocus", true)
        tryVerify(() => scroll.contentItem.height > 0 && scroll.contentItem.contentHeight > scroll.contentItem.height)
        keyClick(Qt.Key_PageDown)
        tryVerify(() => scroll.contentItem.contentY > 0)
        keyClick(Qt.Key_PageUp)
        tryCompare(scroll.contentItem, "contentY", 0)
    }

    function test_emoji(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const launcher = findChild(preview, "straightBarLauncher")
        const panel = findChild(preview, "emojiPanel")
        const search = findChild(panel.contentItem, "emojiSearch")
        const grid = findChild(panel.contentItem, "emojiGrid")
        const feedback = findChild(panel.contentItem, "emojiFeedback")
        const empty = findChild(panel.contentItem, "emojiEmpty")

        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        keyClick(Qt.Key_F6)
        tryCompare(launcher, "visible", false)
        tryCompare(panel, "opened", true)
        tryCompare(search, "activeFocus", true)
        compare(panel.selection[1], "Sorriso")
        compare(grid.count, 35)
        verify(panel.height <= data.height - 16)
        verify(panel.width <= data.width - 16)

        keyClick(Qt.Key_Down)
        compare(grid.currentIndex, panel.columns)
        keyClick(Qt.Key_Tab)
        tryCompare(grid, "activeFocus", true)
        keyClick(Qt.Key_Right)
        compare(grid.currentIndex, panel.columns + 1)
        if (data.width === 320) {
            for (let row = 0; row < 4; row++)
                keyClick(Qt.Key_Down)
            tryVerify(() => grid.contentY > 0)
        }
        keyClick(Qt.Key_PageDown)
        compare(panel.categoryIndex, 2)
        compare(panel.selection[1], "Gato")
        keyClick(Qt.Key_Backtab)
        tryCompare(search, "activeFocus", true)
        for (const key of [Qt.Key_C, Qt.Key_A, Qt.Key_F, Qt.Key_E])
            keyClick(key)
        tryCompare(grid, "count", 1)
        compare(panel.selection[1], "Café")
        keyClick(Qt.Key_Return)
        compare(feedback.text, "Cópia simulada")
        compare(panel.recent.length, 1)
        keyClick(Qt.Key_Return)
        compare(panel.recent.length, 1)

        search.text = "zzzzz"
        tryCompare(empty, "visible", true)
        compare(empty.text, "Nenhum emoji encontrado")
        keyClick(Qt.Key_Return)
        compare(feedback.text, "")
        compare(panel.recent.length, 1)
        keyClick(Qt.Key_PageUp)
        keyClick(Qt.Key_PageUp)
        compare(panel.categoryIndex, 0)
        compare(search.text, "")
        compare(panel.selection[1], "Café")

        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
        keyClick(Qt.Key_F6)
        tryCompare(search, "activeFocus", true)
        compare(panel.categoryIndex, 1)
        compare(panel.selection[1], "Sorriso")
        keyClick(Qt.Key_PageUp)
        compare(panel.selection[1], "Café")
        keyClick(Qt.Key_F6)
        tryCompare(panel, "visible", false)
    }

    function test_energy_session_data() {
        return test_wireless_data()
    }

    function test_session_actions_require_confirmation() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 800, height: 600 })
        verify(preview)
        const session = findChild(preview, "sessionPanel")
        let requests = []
        session.live = true
        session.availableActions = []
        session.actionRequested.connect(action => requests.push(action))
        preview.togglePanel("session")
        tryCompare(session, "opened", true)
        session.activateAction(2) // Unsupported suspend does nothing.
        compare(requests.length, 0)
        session.availableActions = ["screensaver", "lock", "suspend", "hibernate", "logout", "reboot", "poweroff"]
        for (let index = 0; index < 4; index++)
            session.activateAction(index)
        compare(requests, ["screensaver", "lock", "suspend", "hibernate"])
        for (const [index, action] of [[4, "logout"], [5, "reboot"], [6, "poweroff"]]) {
            session.activateAction(index)
            compare(session.confirming, true)
            compare(requests.length, index)
            session.finishConfirmation(false)
            compare(requests.length, index)
            session.activateAction(index)
            session.finishConfirmation(true)
            compare(requests[requests.length - 1], action)
        }
        compare(SessionCommands.command("logout"), ["/usr/bin/hyprctl", "dispatch", "hl.dsp.exit()"])
        compare(SessionCommands.command("reboot"), ["/usr/bin/systemctl", "reboot"])
        compare(SessionCommands.command("poweroff"), ["/usr/bin/systemctl", "poweroff"])
        compare(SessionCommands.command("poweroff; true"), [])
        session.close()
        tryCompare(session, "visible", false)
        session.requestedAction = "poweroff"
        preview.togglePanel("session")
        tryCompare(session, "confirming", true)
        compare(session.pendingIndex, 6)
        session.finishConfirmation(false)
        const menu = findChild(preview, "archMenu")
        menu.availableTargets = ["logout", "reboot", "poweroff"]
        menu.openEntry(7)
        compare(menu.entries.slice(4).map(entry => entry.target), ["logout", "reboot", "poweroff"])
        verify(menu.entries.slice(4).every(entry => menu.isAvailable(entry)))
    }

    function test_menu_navigation_review_data() {
        return [{ tag: "wide", width: 800, height: 600 }, { tag: "compact", width: 320, height: 220 }]
    }

    function test_central_menu_routes_and_session_capabilities() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 260 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const menu = preview.panels.archMenu
        const session = preview.panels.session
        let dispatched = []
        menu.openRequested.connect(target => dispatched.push(target))
        const entries = menu.rootEntries.reduce((all, entry) => all.concat(entry.children ?? [entry]), [])
        const available = entries.filter(entry => entry.target
            && !["cornerStyle", "animations"].includes(entry.target) && menu.isAvailable(entry))
        verify(available.length >= 20)
        for (const entry of available) {
            preview.togglePanel("archMenu")
            tryCompare(menu, "opened", true)
            const group = menu.rootEntries.findIndex(root => root.children?.some(item => item.target === entry.target))
            if (group >= 0)
                menu.openEntry(group)
            menu.openEntry(menu.entries.findIndex(item => item.target === entry.target))
            tryCompare(menu, "visible", false)
            compare(dispatched[dispatched.length - 1], entry.target)
            if (["logout", "reboot", "poweroff"].includes(entry.target)) {
                tryCompare(session, "confirming", true)
                const cancel = findChild(session.contentItem, "sessionCancel")
                const confirm = findChild(session.contentItem, "sessionConfirm")
                tryCompare(cancel, "activeFocus", true)
                compare(confirm.text, entry.title)
                keyClick(Qt.Key_Return)
                compare(session.confirming, false)
                compare(session.feedback, "")
            }
        }
        compare(dispatched, available.map(entry => entry.target))

        preview.togglePanel("archMenu")
        tryCompare(menu, "opened", true)
        menu.openEntry(2)
        const list = findChild(menu.contentItem, "archMenuList")
        list.currentIndex = 1
        keyClick(Qt.Key_Up)
        compare(list.currentIndex, 0)
        menu.close()
        tryCompare(menu, "visible", false)

        session.availableActions = ["logout", "poweroff"]
        preview.togglePanel("session")
        tryCompare(session, "opened", true)
        const logout = findChild(session.contentItem, "sessionAction4")
        const shutdown = findChild(session.contentItem, "sessionAction6")
        const disabled = findChild(session.contentItem, "sessionAction5")
        tryCompare(logout, "activeFocus", true)
        verify(!disabled.enabled)
        keyClick(Qt.Key_Down)
        tryCompare(shutdown, "activeFocus", true)
        keyClick(Qt.Key_Return)
        const cancel = findChild(session.contentItem, "sessionCancel")
        const confirm = findChild(session.contentItem, "sessionConfirm")
        tryCompare(cancel, "activeFocus", true)
        keyClick(Qt.Key_Right)
        tryCompare(confirm, "activeFocus", true)
        session.availableActions = ["logout"]
        tryCompare(cancel, "activeFocus", true)
        verify(!confirm.enabled)
        session.finishConfirmation(true)
        compare(session.feedback, "")
        tryCompare(logout, "activeFocus", true)
    }

    function test_menu_navigation_review(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const menu = findChild(preview, "archMenu")
        const list = findChild(menu.contentItem, "archMenuList")
        preview.togglePanel("archMenu")
        tryCompare(list, "activeFocus", true)
        for (const index of [1, 2, 3, 4, 5, 7]) {
            list.currentIndex = index
            keyClick(Qt.Key_Right)
            compare(menu.groupIndex, index)
            compare(list.currentIndex, 0)
            keyClick(Qt.Key_Left)
            compare(menu.groupIndex, -1)
            compare(list.currentIndex, index)
        }
        list.currentIndex = 6
        compare(menu.entries[6].target, "update")
        keyClick(Qt.Key_Right)
        tryCompare(menu, "visible", false)
        tryCompare(preview, "previewFeedback", "Terminal de atualização simulado")
        preview.togglePanel("archMenu")
        tryCompare(list, "activeFocus", true)
        compare(menu.groupIndex, -1)
        keyClick(Qt.Key_Left)
        tryCompare(menu, "visible", false)

        const session = findChild(preview, "sessionPanel")
        const first = findChild(session.contentItem, "sessionAction0")
        const shutdown = findChild(session.contentItem, "sessionAction6")
        const cancel = findChild(session.contentItem, "sessionCancel")
        const confirm = findChild(session.contentItem, "sessionConfirm")
        preview.togglePanel("session")
        tryCompare(first, "activeFocus", true)
        compare(first.background.border.width, Appearance.ShellStyle.focusStroke)
        compare(first.textPixelSize, 14)
        if (data.height >= 600) {
            const scroll = findChild(session.contentItem, "sessionScroll")
            tryVerify(() => shutdown.mapToItem(scroll, 0, shutdown.height).y <= scroll.height + 1)
        }
        keyClick(Qt.Key_Right)
        compare(session.feedback, "Simulação · Proteção de tela")
        keyClick(Qt.Key_End)
        tryCompare(shutdown, "activeFocus", true)
        keyClick(Qt.Key_Right)
        tryCompare(cancel, "activeFocus", true)
        tryVerify(() => confirm.mapToItem(session.contentItem, 0, confirm.height).y <= session.contentItem.height + 1)
        keyClick(Qt.Key_Right)
        tryCompare(confirm, "activeFocus", true)
        compare(confirm.text, "Desligar")
        compare(confirm.background.border.width, Appearance.ShellStyle.focusStroke)
        keyClick(Qt.Key_Left)
        tryCompare(cancel, "activeFocus", true)
        keyClick(Qt.Key_Left)
        tryCompare(shutdown, "activeFocus", true)
        compare(session.confirming, false)
        keyClick(Qt.Key_Left)
        tryCompare(session, "visible", false)
    }

    function test_central_menu_search_data() {
        return [{ tag: "wide-sharp", width: 800, height: 600, style: "sharp" },
            { tag: "compact-rounded", width: 320, height: 220, style: "rounded" }]
    }

    function test_central_menu_search(data) {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
            { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const previousStyle = Appearance.DesktopTheme.cornerStyle
        try {
            Appearance.DesktopTheme.cornerStyle = data.style
            const menu = preview.panels.archMenu
            const list = findChild(menu.contentItem, "archMenuList")
            const heading = findChild(menu.contentItem, "archMenuHeading")
            const search = findChild(menu.contentItem, "archMenuSearch")
            const empty = findChild(menu.contentItem, "archMenuSearchEmpty")
            preview.togglePanel("archMenu")
            tryCompare(list, "activeFocus", true)
            compare(search.visible, false)
            compare(heading.title, "MyArch")
            const headingY = heading.mapToItem(menu.contentItem, 0, 0).y
            const menuHeight = menu.height

            keyClick(Qt.Key_Down)
            const before = list.currentIndex
            keyClick(Qt.Key_A, Qt.ShiftModifier)
            tryCompare(search, "activeFocus", true)
            compare(search.text.toLowerCase(), "a")
            compare(heading.visible, false)
            for (const key of [Qt.Key_R, Qt.Key_E, Qt.Key_A])
                keyClick(key)
            tryCompare(list, "count", 1)
            compare(menu.entries[0].title, "Área de transferência")
            compare(menu.entries[0].detail, "Acionar")
            tryVerify(() => list.itemAtIndex(0) !== null)
            const result = findChild(list.itemAtIndex(0), "archMenuRow")
            tryVerify(() => result.availableHeight >= result.contentItem.implicitHeight)
            compare(search.mapToItem(menu.contentItem, 0, 0).y, headingY)
            compare(menu.height, menuHeight)
            keyClick(Qt.Key_Escape)
            tryCompare(list, "activeFocus", true)
            tryCompare(list, "currentIndex", before)
            compare(search.visible, false)

            keyClick(Qt.Key_Right)
            compare(heading.title, "Aparência")
            keyClick(Qt.Key_Z)
            search.text = "zzzx"
            tryCompare(empty, "visible", true)
            keyClick(Qt.Key_Return)
            verify(menu.opened)
            search.selectAll()
            keyClick(Qt.Key_Backspace)
            tryCompare(search, "visible", false)
            tryCompare(list, "activeFocus", true)
            compare(heading.title, "Aparência")

            keyClick(Qt.Key_I)
            tryCompare(search, "activeFocus", true)
            search.text = "instalar editores"
            tryVerify(() => menu.entries[list.currentIndex]?.title === "Editores de texto")
            keyClick(Qt.Key_Down)
            verify(list.currentIndex > 0)
            keyClick(Qt.Key_Up)
            tryCompare(list, "currentIndex", 0)
            keyClick(Qt.Key_Return)
            tryCompare(search, "visible", false)
            compare(heading.title, "Editores de texto")
            keyClick(Qt.Key_Left)
            compare(heading.title, "Instalar")

            keyClick(Qt.Key_F)
            tryCompare(search, "activeFocus", true)
            search.text = "firefox"
            tryCompare(list, "count", 2)
            const installerResult = menu.entries.findIndex(entry => entry.packageTarget === "extra/firefox")
            tryVerify(() => list.itemAtIndex(installerResult) !== null)
            mouseClick(findChild(list.itemAtIndex(installerResult), "archMenuRow"))
            tryCompare(menu, "visible", false)
            tryCompare(preview, "previewFeedback", "Terminal de instalação: extra/firefox")
            verify(!preview.panels.packages.visible)
            preview.togglePanel("archMenu")
            tryCompare(menu, "opened", true)
            compare(search.visible, false)
            compare(search.text, "")

            menu.defaultApps = ({})
            let loads = 0
            menu.defaultAppsRequested.connect(() => ++loads)
            keyClick(Qt.Key_N)
            search.text = "navegador"
            tryVerify(() => menu.entries[list.currentIndex]?.defaultAppRole === "browser")
            keyClick(Qt.Key_Return)
            tryCompare(heading, "title", "Navegador")
            compare(loads, 1)
        } finally {
            Appearance.DesktopTheme.cornerStyle = previousStyle
        }
    }

    function test_default_apps_menu_data() {
        return [{ tag: "wide", width: 800, height: 600, style: "sharp" },
            { tag: "compact", width: 320, height: 220, style: "rounded" }]
    }

    function test_default_apps_menu(data) {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        Appearance.DesktopTheme.cornerStyle = data.style
        const menu = preview.panels.archMenu
        const list = findChild(menu.contentItem, "archMenuList")
        preview.togglePanel("archMenu")
        tryCompare(list, "activeFocus", true)
        list.currentIndex = menu.entries.findIndex(entry => entry.title === "Configuração")
        keyClick(Qt.Key_Right)
        list.currentIndex = menu.entries.findIndex(entry => entry.title === "Aplicativos padrão")
        keyClick(Qt.Key_Right)
        compare(menu.currentGroup.title, "Aplicativos padrão")
        compare(menu.entries.map(entry => entry.defaultAppRole), ["browser", "editor", "files", "music", "terminal"])
        keyClick(Qt.Key_Right)
        compare(menu.currentGroup.title, "Navegador")
        tryVerify(() => menu.entries[list.currentIndex]?.applied === true)
        const firefox = findChild(list.currentItem, "archMenuRow")
        verify(firefox.selected && firefox.outlineFocused)
        keyClick(Qt.Key_Down)
        const chromium = findChild(list.currentItem, "archMenuRow")
        verify(!chromium.selected && chromium.outlineFocused)
        compare(preview.sampleDefaultApps.browser.selected, "firefox.desktop")
        keyClick(Qt.Key_Return)
        tryCompare(preview.sampleDefaultApps.browser, "selected", "chromium.desktop")
        tryVerify(() => menu.entries[list.currentIndex]?.applied === true)
        keyClick(Qt.Key_Escape)
        compare(menu.currentGroup.title, "Aplicativos padrão")
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Right)
        compare(menu.currentGroup.title, "Editor de texto")
        keyClick(Qt.Key_End)
        const editor = findChild(list.currentItem, "archMenuRow")
        mouseClick(editor)
        compare(preview.sampleDefaultApps.editor.selected, "codium.desktop")
    }

    function test_curated_install_menu_data() {
        const sizes = [{ tag: "sharp", width: 800, height: 600, radius: 0 },
            { tag: "compact-rounded", width: 320, height: 220, radius: 12 }]
        const browsers = { group: "Navegadores", pointerEntry: "Firefox",
            rows: [["Chromium", "packages", "extra/chromium"], ["Firefox", "packages", "extra/firefox"],
                ["Brave", "aur", "aur/brave-bin"], ["Google Chrome", "aur", "aur/google-chrome"],
                ["Helium", "aur", "aur/helium-browser-bin"]] }
        const editors = { group: "Editores de texto", pointerEntry: "Zed",
            rows: [["Visual Studio Code", "aur", "aur/visual-studio-code-bin"], ["VSCodium", "aur", "aur/vscodium-bin"],
                ["Neovim", "packages", "extra/neovim"], ["Zed", "packages", "extra/zed"],
                ["Code - OSS", "packages", "extra/code"], ["Helix", "packages", "extra/helix"]] }
        const cases = []
        for (const size of sizes) {
            cases.push(Object.assign({}, size, browsers, { tag: "browsers-" + size.tag }))
            cases.push(Object.assign({}, size, editors, { tag: "editors-" + size.tag }))
        }
        return cases
    }

    function test_curated_install_menu(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        Appearance.DesktopTheme.cornerStyle = data.radius ? "rounded" : "sharp"
        const menu = preview.panels.archMenu
        const list = findChild(menu.contentItem, "archMenuList")
        const heading = findChild(menu.contentItem, "archMenuHeading")
        function openGroup() {
            preview.togglePanel("archMenu")
            tryCompare(list, "activeFocus", true)
            list.currentIndex = menu.entries.findIndex(entry => entry.title === "Instalar")
            keyClick(Qt.Key_Right)
            compare(heading.title, "Instalar")
            list.currentIndex = menu.entries.findIndex(entry => entry.title === data.group)
            const groupIndex = list.currentIndex
            keyClick(Qt.Key_Right)
            compare(heading.title, data.group)
            return groupIndex
        }

        const groupIndex = openGroup()
        compare(menu.entries.map(entry => [entry.title, entry.target, entry.packageTarget]), data.rows)
        compare(menu.background.radius, data.radius)
        keyClick(Qt.Key_End)
        tryCompare(list, "currentIndex", data.rows.length - 1)
        const last = findChild(list.currentItem, "archMenuRow")
        compare(last.trailing, data.rows[data.rows.length - 1][1] === "aur" ? "AUR" : "Oficial")
        tryVerify(() => last.mapToItem(list, 0, last.height).y <= list.height + 1)
        keyClick(Qt.Key_Escape)
        compare(heading.title, "Instalar")
        compare(list.currentIndex, groupIndex)
        keyClick(Qt.Key_Left)
        compare(heading.title, "MyArch")
        compare(list.currentIndex, 4)
        keyClick(Qt.Key_Escape)
        tryCompare(menu, "visible", false)

        for (let index = 0; index < data.rows.length; ++index) {
            const [name, , target] = data.rows[index]
            openGroup()
            list.currentIndex = index
            if (name === data.pointerEntry) {
                tryVerify(() => list.currentItem !== null)
                const row = findChild(list.currentItem, "archMenuRow")
                mouseClick(row)
            } else {
                keyClick(Qt.Key_Return)
            }
            tryCompare(menu, "visible", false)
            tryCompare(preview, "previewFeedback", "Terminal de instalação: " + target)
            verify(!preview.panels.packages.visible)
            verify(!preview.panels.aur.visible)
        }

        keyClick(Qt.Key_F9)
        const aur = preview.panels.aur
        const search = findChild(aur.contentItem, "packageSearch")
        tryCompare(search, "activeFocus", true)
        compare(search.readOnly, false)
        compare(search.text, "")
        verify(aur.results.some(entry => entry.name === "fastfetch-git"))
    }

    function test_energy_session(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const energy = findChild(preview, "energyPanel")
        const session = findChild(preview, "sessionPanel")
        const launcher = findChild(preview, "straightBarLauncher")
        const profile = findChild(energy.contentItem, "powerProfile-balanced")
        const performance = findChild(energy.contentItem, "powerProfile-performance")
        const limit = findChild(energy.contentItem, "powerThreshold")
        const reading = findChild(energy.contentItem, "powerPercentage")
        const more = findChild(energy.contentItem, "powerMore")
        const extra = findChild(energy, "powerExtraMenu")
        const desktop = findChild(extra.contentItem, "powerDesktopExample")
        const first = findChild(session.contentItem, "sessionAction0")
        const lock = findChild(session.contentItem, "sessionAction1")
        const shutdown = findChild(session.contentItem, "sessionAction6")
        const cancel = findChild(session.contentItem, "sessionCancel")
        const confirm = findChild(session.contentItem, "sessionConfirm")
        const feedback = findChild(session.contentItem, "sessionFeedback")

        keyClick(Qt.Key_F2)
        tryCompare(launcher, "opened", true)
        keyClick(Qt.Key_F4)
        tryCompare(launcher, "visible", false)
        tryCompare(energy, "opened", true)
        tryCompare(profile, "activeFocus", true)
        compare(reading.text, "72%")
        verify(energy.height <= data.height - 16)
        keyClick(Qt.Key_Right)
        tryCompare(performance, "activeFocus", true)
        keyClick(Qt.Key_Return)
        compare(preview.samplePower.profile, "performance")
        limit.forceActiveFocus()
        tryCompare(limit, "activeFocus", true)
        keyClick(Qt.Key_Right)
        compare(limit.value, 81)
        tryVerify(() => preview.samplePower.end === 81)
        mouseClick(more)
        tryCompare(extra, "opened", true)
        desktop.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(extra, "opened", false)
        compare(reading.text, "Alimentação CA")
        compare(limit.visible, false)
        mouseClick(more)
        tryCompare(extra, "opened", true)
        desktop.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(extra, "opened", false)
        compare(reading.text, "72%")
        compare(limit.visible, true)
        compare(limit.value, 81)

        keyClick(Qt.Key_F5)
        tryCompare(energy, "visible", false)
        tryCompare(first, "activeFocus", true)
        verify(session.height <= data.height - 16)
        keyClick(Qt.Key_Down)
        tryCompare(lock, "activeFocus", true)
        keyClick(Qt.Key_Return)
        compare(feedback.text, "Simulação · Bloquear")
        keyClick(Qt.Key_End)
        tryCompare(shutdown, "activeFocus", true)
        if (data.width === 320) {
            const scroll = findChild(session.contentItem, "sessionScroll")
            tryVerify(() => scroll.contentItem.contentY > 0)
        }
        keyClick(Qt.Key_Return)
        tryCompare(cancel, "activeFocus", true)
        compare(findChild(session.contentItem, "sessionPrompt").text, "Desligar o computador?")
        compare(feedback.text, "Simulação · Bloquear")
        keyClick(Qt.Key_Escape)
        tryCompare(shutdown, "activeFocus", true)
        compare(session.confirming, false)
        keyClick(Qt.Key_Return)
        tryCompare(cancel, "activeFocus", true)
        keyClick(Qt.Key_Tab)
        tryCompare(confirm, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(shutdown, "activeFocus", true)
        compare(feedback.text, "Simulação · Desligar")
        keyClick(Qt.Key_Escape)
        tryCompare(session, "visible", false)
    }

    function test_clipboard_live_selection_and_clear_confirmation() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 230 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = preview.panels.clipboard
        panel.live = true
        const first = { id: "first", title: "Primeiro", detail: "Texto", text: "Exemplo" }
        const second = { id: "second", title: "Área", detail: "Texto", text: "Segundo" }
        panel.replaceEntries([first, second])
        let clears = 0
        panel.clearRequested.connect(() => clears++)
        preview.togglePanel("clipboard")
        const search = findChild(panel.contentItem, "clipboardSearch")
        tryCompare(search, "activeFocus", true)
        keyClick(Qt.Key_Down)
        compare(panel.selectedEntry.id, "second")
        panel.replaceEntries([{ id: "new", title: "Novo", text: "Entrada" }, first, second])
        compare(panel.selectedEntry.id, "second")
        const list = findChild(panel.contentItem, "clipboardHistory")
        tryVerify(() => list.itemAtIndex(0) !== null)
        const unlabelled = list.itemAtIndex(0)
        verify(unlabelled.glyph !== "")
        compare(unlabelled.Accessible.description, "")
        search.text = "area"
        compare(panel.filteredEntries.map(entry => entry.id), ["second"])
        keyClick(Qt.Key_Delete, Qt.ShiftModifier)
        tryCompare(panel, "confirmClear", true)
        const keep = findChild(panel.contentItem, "clipboardKeepHistory")
        const confirm = findChild(panel.contentItem, "clipboardConfirmClear")
        tryCompare(keep, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        tryCompare(search, "activeFocus", true)
        compare(clears, 0)
        keyClick(Qt.Key_Delete, Qt.ShiftModifier)
        tryCompare(keep, "activeFocus", true)
        keyClick(Qt.Key_Right)
        tryCompare(confirm, "activeFocus", true)
        keyClick(Qt.Key_Return)
        compare(clears, 1)
    }

    function test_clipboard(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        tryCompare(findChild(preview, "topBar"), "width", data.width)

        const clipboard = findChild(preview, "clipboardPanel")
        const search = findChild(clipboard.contentItem, "clipboardSearch")
        const details = findChild(clipboard.contentItem, "clipboardPreview")
        const image = findChild(clipboard.contentItem, "clipboardImage")
        const content = findChild(clipboard.contentItem, "clipboardPreviewText")
        const feedback = findChild(clipboard.contentItem, "clipboardFeedback")
        const empty = findChild(clipboard.contentItem, "clipboardEmpty")
        const remove = findChild(clipboard.contentItem, "clipboardRemove")
        const copy = findChild(clipboard.contentItem, "clipboardCopy")
        keyClick(Qt.Key_F3)
        tryCompare(clipboard, "opened", true)
        tryCompare(search, "activeFocus", true)
        compare(clipboard.width, Math.min(768, data.width - 16))
        compare(clipboard.height, Math.min(500, data.height - 16))
        if (data.width > 320)
            tryVerify(() => findChild(clipboard.contentItem, "clipboardHistory").height >= 350)
        fuzzyCompare(clipboard.x + clipboard.width / 2, data.width / 2, 1)
        fuzzyCompare(clipboard.y + clipboard.height / 2, data.height / 2, 1)
        compare(clipboard.filteredEntries.length, 4)
        compare(clipboard.selectedEntry.title, "Imagem")
        tryVerify(() => copy.mapToItem(clipboard.contentItem, copy.width, 0).x <= clipboard.availableWidth + 1)
        tryCompare(image, "status", Image.Ready)
        compare(details.visible, data.width > 320)

        keyClick(Qt.Key_Down)
        compare(clipboard.selectedEntry.title, "Ajustes do Hyprland")
        if (data.width === 320) {
            const history = findChild(clipboard.contentItem, "clipboardHistory")
            keyClick(Qt.Key_Down)
            keyClick(Qt.Key_Down)
            compare(clipboard.selectedEntry.title, "MyArchLinux")
            tryVerify(() => history.contentY > 0)
            keyClick(Qt.Key_Up)
            keyClick(Qt.Key_Up)
            compare(clipboard.selectedEntry.title, "Ajustes do Hyprland")
        }
        keyClick(Qt.Key_Return)
        compare(feedback.text, "Cópia simulada")
        compare(content.text, "decoration {\n    rounding = 0\n}")

        search.text = "EXAMPLE.org"
        tryVerify(() => clipboard.filteredEntries.length === 1)
        compare(clipboard.selectedEntry.detail, "Link")
        if (data.width === 320) {
            const toggle = findChild(clipboard.contentItem, "clipboardTogglePreview")
            keyClick(Qt.Key_Tab)
            tryCompare(toggle, "activeFocus", true)
            keyClick(Qt.Key_Space)
            compare(details.visible, true)
            compare(toggle.text, "Voltar")
            keyClick(Qt.Key_Space)
            compare(details.visible, false)
        }
        compare(content.text, "https://example.org/myarch")
        remove.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(search, "activeFocus", true)
        compare(clipboard.entries.length, 3)
        tryCompare(empty, "visible", true)
        compare(empty.text, "Nenhum resultado")
        compare(copy.enabled, false)
        compare(remove.enabled, false)
        const clear = findChild(clipboard.contentItem, "clipboardClear")
        const keep = findChild(clipboard.contentItem, "clipboardKeepHistory")
        const confirm = findChild(clipboard.contentItem, "clipboardConfirmClear")
        verify(clear.visible && clear.enabled)
        keyClick(Qt.Key_Delete, Qt.ShiftModifier)
        tryCompare(keep, "activeFocus", true)
        compare(clipboard.entries.length, 3)
        keyClick(Qt.Key_Escape)
        tryCompare(search, "activeFocus", true)
        compare(clipboard.entries.length, 3)

        keyClick(Qt.Key_F2)
        tryCompare(clipboard, "visible", false)
        const launcher = findChild(preview, "straightBarLauncher")
        tryCompare(launcher, "opened", true)
        keyClick(Qt.Key_F3)
        tryCompare(launcher, "visible", false)
        tryCompare(clipboard, "opened", true)
        compare(search.text, "")
        compare(clipboard.filteredEntries.length, 3)
        mouseClick(clear)
        tryCompare(keep, "activeFocus", true)
        keyClick(Qt.Key_Right)
        tryCompare(confirm, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(search, "activeFocus", true)
        compare(clipboard.entries.length, 0)
        compare(empty.text, "Histórico vazio")
        verify(!clear.enabled)
        keyClick(Qt.Key_Escape)
        tryCompare(clipboard, "visible", false)
    }

    function test_level_osd_data() {
        return test_wireless_data()
    }

    function test_level_osd(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        tryCompare(bar, "width", data.width)
        const source = findChild(bar, "volume")
        const volume = findChild(preview, "volumePanel")
        const osd = findChild(preview, "levelOsd")
        source.forceActiveFocus()
        compare(osd.visible, false)

        keyClick(Qt.Key_Up, Qt.AltModifier)
        tryCompare(osd, "visible", true)
        compare(osd.reading, "73%")
        const track = findChild(osd, "levelOsdTrack")
        const fill = findChild(osd, "levelOsdFill")
        const handle = findChild(osd, "levelOsdHandle")
        verify(track && fill && handle)
        compare(track.height, 6)
        compare(track.radius, 0)
        compare(fill.radius, 0)
        compare(handle.width, 12)
        compare(handle.height, 12)
        compare(handle.radius, 0)
        compare(handle.border.width, 2)
        compare(String(handle.color), String(Appearance.DesktopTheme.colors.frame))
        compare(String(handle.border.color), String(Appearance.DesktopTheme.colors.accent))
        fuzzyCompare(fill.width / track.width, 0.73, 0.001)
        compare(volume.fixtureOutputLevel, 73)
        compare(source.activeFocus, true)
        fuzzyCompare(osd.x + osd.width / 2, data.width / 2, 1)
        verify(osd.x >= 12 && osd.x + osd.width <= data.width - 12)
        verify(osd.y + osd.height < data.height)

        keyClick(Qt.Key_M, Qt.AltModifier)
        tryCompare(osd, "reading", "Mudo")
        compare(String(handle.border.color), String(Appearance.DesktopTheme.colors.muted))
        compare(volume.fixtureOutputLevel, 73)
        compare(volume.fixtureMuted, true)
        tryCompare(source, "text", "\ue04f")
        verify(source.activeFocus)
        keyClick(Qt.Key_Down, Qt.AltModifier)
        tryCompare(osd, "reading", "68%")
        compare(volume.fixtureMuted, false)
        tryCompare(source, "text", "\ue050")

        compare(osd.displayDuration, 1100)
        compare(osd.messageDuration, 1600)
        osd.displayDuration = 700
        keyClick(Qt.Key_Up, Qt.AltModifier | Qt.ShiftModifier)
        tryCompare(osd, "showingBrightness", true)
        compare(osd.reading, "63%")
        wait(400)
        keyClick(Qt.Key_Down, Qt.AltModifier | Qt.ShiftModifier)
        tryCompare(osd, "reading", "58%")
        wait(400)
        verify(osd.visible)
        tryCompare(osd, "visible", false)
        compare(source.activeFocus, true)

        osd.showBrightness(130)
        compare(osd.reading, "100%")
        tryVerify(() => Math.abs(handle.x + handle.width - track.width) <= 0.1)
        osd.showBrightness(50)
        tryCompare(osd, "displayedPercentage", 50)
        fuzzyCompare(handle.x, (track.width - handle.width) / 2, 0.1)
        fuzzyCompare(fill.width, track.width / 2, 0.1)
        const originalTheme = Appearance.DesktopTheme.current
        Appearance.DesktopTheme.current = originalTheme === "lula-dark" ? "oraculo-dark" : "lula-dark"
        compare(String(handle.color), String(Appearance.DesktopTheme.colors.frame))
        compare(String(handle.border.color), String(Appearance.DesktopTheme.colors.accent))
        compare(String(track.color), String(Appearance.DesktopTheme.colors.border))
        Appearance.DesktopTheme.current = originalTheme
        osd.showBrightnessError("write-failed")
        const osdText = findChild(osd, "levelOsdReading")
        const osdTrack = findChild(osd, "levelOsdTrackArea")
        tryCompare(osdText, "text", "Não foi possível ajustar o brilho")
        verify(!osdTrack.visible)
        tryVerify(() => osdText.lineCount > 1 && osdText.contentHeight <= osd.height - 18)
        wait(750)
        verify(osd.visible)
        verify(source.activeFocus)
        osd.showVolume(-20, false)
        compare(osd.reading, "0%")
        compare(osd.unavailable, false)
        compare(handle.x, 0)
        osd.showVolume(0, false)
        wait(400)
        verify(osd.visible)
        osd.showVolume(0, false)
        wait(400)
        verify(osd.visible)
        tryCompare(osd, "visible", false)
    }

    function test_level_osd_motion_follows_latest_reading() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        const osd = findChild(preview, "levelOsd")
        const previous = Appearance.ShellStyle.animationsEnabled
        try {
            Appearance.ShellStyle.animationsEnabled = true
            osd.showVolume(30, false)
            compare(osd.displayedPercentage, 30)
            osd.showVolume(50, false)
            compare(osd.reading, "50%")
            verify(osd.displayedPercentage < 50)
            osd.showVolume(25, false)
            compare(osd.reading, "25%")
            tryCompare(osd, "displayedPercentage", 25)
            osd.showBrightness(80)
            compare(osd.displayedPercentage, 80)
            osd.showBrightness(90)
            Appearance.ShellStyle.animationsEnabled = false
            compare(osd.displayedPercentage, 90)
            osd.showBrightness(70)
            compare(osd.displayedPercentage, 70)
        } finally {
            Appearance.ShellStyle.animationsEnabled = previous
        }
    }

    function test_calendar_data() {
        return test_wireless_data()
    }

    function test_notifications_data() {
        return test_wireless_data()
    }

    function test_notifications(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const bar = findChild(preview, "topBar")
        tryCompare(bar, "width", data.width)
        const bell = findChild(bar, "notifications")
        const panel = findChild(preview, "notificationsPanel")
        const quiet = findChild(panel.contentItem, "notificationsQuiet")
        const history = findChild(panel.contentItem, "notificationsHistory")
        const archiveAll = findChild(panel.contentItem, "notificationsArchiveAll")
        const viewport = findChild(panel.contentItem, "notificationsScroll").contentItem
        const entry = id => findChild(panel.contentItem, "notificationEntry-" + id)

        bell.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(panel, "opened", true)
        grabImage(preview.contentItem)
        verify(panel.x >= 8 && panel.x + panel.width <= data.width - 8)
        verify(panel.y > bar.height && panel.y + panel.height <= data.height - 8)
        compare(panel.recentEntries.length, 5)
        verify(findChild(panel.contentItem, "notificationAvatar-wifi"))
        verify(findChild(panel.contentItem, "notificationProgress-download").visible)
        tryVerify(() => entry("wifi").activeFocus)
        keyClick(Qt.Key_Tab)
        tryVerify(() => entry("bluetooth").activeFocus)
        keyClick(Qt.Key_Tab)
        tryVerify(() => entry("update").activeFocus)
        keyClick(Qt.Key_1)
        tryCompare(findChild(panel.contentItem, "notificationsFeedback"), "text", "Atualização marcada na prévia.")
        const action = findChild(panel.contentItem, "notificationAction-update-0")
        verify(!action.visible)
        keyClick(Qt.Key_Space)
        tryCompare(action, "visible", true)
        keyClick(Qt.Key_Tab)
        tryCompare(action, "activeFocus", true)
        if (data.height === 220) {
            grabImage(preview.contentItem)
            tryVerify(() => {
                const position = action.mapToItem(viewport, 0, 0).y
                return viewport.contentY > 0 && position >= -1 && position + action.height <= viewport.height + 1
            })
        }
        keyClick(Qt.Key_Space)
        tryCompare(findChild(panel.contentItem, "notificationsFeedback"), "text", "Atualização marcada na prévia.")
        keyClick(Qt.Key_Tab)
        tryCompare(findChild(panel.contentItem, "notificationArchive-update"), "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(panel, "selectedEntryId", "")
        compare(panel.recentEntries.length, 4)
        tryVerify(() => entry("download").activeFocus)

        quiet.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(panel.doNotDisturb, true)
        compare(bell.text, "\ue7f6")
        compare(findChild(preview, "doNotDisturbIndicator").visible, true)
        compare(panel.recentEntries.length, 4)
        history.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(panel.showingHistory, true)
        compare(panel.displayedEntries.map(item => item.id), ["update"])
        verify(!archiveAll.visible)
        entry("update").forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(panel.selectedEntryId, "update")
        verify(!findChild(panel.contentItem, "notificationAction-update-0").visible)
        history.forceActiveFocus()
        keyClick(Qt.Key_Space)
        verify(!panel.showingHistory)

        archiveAll.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(findChild(panel.contentItem, "notificationsEmpty"), "visible", true)
        compare(panel.recentEntries.length, 0)
        tryCompare(history, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(panel.displayedEntries.map(item => item.id), ["wifi", "bluetooth", "update", "download", "calendar"])
        const clearHistory = findChild(panel.contentItem, "notificationsClearHistory")
        verify(clearHistory.visible)
        clearHistory.forceActiveFocus()
        keyClick(Qt.Key_Space)
        const keepHistory = findChild(panel.contentItem, "notificationsKeepHistory")
        const confirmClear = findChild(panel.contentItem, "notificationsConfirmClearHistory")
        tryCompare(keepHistory, "activeFocus", true)
        compare(panel.displayedEntries.length, 5)
        keyClick(Qt.Key_Escape)
        tryCompare(clearHistory, "activeFocus", true)
        verify(panel.visible)
        keyClick(Qt.Key_Space)
        tryCompare(keepHistory, "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(clearHistory, "activeFocus", true)
        compare(panel.displayedEntries.length, 5)
        keyClick(Qt.Key_Space)
        tryCompare(keepHistory, "activeFocus", true)
        keyClick(Qt.Key_Right)
        tryCompare(confirmClear, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(panel.displayedEntries.length, 0)
        compare(panel.recentEntries.length, 0)
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
        tryCompare(bell, "activeFocus", true)

        mouseClick(bell)
        tryCompare(panel, "opened", true)
        verify(panel.doNotDisturb && !panel.showingHistory)
        mouseClick(findChild(bar, "dateTime"))
        tryCompare(panel, "visible", false)
        tryCompare(findChild(preview, "calendarPanel"), "opened", true)
    }

    function test_notification_history_confirmation_dispatches_once() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = preview.panels.notifications
        const backend = Qt.createQmlObject(`
            import QtQuick
            QtObject {
                property var recentEntries: []
                property var historyEntries: []
                property int calls: 0
                function clearHistory() {
                    calls++
                    historyEntries = []
                }
            }
        `, preview)
        backend.historyEntries = [panel.sampleEntries[0]]
        backend.recentEntries = [panel.sampleEntries[1]]
        panel.notificationSource = backend
        panel.requestHistory = true
        preview.togglePanel("notifications")
        tryCompare(panel, "opened", true)
        const clearHistory = findChild(panel.contentItem, "notificationsClearHistory")
        mouseClick(clearHistory)
        const keepHistory = findChild(panel.contentItem, "notificationsKeepHistory")
        tryCompare(keepHistory, "activeFocus", true)
        compare(backend.calls, 0)
        compare(backend.historyEntries.length, 1)
        const confirm = findChild(panel.contentItem, "notificationsConfirmClearHistory")
        mouseClick(confirm)
        compare(backend.calls, 1)
        compare(backend.historyEntries.length, 0)
        compare(backend.recentEntries.length, 1)
        tryCompare(findChild(panel.contentItem, "notificationsHistory"), "activeFocus", true)
        verify(!confirm.visible)
        keyClick(Qt.Key_Escape)
        tryCompare(panel, "visible", false)
    }

    function test_notification_focus_survives_insertion() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 240 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const panel = preview.panels.notifications
        const source = Qt.createQmlObject(
            "import QtQuick; QtObject { property var recentEntries: []; property bool quiet: false }", test)
        source.recentEntries = panel.sampleEntries
        panel.notificationSource = source
        panel.open()
        tryCompare(panel, "opened", true)
        const first = findChild(panel.contentItem, "notificationEntry-wifi")
        tryCompare(first, "activeFocus", true)
        keyClick(Qt.Key_Down)
        const bluetooth = findChild(panel.contentItem, "notificationEntry-bluetooth")
        tryCompare(bluetooth, "activeFocus", true)
        keyClick(Qt.Key_Return)
        compare(panel.selectedEntryId, "bluetooth")
        source.recentEntries = [{ id: "new", title: "Nova notificação", message: "Exemplo" }].concat(source.recentEntries)
        tryVerify(() => findChild(panel.contentItem, "notificationEntry-new") !== null)
        compare(findChild(panel.contentItem, "notificationEntry-bluetooth"), bluetooth)
        verify(bluetooth.activeFocus)
        compare(panel.selectedEntryId, "bluetooth")
        keyClick(Qt.Key_Down)
        tryCompare(findChild(panel.contentItem, "notificationEntry-update"), "activeFocus", true)
    }

    function test_notifications_history_requested() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test)
        verify(preview)
        const panel = findChild(preview, "notificationsPanel")
        panel.requestHistory = true
        panel.open()
        tryCompare(panel, "opened", true)
        compare(panel.showingHistory, true)
        panel.close()
        tryCompare(panel, "opened", false)
        panel.open()
        tryCompare(panel, "opened", true)
        compare(panel.showingHistory, false)
    }

    function test_calendar(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        tryCompare(bar, "width", data.width)
        const clock = findChild(bar, "dateTime")
        const calendar = findChild(preview, "calendarPanel")
        const time = findChild(bar, "clockTime")
        const month = findChild(calendar.contentItem, "calendarMonth")
        const format = findChild(calendar.contentItem, "calendarFormat")
        const viewport = findChild(calendar.contentItem, "calendarScroll").contentItem

        clock.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(calendar, "opened", true)
        grabImage(preview.contentItem)
        fuzzyCompare(calendar.x + calendar.width / 2, data.width / 2, 1)
        verify(calendar.y > bar.height && calendar.y + calendar.height <= data.height - 8)
        compare(calendar.selectedDate.getDate(), 3)
        compare(calendar.weekCount, 5)
        compare(month.text, "Dezembro 2026")
        compare(time.text, "23:27")
        const focusedDay = () => findChild(calendar.contentItem, "calendarDay" + calendar.selectedIndex)
        tryVerify(() => focusedDay().activeFocus)
        compare(focusedDay().background.color, Appearance.DesktopTheme.colors.selected)
        verify(findChild(focusedDay(), "calendarTodayMark").visible)
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        tryCompare(findChild(calendar.contentItem, "calendarNext"), "activeFocus", true)
        keyClick(Qt.Key_Tab)
        tryVerify(() => focusedDay().activeFocus)
        keyClick(Qt.Key_Tab)
        tryCompare(findChild(calendar.contentItem, "calendarToday"), "activeFocus", true)
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        tryVerify(() => focusedDay().activeFocus)

        keyClick(Qt.Key_Down)
        compare(calendar.selectedDate.getDate(), 10)
        keyClick(Qt.Key_Right)
        compare(calendar.selectedDate.getDate(), 11)
        tryVerify(() => focusedDay().activeFocus)
        if (data.height === 220) {
            keyClick(Qt.Key_Down)
            const position = focusedDay().mapToItem(viewport, 0, 0).y
            verify(viewport.contentY > 0 && position >= -1 && position + focusedDay().height <= viewport.height + 1)
            keyClick(Qt.Key_Up)
            compare(calendar.selectedDate.getDate(), 11)
        }
        keyClick(Qt.Key_PageUp)
        compare(month.text, "Novembro 2026")
        for (let step = 0; step < 4; step++)
            keyClick(Qt.Key_Right)
        compare(calendar.selectedDate.getDate(), 15)
        compare(findChild(calendar.contentItem, "calendarEvent").text, "Proclamação da República")
        keyClick(Qt.Key_Home)
        compare(calendar.selectedDate.getDate(), 3)
        compare(month.text, "Dezembro 2026")
        compare(calendar.selectedEvent, "")

        format.forceActiveFocus()
        compare(format.text, "24 h")
        keyClick(Qt.Key_Space)
        compare(time.text, "11:27 PM")
        compare(format.text, "12 h")
        keyClick(Qt.Key_Space)
        compare(time.text, "23:27")
        keyClick(Qt.Key_T)
        compare(time.text, "11:27 PM")
        compare(format.text, "12 h")
        keyClick(Qt.Key_T)
        compare(time.text, "23:27")
        keyClick(Qt.Key_Escape)
        tryCompare(calendar, "visible", false)
        tryCompare(clock, "activeFocus", true)

        bar.clockDate = new Date(2028, 0, 31, 9, 5)
        mouseClick(clock)
        tryCompare(calendar, "opened", true)
        compare(calendar.selectedDate.getDate(), 31)
        keyClick(Qt.Key_PageDown)
        compare(month.text, "Fevereiro 2028")
        compare(calendar.selectedDate.getDate(), 29)
        keyClick(Qt.Key_PageDown)
        compare(month.text, "Março 2028")
        compare(calendar.selectedDate.getDate(), 31)
        tryVerify(() => {
            const day = focusedDay()
            const position = day.mapToItem(viewport, 0, 0).y
            return day.activeFocus && position >= -1 && position + day.height <= viewport.height + 1
        })
        keyClick(Qt.Key_PageUp)
        compare(month.text, "Fevereiro 2028")
        compare(calendar.selectedDate.getDate(), 29)
        keyClick(Qt.Key_Right)
        compare(month.text, "Março 2028")
        compare(calendar.selectedDate.getDate(), 1)
        keyClick(Qt.Key_Left)
        compare(calendar.selectedDate.getDate(), 29)
        tryVerify(() => focusedDay().activeFocus)
        keyClick(Qt.Key_PageDown)
        compare(calendar.selectedDate.getDate(), 29)

        keyClick(Qt.Key_Escape)
        tryCompare(calendar, "visible", false)
        bar.clockDate = new Date(2026, 0, 31, 9, 5)
        mouseClick(clock)
        tryCompare(calendar, "opened", true)
        const next = findChild(calendar.contentItem, "calendarNext")
        next.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(month.text, "Fevereiro 2026")
        compare(calendar.selectedDate.getDate(), 28)
        keyClick(Qt.Key_Return)
        compare(month.text, "Março 2026")
        compare(calendar.selectedDate.getDate(), 31)
        verify(next.activeFocus)
        const chosen = findChild(calendar.contentItem, "calendarDay" + (calendar.firstWeekday + 14))
        chosen.forceActiveFocus()
        tryVerify(() => {
            const position = chosen.mapToItem(viewport, 0, 0).y
            return position >= -1 && position + chosen.height <= viewport.height + 1
        })
        mouseClick(chosen)
        compare(calendar.selectedDate.getDate(), 15)
        keyClick(Qt.Key_PageUp)
        compare(calendar.selectedDate.getDate(), 15)
        keyClick(Qt.Key_Home)
        compare(calendar.selectedDate.getDate(), 31)
        compare(month.text, "Janeiro 2026")

        keyClick(Qt.Key_Escape)
        tryCompare(calendar, "visible", false)
        bar.clockDate = new Date(2026, 1, 1, 9, 5)
        mouseClick(clock)
        tryCompare(calendar, "opened", true)
        compare(calendar.weekCount, 4)
        compare(findChild(calendar.contentItem, "calendarDay28"), null)
        keyClick(Qt.Key_PageDown)
        compare(month.text, "Março 2026")
        compare(calendar.weekCount, 5)
        tryVerify(() => focusedDay().activeFocus)
        for (let step = 0; step < 5; step++)
            keyClick(Qt.Key_PageDown)
        compare(month.text, "Agosto 2026")
        compare(calendar.weekCount, 6)
        verify(findChild(calendar.contentItem, "calendarDay41"))

        mouseClick(findChild(bar, "wifi"))
        tryCompare(calendar, "visible", false)
        tryCompare(findChild(preview, "wifiPanel"), "opened", true)
    }

    function test_agent_data() {
        return test_wireless_data()
    }

    function test_agent(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        tryCompare(findChild(preview, "topBar"), "width", data.width)
        grabImage(preview.contentItem)

        const statusItems = findChild(preview, "statusItems")
        const aiIcon = statusItems.children.find(item => item.objectName === "ai")
        const wifiIcon = statusItems.children.find(item => item.objectName === "wifi")
        const agent = findChild(preview, "agentPanel")
        const wifi = findChild(preview, "wifiPanel")

        mouseClick(aiIcon)
        tryCompare(agent, "opened", true)
        tryVerify(() => agent.x >= 8 && agent.x + agent.width <= data.width - 8)
        verify(agent.y > 26 && agent.y + agent.height <= data.height - 8)

        const agentStatus = findChild(agent.contentItem, "agentStatus")
        const subscription = findChild(agent.contentItem, "subscriptionStatus")
        const example = findChild(agent.contentItem, "agentExample")
        const scroll = findChild(agent.contentItem, "agentScroll")
        const usage = findChild(agent.contentItem, "agentUsage")
        const start = findChild(agent.contentItem, "agentStartCodex")
        const edit = findChild(agent.contentItem, "agentEditInstructions")
        const feedback = findChild(agent.contentItem, "agentActionFeedback")
        compare(agentStatus.status, "Sem agente conectado")
        compare(subscription.status, "Sem conta vinculada")
        compare(feedback.text, "~/Documents/IAs/Codex")
        compare(start.parent, edit.parent)
        verify(start.x < edit.x)
        compare(start.text, "")
        compare(edit.text, "")
        compare(start.Accessible.name, "Iniciar Codex")
        compare(edit.Accessible.name, "Editar AGENTS.md")
        verify(!usage.visible)
        tryCompare(start, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(feedback.text, "Início simulado em ~/Documents/IAs/Codex")
        keyClick(Qt.Key_Tab)
        tryCompare(edit, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(feedback.text, "Edição simulada de ~/Documents/IAs/Codex/AGENTS.md")
        tryVerify(() => feedback.mapToItem(agent.contentItem, 0, 0).y + feedback.height
            <= agent.contentItem.height + 1)
        keyClick(Qt.Key_Tab)
        tryCompare(scroll, "activeFocus", true)
        keyClick(Qt.Key_Tab)
        tryCompare(example, "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(usage, "visible", true)
        compare(agentStatus.status, "Codex Demo")
        compare(subscription.status, "Plano Demo")
        compare(findChild(agent.contentItem, "agentUsage-0").value, 42)
        compare(findChild(agent.contentItem, "agentUsage-1").value, 78)
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        tryCompare(scroll, "activeFocus", true)
        if (data.height === 220) {
            tryVerify(() => scroll.contentItem.contentHeight > scroll.contentItem.height)
            keyClick(Qt.Key_Down)
            tryVerify(() => scroll.contentItem.contentY > 0)
            keyClick(Qt.Key_Up)
            tryCompare(scroll.contentItem, "contentY", 0)
        }
        keyClick(Qt.Key_Tab)
        tryCompare(example, "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(usage, "visible", false)
        compare(agentStatus.status, "Sem agente conectado")
        compare(subscription.status, "Sem conta vinculada")
        keyClick(Qt.Key_Escape)
        tryCompare(agent, "visible", false)

        aiIcon.forceActiveFocus()
        tryCompare(aiIcon, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(agent, "opened", true)
        agent.allowExample = false
        tryCompare(scroll, "activeFocus", true)
        compare(start.visible, false)
        compare(edit.visible, false)
        compare(example.visible, false)
        compare(feedback.visible, false)
        compare(usage.visible, false)

        mouseClick(wifiIcon)
        tryCompare(wifi, "opened", true)
        mouseClick(aiIcon)
        tryCompare(wifi, "visible", false)
        tryCompare(agent, "opened", true)
        keyClick(Qt.Key_F2)
        tryCompare(agent, "visible", false)
        tryCompare(findChild(preview, "straightBarLauncher"), "opened", true)
    }

    function test_monitors_data() {
        return test_wireless_data()
    }

    Component {
        id: backlightFixture
        QtObject {
            property int percent: 70
            property string lastError: ""
            property int reads: 0
            property real requested: -1
            property bool reject: false
            function refresh() { reads++ }
            function setAbsolute(value) {
                requested = value
                lastError = ""
                if (reject)
                    lastError = "write-failed"
                else
                    percent = value
            }
        }
    }

    function test_monitor_live_brightness() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 700 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const backend = createTemporaryObject(backlightFixture, test)
        const monitor = findChild(preview, "monitorPanel")
        monitor.backlight = backend
        monitor.monitorStatus = [
            { name: "eDP-1", width: 1920, height: 1080, scale: 1, focused: true },
            { name: "HDMI-A-1", width: 1920, height: 1080, scale: 1, focused: false }
        ]
        monitor.open()
        tryCompare(monitor, "opened", true)
        compare(backend.reads, 1)
        const brightness = findChild(monitor.contentItem, "monitorBrightness")
        verify(brightness.visible && brightness.enabled)
        compare(brightness.value, 70)
        brightness.focusSlider()
        keyClick(Qt.Key_Right)
        compare(backend.requested, 71)
        backend.reject = true
        keyClick(Qt.Key_Right)
        tryCompare(brightness, "value", 71)
        verify(findChild(monitor.contentItem, "monitorBacklightError").visible)
        keyClick(Qt.Key_Right)
        tryCompare(brightness, "value", 71)
        backend.reject = false
        backend.lastError = ""
        monitor.selectDisplay(1)
        verify(!brightness.visible)
        compare(backend.reads, 1)
        monitor.selectDisplay(0)
        compare(backend.reads, 2)
        monitor.monitorStatus = [
            { name: "eDP-1", width: 1920, height: 1080, scale: 1, focused: true },
            { name: "eDP-2", width: 1920, height: 1080, scale: 1, focused: false }
        ]
        verify(brightness.visible && !brightness.enabled)
        verify(findChild(monitor.contentItem, "monitorBacklightError").visible)
        monitor.selectDisplay(1)
        compare(backend.reads, 2)
    }

    function test_monitors_hyprland_status() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const monitor = findChild(preview, "monitorPanel")
        monitor.monitorStatus = [
            { name: "TEST-0", description: "Test Display", width: 1920, height: 1080,
                scale: 1.5, refreshRate: 59.94, transform: 1, focused: true },
            ...Array.from({ length: 7 }, (_, index) => ({
                name: "TEST-" + (index + 1), width: 1366, height: 768, scale: 1, focused: false
            }))
        ]
        monitor.open()
        tryCompare(monitor, "opened", true)
        const tile = findChild(monitor.contentItem, "monitorDisplay0")
        const lastTile = findChild(monitor.contentItem, "monitorDisplay7")
        const scroll = findChild(monitor.contentItem, "monitorScroll")
        const resolution = findChild(monitor.contentItem, "monitorResolutionPicker")
        const refresh = findChild(monitor.contentItem, "monitorRefreshPicker")
        const orientation = findChild(monitor.contentItem, "monitorOrientationPicker")
        const scale = findChild(monitor.contentItem, "monitorScalePicker")
        const apply = findChild(monitor.contentItem, "monitorApply")
        const discard = findChild(monitor.contentItem, "monitorRevert")
        verify(!apply.visible && !discard.visible)
        verify(tile && lastTile && scroll.visible)
        tryVerify(() => lastTile.y > tile.y)
        tryCompare(tile, "activeFocus", true)
        compare(resolution.currentText, "1920 × 1080 px")
        compare(refresh.currentText, "59.94 Hz")
        compare(orientation.currentText, "Retrato")
        verify(!resolution.enabled && !refresh.enabled && !orientation.enabled && !scale.enabled)

        monitor.liveScaleEnabled = true
        const scaleRequests = []
        monitor.scaleRequested.connect((name, value) => scaleRequests.push([name, value]))
        monitor.monitorStatus = monitor.monitorStatus.slice(0, 2)
        compare(scale.currentText, "150%")
        scale.forceActiveFocus()
        keyClick(Qt.Key_Up)
        compare(scale.currentText, "125%")
        compare(monitor.pending, true)
        verify(apply.visible && discard.visible)
        compare(scaleRequests, [])
        discard.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(scale.currentText, "150%")
        compare(monitor.pending, false)
        tryVerify(() => !apply.visible && !discard.visible)

        scale.forceActiveFocus()
        keyClick(Qt.Key_Up)
        monitor.scaleChanging = true
        verify(!scale.enabled && !apply.enabled)
        monitor.scaleChanging = false
        apply.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(scaleRequests, [["TEST-0", 1.25]])
        compare(monitor.pending, false)
        tryVerify(() => !apply.visible && !discard.visible)

        monitor.scaleMessage = "Scale failed"
        const status = findChild(monitor.contentItem, "monitorChangeStatus")
        tryCompare(status, "visible", true)
        compare(status.text, "Scale failed")
        monitor.scaleMessage = ""
        tryCompare(status, "visible", false)

        monitor.selectDisplay(1)
        const second = findChild(monitor.contentItem, "monitorDisplay1")
        tryCompare(second, "activeFocus", true)
        monitor.monitorStatus = monitor.monitorStatus.slice().reverse()
        compare(monitor.display.port, "TEST-1")
        compare(findChild(monitor.contentItem, "monitorDisplay0"), second)
        verify(second.activeFocus)
        compare(scale.model, ["100%", "200%"])
        monitor.monitorStatus = []
        tryCompare(findChild(monitor.contentItem, "monitorUnavailable"), "visible", true)
        compare(scroll.visible, false)
    }

    function test_appearance_data() {
        return test_wireless_data()
    }

    function test_appearance(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const menu = findChild(preview, "archMenu")
        keyClick(Qt.Key_F11)
        tryCompare(menu, "opened", true)
        menu.openEntry(menu.entries.findIndex(entry => entry.title === "Aparência"))
        const list = findChild(menu.contentItem, "archMenuList")
        tryCompare(list, "activeFocus", true)
        const previousMotion = Appearance.ShellStyle.animationsEnabled
        const motionIndex = menu.entries.findIndex(entry => entry.target === "animations")
        verify(motionIndex >= 0)
        menu.openEntry(motionIndex)
        compare(Appearance.ShellStyle.animationsEnabled, !previousMotion)
        menu.openEntry(motionIndex)
        compare(Appearance.ShellStyle.animationsEnabled, previousMotion)
        keyClick(Qt.Key_End)
        const cornerRow = () => findChild(list.itemAtIndex(list.currentIndex), "archMenuRow")
        tryVerify(() => cornerRow()?.text === "Cantos")
        compare(cornerRow().trailing, "Sharp")
        keyClick(Qt.Key_Return)
        tryCompare(cornerRow(), "trailing", "Rounded")
        compare(menu.background.radius, 12)
        compare(cornerRow().background.radius, 6)
        compare(findChild(preview, "topBar").radius, 8)
        verify(menu.opened && list.activeFocus)
        keyClick(Qt.Key_Left)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_End)
        tryVerify(() => cornerRow()?.text === "Cantos")
        compare(cornerRow().trailing, "Rounded")
        mouseClick(cornerRow())
        tryCompare(cornerRow(), "trailing", "Sharp")
        compare(menu.background.radius, 0)
        keyClick(Qt.Key_Space)
        tryCompare(menu.background, "radius", 12)
        menu.openEntry(0)
        const themes = findChild(preview, "themePicker")
        tryCompare(themes, "opened", true)
        const search = findChild(themes.contentItem, "appearanceSearch")
        const gallery = findChild(themes.contentItem, "appearanceGallery")
        tryCompare(search, "activeFocus", true)
        compare(gallery.count, 3)
        compare(gallery.cellWidth, Math.floor(gallery.width / themes.columns))
        search.text = "lula"
        compare(gallery.count, 1)
        keyClick(Qt.Key_Return)
        compare(themes.appliedKey, "lula-dark")
        search.text = "oráculo"
        keyClick(Qt.Key_Return)
        compare(themes.appliedKey, "oraculo-dark")
        compare(themes.background.radius, 12)

        preview.togglePanel("wallpapers")
        const wallpapers = findChild(preview, "wallpaperPicker")
        tryCompare(wallpapers, "opened", true)
        compare(themes.visible, false)
        const wallGallery = findChild(wallpapers.contentItem, "appearanceGallery")
        compare(wallGallery.count, 6)
        verify(!findChild(wallpapers.contentItem, "appearanceSearch").visible)
        tryCompare(wallGallery, "activeFocus", true)
        keyClick(Qt.Key_End)
        compare(wallpapers.selectionIndex, 5)
        keyClick(Qt.Key_Home)
        compare(wallpapers.selectionIndex, 0)
        keyClick(Qt.Key_Right)
        tryCompare(wallpapers, "selectionReady", true)
        const source = wallpapers.choice.source
        keyClick(Qt.Key_Return)
        tryCompare(wallpapers, "visible", false)
        compare(String(preview.sampleWallpaper), String(source))

        preview.togglePanel("wallpapers")
        tryCompare(wallpapers, "opened", true)
        compare(wallpapers.choice.key, String(source))
        tryVerify(() => wallGallery.itemAtIndex(0) !== null)
        const clicked = wallpapers.choices[0].source
        mouseClick(wallGallery.itemAtIndex(0))
        tryCompare(wallpapers, "visible", false)
        compare(String(preview.sampleWallpaper), String(clicked))

        preview.sampleWallpaper = Qt.resolvedUrl("../preview-26px.png")
        preview.togglePanel("wallpapers")
        tryCompare(wallpapers, "opened", true)
        compare(wallGallery.count, 7)
        compare(wallpapers.choice.name, "Papel atual")
        compare(wallpapers.choice.key, wallpapers.appliedKey)
    }

    function test_directory_theme_catalog() {
        const palette = JSON.parse(JSON.stringify(Appearance.DesktopTheme.palettes["oraculo-dark"]))
        palette.iconTheme = "Colloid"
        const entries = [{id: "test_theme+1", name: "Theme", artwork: 1, colors: palette,
            preview: "file:///tmp/preview.png", backgroundDir: "file:///tmp/backgrounds", compatibility: []}]
        verify(Appearance.DesktopTheme.loadDirectories(entries))
        compare(Appearance.DesktopTheme.directoryThemes.find(entry => entry.id === "test_theme+1").preview, "file:///tmp/preview.png")
        verify(!Appearance.DesktopTheme.palettes["test_theme+1"])
        const foreground = palette.foreground
        entries[0].colors.foreground = "invalid"
        verify(!Appearance.DesktopTheme.loadDirectories(entries))
        compare(Appearance.DesktopTheme.directoryThemes[0].colors.foreground, foreground)
        verify(Appearance.DesktopTheme.loadDirectories([]))
    }

    function test_wallpaper_crossfade() {
        const component = Qt.createComponent(Qt.resolvedUrl("../WallpaperTransition.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const sources = [1, 2, 3, 4].map(number => Qt.resolvedUrl(
            "../../preview/wallpapers/synthetic-" + number + ".png"))
        const surface = createTemporaryObject(component, test, {
            width: 320, height: 180, source: sources[0], backgroundColor: "#202020", transitionDuration: 350
        })
        const shown = () => String(surface.displayedSource)
        tryVerify(() => shown() === String(sources[0]))
        const presented = []
        surface.presented.connect(source => presented.push(String(source)))
        surface.source = sources[1]
        tryCompare(surface, "transitioning", true)
        compare(shown(), String(sources[0]))
        tryVerify(() => surface.pendingFrame.opacity > 0 && surface.pendingFrame.opacity < 1)
        surface.source = sources[2]
        surface.source = sources[3]
        tryVerify(() => shown() === String(sources[3]))
        compare(presented, [String(sources[3])])
        verify(!surface.transitioning)
        compare(surface.pendingFrame, null)

        let failed = false
        surface.loadFailed.connect(video => failed = !video)
        surface.source = Qt.resolvedUrl("no-wallpaper.png")
        tryVerify(() => failed)
        compare(shown(), String(sources[3]))
        surface.source = ""
        tryVerify(() => shown() === "" && !surface.transitioning)
    }

    function test_wallpaper_motion_disabled() {
        const previous = Appearance.ShellStyle.animationsEnabled
        try {
            Appearance.ShellStyle.animationsEnabled = true
            const component = Qt.createComponent(Qt.resolvedUrl("../WallpaperTransition.qml"))
            compare(component.status, Component.Ready, component.errorString())
            const sources = [1, 2, 3].map(number => Qt.resolvedUrl(
                "../../preview/wallpapers/synthetic-" + number + ".png"))
            const surface = createTemporaryObject(component, test, {
                width: 320, height: 180, source: sources[0], backgroundColor: "#202020", transitionDuration: 500
            })
            tryVerify(() => String(surface.displayedSource) === String(sources[0]))
            surface.source = sources[1]
            tryCompare(surface, "transitioning", true)
            Appearance.ShellStyle.animationsEnabled = false
            compare(surface.transitioning, false)
            compare(String(surface.displayedSource), String(sources[1]))
            surface.source = sources[2]
            tryVerify(() => String(surface.displayedSource) === String(sources[2]))
            compare(surface.transitioning, false)
        } finally {
            Appearance.ShellStyle.animationsEnabled = previous
        }
    }

    function test_theme_wallpaper_collections() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 700 })
        verify(preview)
        const picker = findChild(preview, "wallpaperPicker")
        picker.themeCollection = true
        picker.collectionRoot = Qt.resolvedUrl("../../preview/")
        picker.bundledRoot = Qt.resolvedUrl("../../no-such-collection/")
        picker.themeId = "wallpapers"
        preview.togglePanel("wallpapers")
        tryCompare(picker, "opened", true)
        tryVerify(() => picker.collectionEntries.length >= 8)
        verify(picker.collectionEntries.some(entry => entry.name === "synthetic-1.png"))
        picker.themeId = "missing-theme"
        tryCompare(picker, "collectionEntries", [])
        compare(picker.entries.length, 0)
        preview.sampleWallpaper = Qt.resolvedUrl("../preview-26px.png")
        compare(picker.entries.length, 1)
        compare(picker.entries[0].name, "Papel atual")
        picker.themeId = "../wallpapers"
        compare(picker.safeThemeId, "")
    }

    function test_directory_theme_wallpapers() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 700 })
        verify(preview)
        const picker = findChild(preview, "wallpaperPicker")
        picker.themeCollection = true
        picker.themeId = "veredas-light"
        picker.collectionRoot = Qt.resolvedUrl("../../no-such-collection/")
        picker.omarchyRoot = Qt.resolvedUrl("../../no-such-collection/")
        picker.bundledRoot = Qt.resolvedUrl("../../no-such-collection/")
        picker.directoryBackground = Qt.resolvedUrl("../appearance/themes/veredas-light/backgrounds/")
        preview.togglePanel("wallpapers")
        tryCompare(picker, "opened", true)
        tryVerify(() => picker.collectionEntries.length === 3)
        compare(picker.collectionEntries.map(entry => entry.name).sort(), ["1-dawn.png", "2-matcha.png", "3-vereda.png"])
        picker.directoryBackground = Qt.resolvedUrl("../../no-such-collection/")
        tryCompare(picker, "collectionEntries", [])
    }

    function test_monitors(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        grabImage(preview.contentItem)

        const statusItems = findChild(preview, "statusItems")
        const monitorIcon = statusItems.children.find(item => item.objectName === "monitor")
        const volIcon = statusItems.children.find(item => item.objectName === "volume")
        const monitor = findChild(preview, "monitorPanel")
        mouseClick(monitorIcon)
        tryCompare(monitor, "opened", true)
        tryVerify(() => monitor.x >= 8 && monitor.x + monitor.width <= data.width - 8)
        verify(monitor.y > 26 && monitor.y + monitor.height <= data.height - 8)
        compare(monitor.pending, false)
        compare(monitor.display.port, "DP-1")

        const screenOne = findChild(monitor.contentItem, "monitorDisplay0")
        const screenTwo = findChild(monitor.contentItem, "monitorDisplay1")
        const brightness = findChild(monitor.contentItem, "monitorBrightness")
        const resolution = findChild(monitor.contentItem, "monitorResolutionPicker")
        const refresh = findChild(monitor.contentItem, "monitorRefreshPicker")
        const scale = findChild(monitor.contentItem, "monitorScalePicker")
        const orientation = findChild(monitor.contentItem, "monitorOrientationPicker")
        const apply = findChild(monitor.contentItem, "monitorApply")
        const revert = findChild(monitor.contentItem, "monitorRevert")
        const identify = findChild(monitor.contentItem, "monitorIdentify")
        const changeStatus = findChild(monitor.contentItem, "monitorChangeStatus")
        const title = findChild(monitor.contentItem, "monitorTitle")
        const diagram = findChild(monitor.contentItem, "monitorDiagramBackground")

        tryCompare(screenOne, "activeFocus", true)
        const displayName = findChild(screenOne, "monitorDisplayName0")
        compare(displayName.text, "Monitor principal Demo")
        compare(displayName.font.family, monitor.fontFamily)
        verify(waitForRendering(displayName))
        verify(!displayName.truncated)
        compare(apply.enabled, false)
        verify(!apply.visible && !revert.visible)
        keyClick(Qt.Key_Right)
        tryCompare(screenTwo, "activeFocus", true)
        compare(findChild(screenTwo, "monitorSelectionMark").opacity, 1)
        compare(monitor.display.port, "HDMI-A-1")
        compare(brightness.value, 65)
        compare(refresh.currentText, "75 Hz")
        wait(200) // Let the initial monitor diagram finish its layout.
        const initialHeight = monitor.preferredHeight
        brightness.children[0].forceActiveFocus()
        keyClick(Qt.Key_Right)
        compare(monitor.draft.brightness, 66)
        resolution.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(resolution.currentText, "1280 × 720")
        compare(refresh.currentText, "60 Hz")
        scale.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(scale.currentText, "125%")
        orientation.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(orientation.currentText, "Retrato")
        compare(monitor.pending, true)
        tryVerify(() => apply.visible && revert.visible)
        tryVerify(() => {
            const titleCenter = title.mapToItem(monitor.contentItem, 0, title.height / 2).y
            const applyCenter = apply.mapToItem(monitor.contentItem, 0, apply.height / 2).y
            const revertCenter = revert.mapToItem(monitor.contentItem, 0, revert.height / 2).y
            const end = apply.mapToItem(monitor.contentItem, apply.width, 0).x
            const diagramEnd = diagram.mapToItem(monitor.contentItem, diagram.width, 0).x
            return Math.abs(titleCenter - applyCenter) <= 1
                && Math.abs(titleCenter - revertCenter) <= 1 && Math.abs(end - diagramEnd) <= 1
        })
        compare(monitor.preferredHeight, initialHeight)
        verify(!changeStatus.visible)
        compare(monitor.applied[1].brightness, 65)

        screenOne.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(monitor.draft.brightness, 75)
        compare(monitor.pending, false)
        compare(screenTwo.hasDraft, true)
        screenTwo.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(monitor.draft.brightness, 66)
        compare(monitor.pending, true)

        identify.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(monitor.identifying, true)
        if (data.height === 220) {
            const scroll = findChild(monitor.contentItem, "monitorScroll")
            tryVerify(() => scroll.contentItem.contentY > 0)
        }

        apply.forceActiveFocus()
        tryCompare(apply, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(monitor.applied[1].brightness, 66)
        compare(monitor.applied[1].orientation, 1)
        compare(monitor.pending, false)
        tryVerify(() => !apply.visible && !revert.visible)
        compare(monitor.applied[0].brightness, 75)
        compare(screenTwo.hasDraft, false)
        verify(!changeStatus.visible)
        tryCompare(screenTwo, "activeFocus", true)

        mouseClick(volIcon)
        tryCompare(monitor, "visible", false)
        const volume = findChild(preview, "volumePanel")
        tryCompare(volume, "opened", true)
        mouseClick(monitorIcon)
        tryCompare(volume, "visible", false)
        tryCompare(monitor, "opened", true)
        compare(monitor.draft.brightness, 66)
        compare(monitor.identifying, false)

        brightness.focusSlider()
        keyClick(Qt.Key_Left)
        compare(monitor.draft.brightness, 65)
        tryCompare(revert, "visible", true)
        revert.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(monitor.draft.brightness, 66)
        verify(!changeStatus.visible)
        tryCompare(revert, "visible", false)
        tryCompare(screenTwo, "activeFocus", true)

        screenOne.forceActiveFocus()
        keyClick(Qt.Key_Space)
        resolution.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(refresh.currentText, "120 Hz")
        refresh.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(refresh.currentText, "60 Hz")
        resolution.forceActiveFocus()
        keyClick(Qt.Key_Up)
        compare(refresh.currentText, "60 Hz")
        keyClick(Qt.Key_Escape)
        tryCompare(monitor, "visible", false)
    }

    function test_tray_data() {
        return test_wireless_data()
    }

    function test_tray(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        tryCompare(findChild(preview, "topBar"), "width", data.width)

        const trayIcon = findChild(preview, "systemTray")
        const glyph = findChild(trayIcon, "trayGlyph")
        const tray = findChild(preview, "trayPanel")
        mouseMove(preview.contentItem, 8, 50)
        tryCompare(glyph.anchors, "horizontalCenterOffset", 0)
        compare(glyph.text, "<")
        mouseMove(trayIcon)
        tryCompare(glyph.anchors, "horizontalCenterOffset", -3)
        compare(tray.visible, false)

        mouseClick(trayIcon)
        tryCompare(tray, "opened", true)
        tryVerify(() => tray.x >= 8 && tray.x + tray.width <= data.width - 8)
        verify(tray.y > 26 && tray.y + tray.height <= data.height - 8)
        compare(findChild(tray.contentItem, "trayEmpty").text, "Nenhum item nesta prévia")
        keyClick(Qt.Key_Escape)
        tryCompare(tray, "visible", false)
        trayIcon.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(tray, "opened", true)

        const statusItems = findChild(preview, "statusItems")
        const aiIcon = statusItems.children.find(item => item.objectName === "ai")
        mouseClick(aiIcon)
        tryCompare(tray, "visible", false)
        const ai = findChild(preview, "agentPanel")
        tryCompare(ai, "opened", true)
        mouseClick(trayIcon)
        tryCompare(ai, "visible", false)
        tryCompare(tray, "opened", true)
        mouseClick(trayIcon)
        tryCompare(tray, "visible", false)
    }

    function test_tray_status_items() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        tryCompare(findChild(preview, "topBar"), "width", 320)

        const calls = []
        const menuCalls = []
        const tray = findChild(preview, "trayPanel")
        tray.menuRequested.connect((item, anchor) => menuCalls.push([item.id, anchor.objectName]))
        tray.backendLoadFailed = true
        tray.open()
        tryCompare(tray, "opened", true)
        const empty = findChild(tray.contentItem, "trayEmpty")
        compare(empty.text, "Bandeja do sistema indisponível")
        verify(empty.visible)
        tray.backendLoadFailed = false
        tray.items = []
        compare(empty.text, "Nenhum aplicativo na bandeja")
        tray.items = [
            { id: "menu", title: "Tray probe", icon: "", onlyMenu: true, activate: () => calls.push("menu") },
            { id: "probe", title: "Tray probe", icon: "", hasMenu: true, onlyMenu: false, activate: () => calls.push("probe") }
        ]
        const list = findChild(tray.contentItem, "trayItems")
        tryCompare(list, "count", 2)
        const example = findChild(tray.contentItem, "trayExample")
        tryCompare(example, "activeFocus", true)
        keyClick(Qt.Key_Tab)
        tryCompare(list, "activeFocus", true)
        tryVerify(() => list.itemAtIndex(1) !== null)
        const menu = list.itemAtIndex(0)
        const row = list.itemAtIndex(1)
        compare(menu.enabled, false)
        compare(row.Accessible.name, "Tray probe")
        mouseClick(menu)
        compare(calls, [])
        mouseClick(row, row.width / 2, row.height / 2, Qt.RightButton)
        compare(menuCalls, [["probe", "trayEntry-probe"]])
        tryCompare(list, "activeFocus", true)
        list.currentIndex = 0
        compare(tray.selectedId, "probe")
        keyClick(Qt.Key_F10, Qt.ShiftModifier)
        compare(menuCalls, [["probe", "trayEntry-probe"], ["probe", "trayEntry-probe"]])
        compare(calls, [])
        list.currentIndex = 0
        keyClick(Qt.Key_Space)
        compare(calls, ["probe"])
        tryCompare(tray, "visible", false)

        tray.open()
        tryCompare(tray, "opened", true)
        tray.items = [
            { id: "menu", title: "Menu-only app", icon: "", hasMenu: true, onlyMenu: true, activate: () => calls.push("menu") }
        ]
        tryCompare(list, "count", 1)
        tryVerify(() => list.itemAtIndex(0) !== null)
        mouseClick(list.itemAtIndex(0))
        compare(menuCalls[2], ["menu", "trayEntry-menu"])
        compare(calls, ["probe"])
        compare(tray.opened, true)

        const removed = tray.items[0]
        tray.items = []
        tray.activate(removed, true)
        compare(menuCalls.length, 3)
        tryCompare(list, "count", 0)
        compare(findChild(tray.contentItem, "trayEmpty").visible, true)
        tryCompare(example, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(list, "count", 3)
        tryCompare(list, "activeFocus", true)
        compare(tray.selectedId, "sync")
        keyClick(Qt.Key_Return)
        tryCompare(preview, "previewFeedback", "Menu simulado · Sincronização de arquivos")
        keyClick(Qt.Key_End)
        compare(tray.selectedId, "notes")
        const entries = tray.exampleItems
        tray.exampleItems = [entries[1], entries[2], entries[0]]
        tryCompare(list, "currentIndex", 0)
        compare(tray.selectedId, "notes")
        keyClick(Qt.Key_Down)
        compare(tray.selectedId, "sync")
        keyClick(Qt.Key_Up)
        compare(tray.selectedId, "notes")
        keyClick(Qt.Key_Space)
        tryCompare(preview, "previewFeedback", "Abertura de Notas simulada")
        tryCompare(tray, "visible", false)
    }

    function test_volume_data() {
        return test_wireless_data()
    }

    function test_volume(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const volume = findChild(preview, "volumePanel")
        const statusItems = findChild(preview, "statusItems")
        const volumeIcon = statusItems.children.find(item => item.objectName === "volume")
        verify(volume && volumeIcon)
        grabImage(preview.contentItem)
        volumeIcon.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(volume, "opened", true)
        verify(volume.x >= 8 && volume.x + volume.width <= data.width - 8)
        verify(volume.y > 26 && volume.y + volume.height <= data.height - 8)

        const picker = findChild(volume.contentItem, "volumeOutputDevice")
        const output = findChild(volume.contentItem, "volumeOutput")
        tryCompare(output, "sliderFocused", true)
        const scroll = findChild(volume.contentItem, "volumeScroll")
        tryCompare(scroll.contentItem, "contentY", 0)
        verify(picker.markSelection)
        grabImage(preview.contentItem)
        picker.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(picker.popup, "opened", true)
        keyClick(Qt.Key_Down)
        tryCompare(picker, "highlightedIndex", 1)
        compare(picker.currentIndex, 0)
        const options = picker.popup.contentItem
        const applied = options.itemAtIndex(0)
        const focused = options.itemAtIndex(1)
        verify(applied && focused)
        compare(applied.Accessible.checked, true)
        compare(focused.Accessible.checked, false)
        compare(findChild(applied.contentItem, "pickerAppliedMark").opacity, 1)
        compare(findChild(focused.contentItem, "pickerAppliedMark").opacity, 0)
        compare(applied.background.border.width, 0)
        compare(focused.background.border.width, Appearance.ShellStyle.focusStroke)
        compare(applied.background.color, Qt.color(Appearance.DesktopTheme.colors.selected))
        verify(focused.background.color !== applied.background.color)
        mouseMove(applied, applied.width / 2, applied.height / 2)
        tryCompare(applied, "hovered", true)
        compare(picker.highlightedIndex, 1)
        compare(picker.currentIndex, 0)
        keyClick(Qt.Key_Escape)
        tryCompare(picker.popup, "opened", false)
        compare(picker.currentIndex, 0)
        keyClick(Qt.Key_Space)
        tryCompare(picker.popup, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(picker.popup, "opened", false)
        tryCompare(picker, "currentIndex", 1)
        compare(picker.currentText, "Alto-falantes Demo")
        const input = findChild(volume.contentItem, "volumeInput")
        const mute = findChild(volume.contentItem, "volumeMute")
        compare(volume.fixtureOutputIndex, 1)
        mute.forceActiveFocus()
        tryCompare(mute, "activeFocus", true)
        keyClick(Qt.Key_Tab)
        tryCompare(output, "sliderFocused", true)
        keyClick(Qt.Key_Right)
        compare(output.value, 69)
        compare(input.value, 80)
        mute.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(volume.muted, true)
        compare(output.value, 69)
        keyClick(Qt.Key_Space)
        compare(volume.muted, false)

        const micMute = findChild(volume.contentItem, "volumeInputMute")
        for (let step = 0; step < 8 && !micMute.activeFocus; step++)
            keyClick(Qt.Key_Tab)
        compare(micMute.activeFocus, true)
        if (data.height === 220) {
            const viewport = scroll.contentItem
            verify(viewport.contentY > 0)
            tryVerify(() => {
                const position = micMute.mapToItem(viewport, 0, 0).y
                return position >= -1 && position + micMute.height <= viewport.height + 1
            })
        }
        keyClick(Qt.Key_Space)
        compare(volume.fixtureMicMuted, true)
        compare(volume.muted, false)
        keyClick(Qt.Key_Tab)
        tryCompare(input, "sliderFocused", true)
        keyClick(Qt.Key_Left)
        compare(input.value, 79)
        compare(output.value, 69)

        const apps = findChild(volume.contentItem, "volumeApps")
        const music = findChild(volume.contentItem, "volumeApp-Música Demo")
        verify(!music.visible)
        keyClick(Qt.Key_Tab)
        tryCompare(findChild(volume.contentItem, "volumeInputDevice"), "activeFocus", true)
        keyClick(Qt.Key_Tab)
        tryCompare(apps, "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(music, "visible", true)
        music.focusSlider()
        const viewport = scroll.contentItem
        tryVerify(() => {
            const position = music.mapToItem(viewport, 0, 0).y
            return position >= -1 && position + music.height <= viewport.height + 1
        })
        keyClick(Qt.Key_Right)
        compare(music.value, 46)
        compare(output.value, 69)
        compare(input.value, 79)
        const musicMute = findChild(volume.contentItem, "volumeAppMute-Música Demo")
        verify(musicMute && musicMute.visible)
        musicMute.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(musicMute, "checked", true)
        compare(music.muted, true)
        compare(music.value, 46)
        verify(!findChild(volume.contentItem, "volumeApp-Navegador Demo").muted)
        keyClick(Qt.Key_Space)
        tryCompare(musicMute, "checked", false)
        compare(music.value, 46)
        apps.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(music, "visible", false)

        if (data.height === 220) {
            grabImage(preview.contentItem)
            verify(scroll.contentItem.contentHeight > scroll.contentItem.height)
            mouseWheel(scroll, scroll.width / 2, scroll.height / 2, 0, -120, Qt.NoButton, Qt.NoModifier)
            tryVerify(() => scroll.contentItem.contentY > 0)
        }
        keyClick(Qt.Key_Escape)
        tryCompare(volume, "visible", false)
    }

    Component {
        id: audioFixture

        QtObject {
            property bool outputAvailable: true
            property bool inputAvailable: true
            property real outputVolume: 50
            property real inputVolume: 65
            property bool muted: false
            property bool inputMuted: false
            property var playbackStreams: []
            property var outputNames: ["Saída A", "Saída B"]
            property var inputNames: ["Entrada A"]
            property int outputIndex: 0
            property int inputIndex: 0
            property int outputWrites: 0

            function setOutputVolume(level) {
                outputWrites++
                outputVolume = level
            }

            function selectOutput(index) {
                outputIndex = index
            }

            function setInputMuted(mute) {
                inputMuted = mute
            }

            function setPlaybackVolume(id, level) {
                playbackStreams = [{ id, name: "Reprodutor", ready: true,
                    audio: { volume: level / 100, muted: playbackStreams[0].audio.muted } }]
            }

            function setPlaybackMuted(id, mute) {
                playbackStreams = [{ id, name: "Reprodutor", ready: true,
                    audio: { volume: playbackStreams[0].audio.volume, muted: mute } }]
            }
        }
    }

    function test_volume_audio_binding() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 620 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        tryCompare(findChild(preview, "topBar"), "width", 1100)

        const volume = findChild(preview, "volumePanel")
        volume.fixtureEnabled = false
        volume.open()
        tryCompare(volume, "opened", true)
        const output = findChild(volume.contentItem, "volumeOutput")
        const input = findChild(volume.contentItem, "volumeInput")
        const outputPicker = findChild(volume.contentItem, "volumeOutputDevice")
        const inputPicker = findChild(volume.contentItem, "volumeInputDevice")
        const notice = findChild(volume.contentItem, "volumeUnavailable")
        verify(notice.visible)
        verify(!output.enabled && !input.enabled)
        verify(!outputPicker.enabled && !inputPicker.enabled)
        verify(!findChild(volume.contentItem, "volumeMute").enabled)
        compare(findChild(volume.contentItem, "volumeApp-Música Demo"), null)

        const audio = createTemporaryObject(audioFixture, test)
        volume.audio = audio
        verify(!notice.visible)
        compare(output.value, 50)
        compare(input.value, 65)
        compare(outputPicker.currentText, "Saída A")
        const micMute = findChild(volume.contentItem, "volumeInputMute")
        verify(micMute.visible)
        micMute.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(audio.inputMuted, true)
        compare(micMute.checked, true)
        compare(findChild(volume.contentItem, "volumeApp-Música Demo"), null)

        audio.outputVolume = 125
        tryCompare(output, "value", 100)
        compare(output.displayedValue, 125)
        audio.outputVolume = 72
        tryCompare(output, "value", 72)
        compare(audio.outputWrites, 0)
        output.children[0].forceActiveFocus()
        keyClick(Qt.Key_Right)
        tryCompare(audio, "outputVolume", 73)
        compare(audio.outputWrites, 1)

        outputPicker.forceActiveFocus()
        keyClick(Qt.Key_Down)
        compare(audio.outputIndex, 1)
        compare(outputPicker.currentText, "Saída B")

        audio.playbackStreams = [{ id: 10, name: "Reprodutor", ready: true, audio: { volume: 0.5, muted: false } }]
        volume.showApps = true
        const appLevel = findChild(volume.contentItem, "volumeApp-Reprodutor")
        verify(appLevel.visible)
        compare(appLevel.value, 50)
        appLevel.focusSlider()
        keyClick(Qt.Key_Right)
        compare(audio.playbackStreams[0].audio.volume, 0.51)
        tryCompare(appLevel, "sliderFocused", true)
        const appMute = findChild(volume.contentItem, "volumeAppMute-Reprodutor")
        appMute.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(audio.playbackStreams[0].audio.muted, true)
        tryCompare(appMute, "activeFocus", true)
        const original = audio.playbackStreams[0]
        audio.playbackStreams = [original, { id: 20, name: "Reprodutor", ready: true, audio: { volume: 0.38, muted: false } }]
        tryCompare(appMute, "activeFocus", true)
        audio.playbackStreams = [audio.playbackStreams[1], original]
        tryCompare(appMute, "activeFocus", true)
        verify(appMute.checked)
        audio.playbackStreams = [audio.playbackStreams[0]]
        tryCompare(findChild(volume.contentItem, "volumeApps"), "activeFocus", true)
        audio.playbackStreams = []
        tryVerify(() => !findChild(volume.contentItem, "volumeApp-Reprodutor"))

        audio.inputAvailable = false
        audio.inputNames = []
        audio.inputIndex = -1
        compare(input.enabled, false)
        compare(inputPicker.enabled, false)
        compare(inputPicker.displayText, "Sem entrada disponível")
    }

    function test_wireless(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: data.height })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const wifi = findChild(preview, "wifiPanel")
        const bluetooth = findChild(preview, "bluetoothPanel")
        const statuses = findChild(preview, "statusItems")
        const wifiIcon = statuses.children.find(item => item.objectName === "wifi")
        const bluetoothIcon = statuses.children.find(item => item.objectName === "bluetooth")
        verify(wifi && bluetooth && wifiIcon && bluetoothIcon)
        grabImage(preview.contentItem)
        mouseClick(wifiIcon, wifiIcon.width / 2, wifiIcon.height / 2)
        tryCompare(wifi, "opened", true)
        compare(bluetooth.visible, false)
        verify(wifi.x >= 8 && wifi.y > 26)
        verify(wifi.x + wifi.width <= data.width - 8 && wifi.y + wifi.height <= data.height - 8)

        const connection = findChild(wifi.contentItem, "wifiConnection")
        verify(connection)
        const expectedRowHeight = data.width === 320 ? Appearance.ShellStyle.compactResultRowHeight
                                                      : Appearance.ShellStyle.resultRowHeight
        tryCompare(connection, "height", expectedRowHeight)
        grabImage(preview.contentItem)
        mouseClick(connection, connection.width / 2, connection.height / 2)
        tryCompare(wifi, "selectedNetwork", wifi.connectedNetwork)
        tryVerify(() => findChild(wifi.contentItem, "wifiDetails").visible)

        const wifiToggle = findChild(wifi.contentItem, "wifiPanelToggle")
        compare(wifiToggle.visible, false)
        mouseClick(findChild(wifi.contentItem, "wifiPanelBack"))
        tryCompare(wifiToggle, "visible", true)
        mouseClick(wifiToggle, wifiToggle.width / 2, wifiToggle.height / 2)
        tryCompare(wifi, "radioEnabled", false)
        tryVerify(() => findChild(wifi.contentItem, "wifiPanelDisabled") !== null)
        compare(wifi.selectedNetwork, "")
        keyClick(Qt.Key_Escape)
        tryCompare(wifi, "visible", false)

        bluetoothIcon.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(bluetooth, "opened", true)
        compare(wifi.visible, false)
        compare(bluetooth.deviceGroups.map(group => group.devices.length), [5, 2])
        verify(bluetooth.x >= 8 && bluetooth.y > 26)
        verify(bluetooth.x + bluetooth.width <= data.width - 8 && bluetooth.y + bluetooth.height <= data.height - 8)
        if (data.height === 220) {
            const scroll = findChild(bluetooth.contentItem, "bluetoothPanelScroll")
            const viewport = scroll.contentItem
            grabImage(preview.contentItem)
            verify(viewport.contentHeight > viewport.height)
            mouseWheel(scroll, scroll.width / 2, scroll.height / 2, 0, -120, Qt.NoButton, Qt.NoModifier)
            tryVerify(() => viewport.contentY > 0)
        }
        const bluetoothToggle = findChild(bluetooth.contentItem, "bluetoothPanelToggle")
        mouseClick(bluetoothToggle, bluetoothToggle.width / 2, bluetoothToggle.height / 2)
        tryCompare(bluetooth, "radioEnabled", false)
        tryVerify(() => findChild(bluetooth.contentItem, "bluetoothPanelDisabled") !== null)
        keyClick(Qt.Key_Escape)
        tryCompare(bluetooth, "visible", false)

        mouseClick(wifiIcon, wifiIcon.width / 2, wifiIcon.height / 2)
        tryCompare(wifi, "opened", true)
        mouseClick(bluetoothIcon, bluetoothIcon.width / 2, bluetoothIcon.height / 2)
        tryCompare(bluetooth, "opened", true)
        compare(wifi.visible, false)
        mouseClick(bluetoothIcon, bluetoothIcon.width / 2, bluetoothIcon.height / 2)
        tryCompare(bluetooth, "visible", false)
    }

    function test_wireless_design_flows() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)

        const wifi = findChild(preview, "wifiPanel")
        wifi.open()
        tryCompare(wifi, "opened", true)
        grabImage(preview.contentItem)
        const add = findChild(wifi.contentItem, "wifiAddNetwork")
        const toggle = findChild(wifi.contentItem, "wifiPanelToggle")
        const viewport = findChild(wifi.contentItem, "wifiPanelScroll").contentItem
        const connection = findChild(wifi.contentItem, "wifiConnection")
        const dns = findChild(wifi.contentItem, "wifiDnsOptions")
        const linkMetrics = findChild(wifi.contentItem, "wifiLinkMetrics")
        verify(wifi.connectionSummary.includes("96%") && wifi.connectionSummary.includes("5 GHz"))
        verify(!dns.visible && !linkMetrics.visible)
        connection.forceActiveFocus()
        keyClick(Qt.Key_Space)
        verify(!dns.visible && !linkMetrics.visible)
        keyClick(Qt.Key_D, Qt.ControlModifier)
        tryCompare(dns, "visible", true)
        tryCompare(linkMetrics, "visible", true)
        const wifiBack = findChild(wifi.contentItem, "wifiPanelBack")
        tryCompare(wifiBack, "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(connection, "activeFocus", true)
        verify(!dns.visible && !linkMetrics.visible)

        const network = findChild(wifi.contentItem, "wifiNetwork-Visitantes Demo")
        network.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(wifiBack, "activeFocus", true)
        verify(!dns.visible && !linkMetrics.visible)
        keyClick(Qt.Key_Space)
        tryCompare(network, "activeFocus", true)
        tryVerify(() => {
            const position = network.mapToItem(viewport, 0, 0).y
            return position >= -1 && position + network.height <= viewport.height + 1
        })

        toggle.forceActiveFocus()
        for (let step = 0; step < 20 && !add.activeFocus; step++)
            keyClick(Qt.Key_Tab)
        compare(add.activeFocus, true)
        const footerPosition = add.mapToItem(wifi.contentItem, 0, 0).y
        verify(footerPosition >= 0 && footerPosition + add.height <= wifi.contentItem.height + 1)

        keyClick(Qt.Key_Space)
        tryCompare(wifi, "addingNetwork", true)
        const name = findChild(wifi.contentItem, "wifiNetworkName")
        tryCompare(name, "activeFocus", true)
        const hiddenSecurity = findChild(wifi.contentItem, "wifiHiddenSecurity")
        const hiddenPassword = findChild(wifi.contentItem, "wifiHiddenPassword")
        const hiddenConnect = findChild(wifi.contentItem, "wifiHiddenConnect")
        verify(hiddenSecurity.visible)
        name.text = "Rede Demo 5G"
        verify(!hiddenConnect.enabled)
        keyClick(Qt.Key_Return)
        verify(name.activeFocus)
        name.text = "  Rede de teste  "
        keyClick(Qt.Key_Return)
        tryCompare(hiddenPassword, "activeFocus", true)
        hiddenPassword.text = "demo123"
        verify(!hiddenConnect.enabled)
        hiddenPassword.text = "demo1234"
        verify(hiddenConnect.enabled)
        hiddenSecurity.currentIndex = 1
        tryCompare(hiddenPassword, "text", "")
        hiddenPassword.text = "d".repeat(64)
        verify(!hiddenConnect.enabled)
        hiddenSecurity.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(hiddenSecurity.popup, "opened", true)
        keyClick(Qt.Key_End)
        keyClick(Qt.Key_Return)
        tryCompare(hiddenSecurity, "currentIndex", 3)
        verify(!hiddenPassword.visible && hiddenConnect.enabled)
        hiddenConnect.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(wifi, "addingNetwork", false)
        const hidden = wifi.networks.find(entry => entry.name === "  Rede de teste  ")
        verify(hidden)
        compare(hidden.security, "Aberta criptografada (OWE)")
        compare(Object.keys(hidden).sort(), ["known", "name", "security"])
        compare(hiddenPassword.text, "")
        tryCompare(add, "activeFocus", true)

        findChild(wifi.contentItem, "wifiInstitutionalHelp").forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(wifi, "institutionalHelp", true)
        const guide = findChild(wifi.contentItem, "wifiOpenEduroamGuide")
        guide.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(wifi.notice, "Guia disponível em cat.eduroam.org.")
        keyClick(Qt.Key_Escape)
        tryCompare(wifi, "visible", false)

        const bluetooth = findChild(preview, "bluetoothPanel")
        bluetooth.open()
        tryCompare(bluetooth, "opened", true)
        const device = findChild(bluetooth.contentItem, "bluetoothDevice-Telefone Demo")
        verify(device)
        device.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(bluetooth, "selectedName", "Telefone Demo")
        const back = findChild(bluetooth.contentItem, "bluetoothPanelBack")
        tryCompare(back, "activeFocus", true)
        const action = findChild(bluetooth.contentItem, "bluetoothDeviceAction")
        compare(action.text, "Parear")
        action.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(action, "text", "Conectar")
        keyClick(Qt.Key_Space)
        tryCompare(bluetooth, "connectedCount", 3)
        compare(action.text, "Desconectar")
        back.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(bluetooth, "selectedName", "")
        compare(bluetooth.deviceGroups.map(group => group.devices.length), [6, 1])
        tryVerify(() => findChild(bluetooth.contentItem, "bluetoothDevice-Telefone Demo").activeFocus)

        const retry = findChild(bluetooth.contentItem, "bluetoothRetry-Teclado Demo")
        verify(retry.visible)
        findChild(bluetooth.contentItem, "bluetoothDevice-Teclado Demo").forceActiveFocus()
        keyClick(Qt.Key_Tab)
        tryCompare(retry, "activeFocus", true)
        const bluetoothViewport = findChild(bluetooth.contentItem, "bluetoothPanelScroll").contentItem
        tryVerify(() => {
            const position = retry.mapToItem(bluetoothViewport, 0, 0).y
            return position >= -1 && position + retry.height <= bluetoothViewport.height + 1
        })
        keyClick(Qt.Key_Space)
        tryCompare(bluetooth, "connectedCount", 4)
        tryVerify(() => findChild(bluetooth.contentItem, "bluetoothDevice-Teclado Demo").activeFocus)
        compare(findChild(bluetooth.contentItem, "bluetoothRetry-Teclado Demo").visible, false)
        compare(findChild(bluetooth.contentItem, "bluetoothDevice-Fones Aurora").trailing, "82%")
    }

    Component {
        id: wifiStatusFixture

        QtObject {
            property bool available: true
            property bool enabled: true
            property bool hardwareEnabled: true
            property bool writable: false
            property bool busy: false
            property bool scanning: false
            property string message
            property string requestedPassword
            property string requestedNetwork
            property bool retryPassword: false
            property var connectivity: null
            property bool checkingConnectivity: false
            property int portalOpens: 0
            property int connectivityChecks: 0
            property int scanRequests: 0
            property string disconnectedNetwork
            property string removedNetwork
            property string hiddenSecurity
            property string interfaceName: "test-wifi"
            property var entries: [
                { name: "Connected test", connected: true, known: true, signal: 78, security: "Wpa2Psk" },
                { name: "Cached test", connected: false, known: false, signal: 45, security: "Aberta" }
            ]

            function setPower(value) { enabled = value }
            function openPortal() { portalOpens++ }
            function checkConnectivity() { connectivityChecks++; checkingConnectivity = true }
            function scan() { scanRequests++; scanning = true }
            function disconnectNetwork(key) { disconnectedNetwork = key }
            function forgetNetwork(key) { removedNetwork = key }
            function connectHidden(ssid, security, password) {
                requestedNetwork = ssid
                hiddenSecurity = security
                requestedPassword = password
                busy = true
            }
            function connectNetwork(name, password) {
                requestedNetwork = name
                requestedPassword = password
                retryPassword = false
                message = ""
                busy = true
            }
        }
    }

    function test_wifi_identity_institutional_and_saved_actions() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 352, height: 360 })
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const backend = createTemporaryObject(wifiStatusFixture, test, { writable: true, entries: [
            { key: "secured", name: "Campus", connected: true, known: true, signal: 83, security: "WPA2", supported: true },
            { key: "guest", name: "Campus", signal: 55, security: "Aberta", supported: true },
            { key: "institutional", name: "eduroam", signal: 71, enterprise: true, supported: false, security: "WPA2-Enterprise" }
        ] })
        const wifi = findChild(preview, "wifiPanel")
        wifi.networkStatus = backend
        wifi.open()
        tryCompare(wifi, "opened", true)
        compare(wifi.networks.map(entry => entry.key), ["guest", "institutional"])
        const row = findChild(wifi.contentItem, "wifiNetwork-Campus")
        row.forceActiveFocus()
        tryCompare(row, "activeFocus", true)
        const institutional = findChild(wifi.contentItem, "wifiNetwork-eduroam")
        keyClick(Qt.Key_Down)
        tryCompare(institutional, "activeFocus", true)
        keyClick(Qt.Key_Up)
        tryCompare(row, "activeFocus", true)
        backend.entries = [backend.entries[0], backend.entries[2], Object.assign({}, backend.entries[1], { signal: 44 })]
        tryCompare(row, "trailing", "44%")
        compare(row.activeFocus, true)
        keyClick(Qt.Key_Return)
        compare(wifi.selectedKey, "guest")
        compare(wifi.featuredConnected, false)
        const action = findChild(wifi.contentItem, "wifiNetworkAction")
        action.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(backend.requestedNetwork, "guest")
        backend.busy = false
        keyClick(Qt.Key_Left, Qt.AltModifier)
        tryCompare(row, "activeFocus", true)
        institutional.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(wifi, "selectedKey", "institutional")
        const eduroamGuide = findChild(wifi.contentItem, "wifiOpenEduroam")
        verify(eduroamGuide.visible)
        backend.entries = backend.entries.concat([
            { key: "campus-8021x", name: "Campus 802.1X", enterprise: true, supported: false, security: "WPA2-Enterprise" }
        ])
        wifi.showNetwork("Campus 802.1X", "campus-8021x")
        verify(!eduroamGuide.visible)
        wifi.showNetwork("eduroam", "institutional")
        verify(!action.visible)
        tryVerify(() => findChild(wifi.contentItem, "wifiOpenEduroam").visible)
        backend.entries = backend.entries.map(entry => entry.key === "institutional"
            ? Object.assign({}, entry, { known: true, supported: true }) : entry)
        tryCompare(action, "visible", true)
        action.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(backend.requestedNetwork, "institutional")
        compare(backend.requestedPassword, "")
        backend.busy = false
        wifi.showOverview()

        const connection = findChild(wifi.contentItem, "wifiConnection")
        connection.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(wifi.selectedKey, "secured")
        action.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(backend.disconnectedNetwork, "secured")
        const forget = findChild(wifi.contentItem, "wifiForget")
        forget.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(backend.removedNetwork, "")
        const keep = findChild(wifi.contentItem, "wifiKeepProfile")
        tryCompare(keep, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(forget, "activeFocus", true)
        keyClick(Qt.Key_Return)
        const remove = findChild(wifi.contentItem, "wifiConfirmForget")
        remove.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(backend.removedNetwork, "secured")
        tryCompare(wifi, "selectedNetwork", "")
    }

    function test_wifi_hidden_validation_and_scan() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const backend = createTemporaryObject(wifiStatusFixture, test, { writable: true })
        const wifi = findChild(preview, "wifiPanel")
        wifi.networkStatus = backend
        wifi.open()
        tryCompare(wifi, "opened", true)
        const scan = findChild(wifi.contentItem, "wifiScan")
        scan.forceActiveFocus()
        tryCompare(scan, "activeFocus", true)
        keyClick(Qt.Key_Return)
        compare(backend.scanRequests, 1)
        backend.scanning = false
        const add = findChild(wifi.contentItem, "wifiAddNetwork")
        add.forceActiveFocus()
        keyClick(Qt.Key_Return)
        const name = findChild(wifi.contentItem, "wifiNetworkName")
        tryCompare(name, "activeFocus", true)
        const security = findChild(wifi.contentItem, "wifiHiddenSecurity")
        const secret = findChild(wifi.contentItem, "wifiHiddenPassword")
        const connect = findChild(wifi.contentItem, "wifiHiddenConnect")
        name.text = "á".repeat(17)
        verify(!connect.enabled)
        name.text = "Rede oculta de teste"
        keyClick(Qt.Key_Return)
        tryCompare(secret, "activeFocus", true)
        secret.text = "1234567"
        verify(!connect.enabled)
        secret.text = "a".repeat(64)
        verify(connect.enabled)
        security.currentIndex = 1
        tryCompare(secret, "text", "")
        secret.text = "a".repeat(64)
        verify(!connect.enabled)
        security.currentIndex = 3
        tryCompare(secret, "visible", false)
        connect.forceActiveFocus()
        keyClick(Qt.Key_Return)
        compare(backend.requestedNetwork, "Rede oculta de teste")
        compare(backend.hiddenSecurity, "owe")
        compare(backend.requestedPassword, "")
        verify(!name.enabled)
        backend.busy = false
        keyClick(Qt.Key_Left, Qt.AltModifier)
        tryCompare(add, "activeFocus", true)
        tryCompare(name, "text", "")
    }

    function test_wifi_portal_actions() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const backend = createTemporaryObject(wifiStatusFixture, test)
        backend.connectivity = { state: "partial-portal", portalUrl: "http://portal.invalid/", canCheck: true,
            families: { "4": "portal", "6": "full" } }
        const wifi = findChild(preview, "wifiPanel")
        wifi.networkStatus = backend
        wifi.open()
        tryCompare(wifi, "opened", true)
        const open = findChild(wifi.contentItem, "wifiOpenPortal")
        const check = findChild(wifi.contentItem, "wifiCheckConnectivity")
        const connected = findChild(wifi.contentItem, "wifiConnection")
        const viewport = findChild(wifi.contentItem, "wifiPanelScroll").contentItem
        const bar = findChild(preview, "topBar")
        verify(bar.wifiNeedsLogin)
        tryCompare(open, "activeFocus", true)
        tryCompare(viewport, "contentY", 0)
        tryVerify(() => open.mapToItem(viewport, 0, open.height).y <= viewport.height + 1)
        verify(open.mapToItem(viewport, 0, 0).y < connected.mapToItem(viewport, 0, 0).y)
        keyClick(Qt.Key_Space)
        compare(backend.portalOpens, 1)
        keyClick(Qt.Key_Tab)
        tryCompare(check, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(backend.connectivityChecks, 1)
        verify(!check.enabled)

        backend.connectivity = { state: "disabled", portalUrl: "", canCheck: false }
        tryCompare(open, "visible", false)
        verify(!bar.wifiNeedsLogin)
        compare(findChild(wifi.contentItem, "wifiConnection").detail, "Verificação de internet desativada")
        backend.connectivity = { state: "full", portalUrl: "", canCheck: true }
        backend.checkingConnectivity = false
        wifi.showNetwork("Connected test")
        tryCompare(check, "visible", true)
        verify(check.enabled)
    }

    function test_wifi_primary_action_pointer_contrast() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const wifi = preview.panels.wifi
        wifi.demoConnection = "Visitantes Demo"
        wifi.open()
        tryCompare(wifi, "opened", true)
        const open = findChild(wifi.contentItem, "wifiOpenPortal")
        const previous = Appearance.DesktopTheme.current
        for (const theme of ["lula-light", "oraculo-light", "veredas-light", "lula-dark", "oraculo-dark", "veredas-dark"]) {
            Appearance.DesktopTheme.current = theme
            mouseMove(preview.contentItem, 2, preview.height - 2)
            verify(contrast(open.textColor, open.background.color) >= 4.5, theme + " at rest")
            mouseMove(open, open.width / 2, open.height / 2)
            tryCompare(open, "hovered", true)
            verify(contrast(open.textColor, open.background.color) >= 4.5, theme + " hovered")
            mousePress(open, open.width / 2, open.height / 2)
            tryCompare(open, "down", true)
            verify(contrast(open.textColor, open.background.color) >= 4.5, theme + " pressed")
            mouseRelease(open, open.width / 2, open.height / 2)
            tryCompare(open, "activeFocus", true)
            verify(contrast(open.background.border.color, open.background.color) >= 3, theme + " focus")
        }
        Appearance.DesktopTheme.current = previous
        verify(wifi.demoPortalOpened)
    }

    function test_status_panel_compact_widths() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 700 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        grabImage(preview.contentItem)
        for (const name of ["volumePanel", "monitorPanel", "notificationsPanel", "agentPanel"]) {
            const panel = findChild(preview, name)
            verify(panel, name)
            panel.open()
            tryCompare(panel, "opened", true)
            tryCompare(panel, "width", 320)
            panel.close()
        }
    }

    function test_wireless_compact_dynamic_height() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 800 })
        verify(preview)
        const backend = createTemporaryObject(wifiStatusFixture, test)
        backend.writable = true
        backend.entries = [backend.entries[0]]
        const wifi = findChild(preview, "wifiPanel")
        wifi.networkStatus = backend
        wifi.open()
        tryCompare(wifi, "opened", true)
        tryCompare(wifi, "width", 320)
        tryVerify(() => wifi.panelHeight > 172 && wifi.panelHeight < 300)
        const shortHeight = wifi.panelHeight
        const entries = [backend.entries[0]]
        for (let index = 0; index < 20; index++)
            entries.push({ name: "Test " + index, connected: false, security: "Aberta" })
        backend.entries = entries
        tryCompare(wifi, "panelHeight", 560)
        verify(wifi.panelHeight > shortHeight)
        const viewport = findChild(wifi.contentItem, "wifiPanelScroll").contentItem
        tryVerify(() => viewport.contentHeight > viewport.height)
        backend.entries = [entries[0]]
        tryCompare(wifi, "panelHeight", shortHeight)
    }

    function test_wifi_networkmanager_state() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const backend = createTemporaryObject(wifiStatusFixture, test)
        const wifi = findChild(preview, "wifiPanel")
        wifi.networkStatus = backend
        wifi.open()
        tryCompare(wifi, "opened", true)
        const toggle = findChild(wifi.contentItem, "wifiPanelToggle")
        compare(toggle.checked, true)
        compare(toggle.enabled, false)
        compare(wifi.connectedNetwork, "Connected test")
        compare(wifi.networks.map(entry => entry.name), ["Cached test"])
        wifi.selectedNetwork = "Cached test"
        compare(wifi.selectedEntry.security, "Aberta")
        backend.entries = backend.entries.slice(0, 1)
        tryCompare(wifi, "selectedNetwork", "")

        backend.writable = true
        tryCompare(toggle, "enabled", true)
        wait(50)
        toggle.forceActiveFocus()
        tryCompare(toggle, "activeFocus", true)
        keyClick(Qt.Key_Space)
        tryCompare(toggle, "checked", false)
        keyClick(Qt.Key_Space)
        tryCompare(toggle, "checked", true)

        backend.entries = backend.entries.concat({ name: "Known test", password: true, known: true,
            supported: true, signal: 60, security: "Wpa2Psk" })
        wifi.showNetwork("Known test")
        compare(wifi.enteringPassword, false)
        const knownAction = findChild(wifi.contentItem, "wifiNetworkAction")
        knownAction.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(backend.requestedNetwork, "Known test")
        compare(backend.requestedPassword, "")
        compare(backend.busy, true)
        backend.message = "Authentication failed"
        backend.retryPassword = true
        backend.busy = false
        tryCompare(wifi, "enteringPassword", true)
        tryCompare(findChild(wifi.contentItem, "wifiPassword"), "error", true)
        wifi.showOverview()
        backend.retryPassword = false
        backend.message = ""
        backend.entries = backend.entries.filter(entry => entry.name !== "Known test")

        backend.entries = backend.entries.concat({ name: "Secured test", password: true,
            supported: true, signal: 55, security: "Wpa2Psk" })
        wifi.showNetwork("Secured test")
        const action = findChild(wifi.contentItem, "wifiNetworkAction")
        const password = findChild(wifi.contentItem, "wifiPassword")
        tryCompare(password, "activeFocus", true)
        compare(password.echoMode, TextInput.Password)
        compare(action.enabled, false)
        password.text = "fixture-password"
        tryCompare(action, "enabled", true)
        verify(waitForRendering(wifi.contentItem))
        const heightBefore = wifi.panelHeight
        keyClick(Qt.Key_Return)
        compare(backend.requestedNetwork, "Secured test")
        compare(backend.requestedPassword, "fixture-password")
        compare(password.text, "")
        compare(password.visible, true)
        compare(password.enabled, false)
        compare(action.text, "Conectando…")
        backend.message = "Authentication failed"
        backend.retryPassword = true
        backend.busy = false
        tryCompare(password, "enabled", true)
        tryCompare(password, "activeFocus", true)
        compare(password.error, true)
        compare(wifi.statusMessage, "")
        tryCompare(wifi, "panelHeight", heightBefore)
        verify(password.placeholderText.includes("senha"))
        keyClick(Qt.Key_N)
        compare(password.error, false)
        password.text = "new-password"
        compare(wifi.statusMessage, "")
        const reveal = findChild(password, "wifiPasswordReveal")
        mouseClick(reveal, reveal.width / 2, reveal.height / 2)
        compare(password.echoMode, TextInput.Normal)
        keyClick(Qt.Key_Return)
        compare(backend.requestedPassword, "new-password")
        compare(password.text, "")
        compare(password.echoMode, TextInput.Password)
        backend.busy = false
        backend.entries = backend.entries.map(entry => entry.name === "Secured test"
            ? Object.assign({}, entry, { connected: true }) : Object.assign({}, entry, { connected: false }))
        tryCompare(wifi, "enteringPassword", false)

        backend.enabled = false
        backend.hardwareEnabled = false
        backend.writable = false
        tryCompare(wifi, "disabledMessage", "Bloqueio de hardware ativo.")
        backend.available = false
        tryCompare(wifi, "radioEnabled", false)
        compare(wifi.disabledTitle, "Wi-Fi indisponível")
        compare(wifi.disabledMessage, "Nenhum adaptador disponível.")
        compare(toggle.enabled, false)
        wifi.backendLoadFailed = true
        compare(wifi.disabledMessage, "Integração com NetworkManager indisponível.")
    }

    Component {
        id: bluetoothStatusFixture

        QtObject {
            property bool available: true
            property bool enabled: true
            property bool writable: false
            property bool busy: false
            property string prompt
            property string code
            property string pairingDevice
            property string lastAction
            property string lastPin
            property var entries: [
                { name: "Connected test", connected: true },
                { name: "Known test", connected: false }
            ]

            function deviceAction(id, action) {
                lastAction = action + " " + id
                pairingDevice = id
                prompt = "confirm"
                code = "012345"
            }
            function answer(accept, code) {
                lastAction = accept ? "confirmed" : "rejected"
                lastPin = code
                pairingDevice = ""
                prompt = ""
            }
        }
    }

    function test_bluetooth_bluez_state() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const backend = createTemporaryObject(bluetoothStatusFixture, test)
        const bluetooth = findChild(preview, "bluetoothPanel")
        bluetooth.bluetoothStatus = backend
        bluetooth.open()
        tryCompare(bluetooth, "opened", true)
        const toggle = findChild(bluetooth.contentItem, "bluetoothPanelToggle")
        compare(toggle.checked, true)
        compare(toggle.enabled, false)
        compare(findChild(bluetooth.contentItem, "bluetoothScan").visible, false)
        compare(bluetooth.deviceGroups.map(group => group.title), ["Conhecidos"])
        compare(bluetooth.deviceGroups[0].devices.map(device => device.name), ["Connected test", "Known test"])
        compare(bluetooth.connectedCount, 1)
        mouseClick(toggle, toggle.width / 2, toggle.height / 2)
        compare(bluetooth.radioEnabled, true)

        backend.writable = true
        const deviceName = "<b>Teclado da bancada com perfil longo</b>"
        backend.entries = backend.entries.concat([
            { id: "fixture-A", name: deviceName, known: false },
            { id: "fixture-B", name: deviceName, known: false }
        ])
        bluetooth.showDevice("fixture-B")
        const title = findChild(bluetooth.contentItem, "bluetoothPanelTitle")
        const titleLabel = title.children.find(child => child.text === deviceName)
        const back = findChild(bluetooth.contentItem, "bluetoothPanelBack")
        verify(titleLabel)
        tryCompare(titleLabel, "lineCount", 2)
        compare(titleLabel.textFormat, Text.PlainText)
        verify(back.visible && back.activeFocus)
        const pair = findChild(bluetooth.contentItem, "bluetoothDeviceAction")
        pair.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(backend.lastAction, "pair fixture-B")
        const accept = findChild(bluetooth.contentItem, "bluetoothPairingAccept")
        const decline = findChild(bluetooth.contentItem, "bluetoothPairingDecline")
        tryCompare(decline, "activeFocus", true)
        verify(!pair.visible)
        keyClick(Qt.Key_Right)
        tryCompare(accept, "activeFocus", true)
        keyClick(Qt.Key_Space)
        compare(backend.lastAction, "confirmed")
        tryCompare(pair, "activeFocus", true)

        backend.pairingDevice = "fixture-B"
        backend.prompt = "confirm"
        tryCompare(decline, "activeFocus", true)
        bluetooth.showDevice("fixture-A")
        compare(bluetooth.prompt, "")
        verify(!accept.visible && back.activeFocus)
        bluetooth.showDevice("fixture-B")
        tryCompare(decline, "activeFocus", true)
        keyClick(Qt.Key_Return)
        compare(backend.lastAction, "rejected")
        tryCompare(pair, "activeFocus", true)

        backend.pairingDevice = "fixture-B"
        backend.prompt = "passkey"
        const pin = findChild(bluetooth.contentItem, "bluetoothPairingPin")
        tryCompare(pin, "activeFocus", true)
        pin.text = "12a"
        verify(!accept.enabled)
        pin.text = "012345"
        keyClick(Qt.Key_Return)
        compare(backend.lastPin, "012345")
        compare(backend.lastAction, "confirmed")
        compare(pin.text, "")
        tryCompare(pair, "activeFocus", true)

        backend.pairingDevice = "fixture-B"
        backend.prompt = "display"
        tryCompare(pair, "activeFocus", true)
        compare(pair.text, "Cancelar pareamento")
        verify(!accept.visible)
        backend.prompt = ""
        backend.pairingDevice = ""

        backend.entries = [{ name: "Connected test", connected: false }]
        tryCompare(bluetooth, "connectedCount", 0)
        compare(bluetooth.deviceGroups.map(group => group.title), ["Conhecidos"])
        backend.entries = []
        tryCompare(findChild(bluetooth.contentItem, "bluetoothEmpty"), "visible", true)

        backend.enabled = false
        tryCompare(toggle, "checked", false)
        compare(bluetooth.disabledTitle, "Bluetooth desativado")
        backend.available = false
        backend.writable = false
        tryCompare(bluetooth, "disabledTitle", "Bluetooth indisponível")
        compare(toggle.enabled, false)
    }

    function test_bluetooth_keyboard_identity_and_forget() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")), test,
                                              { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bluetooth = preview.panels.bluetooth
        bluetooth.demoDevices = [
            { id: "known", name: "Fones do escritório", state: "connected", battery: 78 },
            { id: "nearby", name: "Teclado", state: "available" }
        ]
        bluetooth.open()
        tryCompare(bluetooth, "opened", true)
        tryVerify(() => findChild(bluetooth.contentItem, "bluetoothDevice-Fones do escritório") !== null)
        const known = findChild(bluetooth.contentItem, "bluetoothDevice-Fones do escritório")
        known.forceActiveFocus()
        bluetooth.demoDevices = [{ id: "known", name: "Fones do escritório", state: "connected", battery: 60 },
                                 bluetooth.demoDevices[1]]
        tryCompare(known, "trailing", "60%")
        verify(known.activeFocus)
        keyClick(Qt.Key_Down)
        const nearby = findChild(bluetooth.contentItem, "bluetoothDevice-Teclado")
        tryCompare(nearby, "activeFocus", true)
        bluetooth.demoDevices = [bluetooth.demoDevices[0], { id: "nearby", name: "Teclado", state: "paired" }]
        tryVerify(() => findChild(bluetooth.contentItem, "bluetoothDevice-Teclado").activeFocus)
        keyClick(Qt.Key_Return)
        tryCompare(bluetooth, "selectedName", "nearby")
        const forget = findChild(bluetooth.contentItem, "bluetoothForget")
        const keep = findChild(bluetooth.contentItem, "bluetoothKeep")
        const remove = findChild(bluetooth.contentItem, "bluetoothConfirmForget")
        forget.forceActiveFocus()
        keyClick(Qt.Key_Return)
        tryCompare(keep, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        tryCompare(forget, "activeFocus", true)
        compare(bluetooth.demoDevices.length, 2)
        keyClick(Qt.Key_Return)
        tryCompare(keep, "activeFocus", true)
        keyClick(Qt.Key_Right)
        tryCompare(remove, "activeFocus", true)
        keyClick(Qt.Key_Return)
        tryCompare(bluetooth, "selectedName", "")
        compare(bluetooth.demoDevices.map(device => device.id), ["known"])
        verify(bluetooth.opened)

        bluetooth.showDevice("known")
        bluetooth.requestForget()
        tryCompare(keep, "activeFocus", true)
        bluetooth.radioEnabled = false
        compare(bluetooth.confirmingForget, false)
        keyClick(Qt.Key_Escape)
        tryCompare(bluetooth, "visible", false)
    }

    function test_status_icon_right_click() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 500 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const statuses = bar.statusButtons
        const quickActions = []
        const panels = []
        bar.quickActionRequested.connect(name => quickActions.push(name))
        bar.panelRequested.connect(name => panels.push(name))
        bar.quickActionAvailable = { wifi: true, bluetooth: true, volume: true }

        for (const name of ["wifi", "bluetooth", "volume", "monitor"]) {
            const icon = statuses.children.find(item => item.objectName === name)
            mouseClick(icon, icon.width / 2, icon.height / 2, Qt.RightButton)
        }
        compare(quickActions, ["wifi", "bluetooth", "volume"])
        compare(panels, [])

        const wifi = statuses.children.find(item => item.objectName === "wifi")
        bar.quickActionAvailable = { wifi: false }
        mouseClick(wifi, wifi.width / 2, wifi.height / 2, Qt.RightButton)
        compare(quickActions.length, 3)
        mouseClick(wifi, wifi.width / 2, wifi.height / 2, Qt.LeftButton)
        compare(panels, ["wifi"])
    }

    function test_status_tooltip_text_fits() {
        const component = Qt.createComponent(Qt.resolvedUrl("../StatusTooltip.qml"))
        compare(component.status, Component.Ready, component.errorString())
        for (const message of ["50%", "Synthetic_5G", "Rede de exemplo 12345678901234567"]) {
            const hint = createTemporaryObject(component, test, { fontFamily: "IBM Plex Sans", message: message, maximumWidth: 280 })
            verify(hint)
            // PanelWindow allocates integer logical pixels; model its rounding.
            hint.width = Qt.binding(() => Math.floor(hint.implicitWidth))
            hint.height = Qt.binding(() => Math.floor(hint.implicitHeight))
            const label = findChild(hint, "statusTooltipText")
            tryCompare(label, "lineCount", 1)
            verify(label.paintedWidth <= label.width + 0.01, message)
            verify(label.paintedHeight <= hint.height - 16 + 0.01, message)
            compare(label.truncated, false)
        }
        const longHint = createTemporaryObject(component, test, {
            fontFamily: "IBM Plex Sans", message: "Uma rede de exemplo com um nome longo ".repeat(5), maximumWidth: 160
        })
        verify(longHint)
        longHint.width = Qt.binding(() => Math.floor(longHint.implicitWidth))
        longHint.height = Qt.binding(() => Math.floor(longHint.implicitHeight))
        const longLabel = findChild(longHint, "statusTooltipText")
        tryVerify(() => longLabel.lineCount > 3)
        verify(longHint.width <= 160)
        verify(longLabel.paintedWidth <= longLabel.width + 0.01)
        verify(longLabel.paintedHeight <= longHint.height - 16 + 0.01)
        compare(longLabel.truncated, false)
        longHint.height = 36
        verify(longLabel.paintedHeight > longHint.height)
        compare(longLabel.y, 8)
    }

    function test_status_tooltip_hover() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 500 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const statuses = findChild(preview, "statusItems")
        const wifi = statuses.children.find(item => item.objectName === "wifi")
        const bluetooth = statuses.children.find(item => item.objectName === "bluetooth")
        const hint = findChild(preview, "statusTooltip")
        const label = findChild(hint, "statusTooltipText")
        mouseMove(wifi, wifi.width / 2, wifi.height / 2)
        tryCompare(bar, "hoveredStatusItem", wifi)
        compare(hint.visible, false)
        tryCompare(hint, "visible", true, 1500)
        compare(label.text, "Rede Demo 5G")
        compare(label.textFormat, Text.PlainText)
        verify(hint.y >= bar.height && hint.x >= 8 && hint.x + hint.width <= preview.width - 8)
        const focusBefore = preview.activeFocusItem
        bar.wifiState = "off"
        tryCompare(label, "text", "Wi-Fi desligado")
        compare(preview.activeFocusItem, focusBefore)
        bar.wifiState = "connected"
        bar.wifiNetworkName = "<b>Rede Demo</b>"
        tryCompare(label, "text", "<b>Rede Demo</b>")
        bar.wifiNetworkName = ""
        tryCompare(label, "text", wifi.Accessible.description)
        const volume = statuses.children.find(item => item.objectName === "volume")
        bar.audioState = "available"
        bar.audioLevel = 67.6
        compare(volume.tooltipText, "68%")
        bar.audioMuted = true
        compare(volume.tooltipText, "68%")
        bar.audioState = "unavailable"
        compare(volume.tooltipText, volume.Accessible.description)
        mouseMove(bluetooth, bluetooth.width / 2, bluetooth.height / 2)
        tryCompare(bar, "hoveredStatusItem", bluetooth)
        compare(hint.visible, false)
        tryCompare(hint, "visible", true, 1500)
        compare(label.text, bluetooth.Accessible.description)
        preview.width = 320
        tryCompare(bar, "width", 320)
        verify(hint.x >= 8 && hint.x + hint.width <= preview.width - 8)
        preview.togglePanel("bluetooth")
        tryCompare(hint, "visible", false)
        preview.togglePanel("bluetooth")
        const tray = findChild(preview, "systemTray")
        mouseMove(tray, tray.width / 2, tray.height / 2)
        tryCompare(bar, "hoveredStatusItem", tray)
        compare(bar.hoveredStatusText, tray.Accessible.description)
        const bell = statuses.children.find(item => item.objectName === "notifications")
        mouseMove(bell, bell.width / 2, bell.height / 2)
        tryCompare(bar, "hoveredStatusItem", null)
        wait(650)
        compare(hint.visible, false)
        mouseClick(bell, bell.width / 2, bell.height / 2)
        const notifications = findChild(preview, "notificationsPanel")
        tryCompare(notifications, "opened", true)
        notifications.close()
        mouseMove(preview.contentItem, 10, preview.height - 10)
        compare(hint.visible, false)
    }

    function test_bar_status_states() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 700 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const statuses = findChild(preview, "statusItems")
        const byName = name => statuses.children.find(item => item.objectName === name)
        const wifi = byName("wifi"), bluetooth = byName("bluetooth"), volume = byName("volume")
        const notifications = byName("notifications"), monitor = byName("monitor"), ai = byName("ai")
        const originalMonitor = monitor.text, originalAi = ai.text
        bar.wifiState = "connected"
        for (const [strength, bars] of [[0, 1], [25, 1], [26, 2], [50, 2], [51, 3], [75, 3], [76, 4], [100, 4]]) {
            bar.wifiStrength = strength
            compare(bar.wifiBars, bars)
            verify(findChild(wifi, "wifiSignal").visible)
            verify(wifi.Accessible.description.includes(String(strength)))
        }
        bar.wifiStrength = -1
        verify(findChild(wifi, "wifiSignal").visible)
        verify(wifi.Accessible.description.includes("desconhecido"))
        bar.wifiState = "disconnected"
        compare(findChild(wifi, "statusMarker").text, "!")
        verify(findChild(wifi, "statusMarker").visible)
        bar.wifiState = "off"
        compare(wifi.text, "")
        verify(findChild(wifi, "wifiSignal").visible)
        verify(wifi.Accessible.description.includes("desligado"))
        bar.wifiState = "unavailable"
        verify(findChild(wifi, "wifiSignal").visible)
        compare(findChild(wifi, "statusMarker").text, "?")
        bar.bluetoothState = "connected"
        verify(findChild(bluetooth, "statusDot").visible)
        bar.bluetoothState = "disconnected"
        verify(!findChild(bluetooth, "statusDot").visible)
        bar.bluetoothState = "off"
        compare(bluetooth.text, "\ue1a9")
        bar.audioState = "available"
        bar.audioMuted = false
        for (const [level, bars] of [[0, 0], [1, 1], [33, 1], [34, 2], [66, 2], [67, 3], [100, 3]]) {
            bar.audioLevel = level
            compare(bar.volumeBars, bars)
            compare(findChild(volume, "volumeLevels").visible, bars > 0)
        }
        bar.audioMuted = true
        compare(volume.text, "\ue04f")
        verify(!findChild(volume, "volumeLevels").visible)
        bar.notificationCount = 1
        verify(findChild(notifications, "statusDot").visible)
        verify(notifications.Accessible.description.includes("ativas"))
        bar.notificationsMuted = true
        compare(notifications.text, "\ue7f6")
        bar.notificationCount = 0
        verify(!findChild(notifications, "statusDot").visible)
        bar.trayCount = 1
        verify(findChild(preview, "trayStateDot").visible)
        bar.trayCount = 0
        verify(!findChild(preview, "trayStateDot").visible)
        compare(monitor.text, originalMonitor)
        compare(ai.text, originalAi)
        preview.width = 500
        tryCompare(bar, "compact", true)
        bar.wifiState = "connected"
        bar.wifiStrength = 72
        const signal = findChild(wifi, "wifiSignal")
        verify(signal.visible && signal.width <= wifi.width)
    }

    function test_bar_focus_and_panel_selection() {
        const preview = createTemporaryObject(Qt.createComponent(Qt.resolvedUrl("../main.qml")),
                                              test, { width: 320, height: 480 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        bar.menuButton.forceActiveFocus()
        verify(findChild(bar.menuButton, "barPanelFocus").visible)
        keyClick(Qt.Key_Return)
        tryCompare(bar, "activePanel", "archMenu")
        verify(findChild(bar.menuButton, "barPanelMarker").visible)
        keyClick(Qt.Key_Escape)
        tryCompare(bar, "activePanel", "")

        const wifi = bar.statusButtons.children.find(item => item.objectName === "wifi")
        const bluetooth = bar.statusButtons.children.find(item => item.objectName === "bluetooth")
        wifi.forceActiveFocus()
        const focus = findChild(wifi, "barPanelFocus")
        const marker = findChild(wifi, "barPanelMarker")
        verify(focus.visible)
        verify(!marker.visible)
        mouseMove(bluetooth)
        verify(focus.visible)
        verify(!findChild(bluetooth, "barPanelMarker").visible)
        keyClick(Qt.Key_Return)
        tryCompare(preview.panels.wifi, "opened", true)
        verify(!focus.visible)
        verify(marker.visible)
        keyClick(Qt.Key_Escape)
        tryCompare(preview.panels.wifi, "visible", false)
        tryCompare(focus, "visible", true)
        verify(!marker.visible)
    }

    function test_workspace_states_and_wheel() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 500 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const list = findChild(preview, "workspaces")
        bar.activeWorkspace = 2
        bar.occupiedWorkspaces = [2, 4, 7]
        bar.urgentWorkspaces = [4]
        tryVerify(() => list.itemAtIndex(3) !== null)
        const active = list.itemAtIndex(1)
        const urgent = list.itemAtIndex(3)
        const marker = list.selectionMarker
        const activeLine = findChild(marker, "workspaceActiveLine")
        const urgentLine = findChild(urgent, "workspaceOccupiedLine")
        const activeOccupiedLine = findChild(active, "workspaceOccupiedLine")
        verify(marker?.visible)
        tryCompare(marker, "x", active.x)
        verify(activeLine.visible)
        compare(activeLine.height, 3)
        compare(activeLine.width, active.width)
        compare(String(activeLine.color), String(bar.activeColor))
        verify(!activeOccupiedLine.visible)
        verify(urgentLine.visible)
        compare(urgentLine.height, 2)
        compare(urgentLine.width, urgent.width)
        compare(String(urgentLine.color), String(urgent.color))
        verify(!findChild(list.itemAtIndex(0), "workspaceOccupiedLine").visible)
        bar.occupiedWorkspaces = [1, 2, 4, 7]
        const firstLine = findChild(list.itemAtIndex(0), "workspaceOccupiedLine")
        verify(firstLine.visible)
        compare(firstLine.width, list.itemAtIndex(0).width)
        compare(firstLine.mapToItem(list.contentItem, firstLine.width, 0).x,
                activeLine.mapToItem(list.contentItem, 0, 0).x)
        compare(urgent.color, Appearance.DesktopTheme.colors.error)
        mouseWheel(list, list.width / 2, list.height / 2, 0, -120, Qt.NoButton, Qt.NoModifier)
        tryCompare(bar, "activeWorkspace", 3)
        compare(list.selectionMarker, marker)
        tryCompare(marker, "x", list.itemAtIndex(2).x)
        verify(activeLine.visible) // The selected workspace is empty.
        verify(activeOccupiedLine.visible)
        compare(activeOccupiedLine.height, 2)
        compare(firstLine.mapToItem(list.contentItem, firstLine.width, 0).x,
                activeOccupiedLine.mapToItem(list.contentItem, 0, 0).x)
        verify(!findChild(list.itemAtIndex(2), "workspaceOccupiedLine").visible)
        mouseWheel(list, list.width / 2, list.height / 2, 0, 120, Qt.NoButton, Qt.NoModifier)
        tryCompare(bar, "activeWorkspace", 2)
        mouseMove(urgent, urgent.width / 2, urgent.height / 2)
        compare(bar.hoveredStatusItem, null)
        bar.activeWorkspace = 4
        tryCompare(marker, "x", urgent.x)
        verify(!urgentLine.visible)
        compare(String(urgent.color), String(bar.activeColor))
        compare(String(activeLine.color), String(bar.activeColor))
        bar.occupiedWorkspaces = [1, 2, 10]
        bar.activeWorkspace = 10
        tryVerify(() => list.itemAtIndex(5) !== null && list.itemAtIndex(5).text === "10")
        tryVerify(() => !!list.selectionMarker && list.selectionMarker.x === list.itemAtIndex(5).x)
        compare(list.itemAtIndex(1), active)
        compare(list.selectionMarker, marker)
        verify(findChild(list.selectionMarker, "workspaceActiveLine").visible)
        verify(!findChild(list.itemAtIndex(5), "workspaceOccupiedLine").visible)
    }

    function test_workspace_cursor_remains_visible_after_compact_reflow() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        const preview = createTemporaryObject(component, test, { width: 1100, height: 380 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const workspaces = findChild(preview, "workspaces")
        bar.occupiedWorkspaces = [2, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 105, 123]
        bar.activeWorkspace = 123
        tryVerify(() => workspaces.currentItem?.text === "123")
        compare(workspaces.currentIndex, workspaces.count - 1)

        function fullyVisible(index) {
            const item = workspaces.itemAtIndex(index)
            if (!item || item.contentWidth > item.width)
                return false
            const left = item.mapToItem(workspaces, 0, 0).x
            return left >= -0.5 && left + item.width <= workspaces.width + 0.5
        }

        preview.width = 320
        tryCompare(bar, "width", 320)
        tryVerify(() => fullyVisible(workspaces.currentIndex))
        bar.recordingActive = true
        bar.powerInfo = { percent: 72, awake: true }
        bar.twelveHourClock = true
        tryVerify(() => fullyVisible(workspaces.currentIndex))
        const activity = findChild(bar, "activityIndicators")
        verify(workspaces.x + workspaces.width < activity.x)

        workspaces.itemAtIndex(workspaces.currentIndex).forceActiveFocus()
        keyClick(Qt.Key_Home)
        tryVerify(() => fullyVisible(0) && workspaces.itemAtIndex(0).activeFocus)
        keyClick(Qt.Key_Right)
        tryVerify(() => fullyVisible(1) && workspaces.itemAtIndex(1).activeFocus)
        compare(bar.activeWorkspace, 123)
        keyClick(Qt.Key_Space)
        tryCompare(bar, "activeWorkspace", 2)
        keyClick(Qt.Key_End)
        tryVerify(() => fullyVisible(workspaces.count - 1) && workspaces.itemAtIndex(workspaces.count - 1).activeFocus)
        keyClick(Qt.Key_Return)
        tryCompare(bar, "activeWorkspace", 123)
    }

    function test_workspace_activation() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 320, height: 220 })
        verify(preview)
        preview.requestActivate()
        tryCompare(preview, "active", true)
        const bar = findChild(preview, "topBar")
        const workspaces = findChild(preview, "workspaces")
        tryCompare(bar, "width", 320)
        tryVerify(() => workspaces.itemAtIndex(5) !== null)

        const empty = workspaces.itemAtIndex(2)
        compare(empty.Accessible.role, Accessible.Button)
        compare(empty.Accessible.name, "Workspace 3")
        compare(empty.Accessible.checked, false)
        mouseClick(empty)
        tryCompare(bar, "activeWorkspace", 3)
        compare(empty.Accessible.checked, true)
        compare(empty.color, bar.activeColor)
        const compactSelected = findChild(workspaces.selectionMarker, "workspaceActiveLine")
        verify(compactSelected.visible)
        compare(compactSelected.height, 3)
        compare(compactSelected.width, empty.width)
        const compactOccupied = findChild(workspaces.itemAtIndex(1), "workspaceOccupiedLine")
        verify(compactOccupied.visible)
        compare(compactOccupied.height, 2)
        compare(compactOccupied.width, workspaces.itemAtIndex(1).width)
        verify(!findChild(empty, "workspaceOccupiedLine").visible)
        compare(bar.occupiedWorkspaces, [2, 4, 7])

        const occupied = workspaces.itemAtIndex(5)
        occupied.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(bar, "activeWorkspace", 7)
        compare(workspaces.itemAtIndex(2).color, bar.emptyColor)
        compare(occupied.Accessible.checked, true)

        workspaces.itemAtIndex(0).Accessible.pressAction()
        tryCompare(bar, "activeWorkspace", 1)
        compare(bar.visibleWorkspaces, [1, 2, 3, 4, 5, 7])
    }

    function test_bar_contrast_all_paired_themes() {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: 1100, height: 620 })
        verify(preview)
        const bar = findChild(preview, "topBar")
        const date = findChild(preview, "clockDate")
        const logo = findChild(preview, "archLogo")
        const awake = findChild(preview, "stayAwakeIndicator")
        const quiet = findChild(preview, "doNotDisturbIndicator")
        const recording = findChild(preview, "recordingIndicatorDot")
        const workspaces = findChild(preview, "workspaces")
        bar.activeWorkspace = 2
        bar.occupiedWorkspaces = [1, 2]
        const original = Appearance.DesktopTheme.current
        for (const name of ["lula-light", "oraculo-light", "veredas-light", "lula-dark", "oraculo-dark", "veredas-dark"]) {
            Appearance.DesktopTheme.current = name
            const background = Qt.color(Appearance.DesktopTheme.colors.bar)
            const selected = Qt.color(Appearance.DesktopTheme.colors.selected)
            for (const text of [date.color, logo.color, awake.indicatorColor, recording.color, quiet.color,
                                bar.foreground, bar.emptyColor, bar.activeColor])
                verify(contrast(text, background) >= 4.49, name + " bar " + text)
            verify(contrast(bar.activeColor, selected) >= 4.49, name + " selected workspace")
            tryVerify(() => workspaces.itemAtIndex(0) !== null)
            compare(workspaces.itemAtIndex(0).opacity, 1)
            compare(String(findChild(workspaces.itemAtIndex(0), "workspaceOccupiedLine").color), String(bar.emptyColor))
            compare(String(findChild(workspaces.selectionMarker, "workspaceActiveLine").color), String(bar.activeColor))
            compare(String(date.color), String(bar.emptyColor))
            compare(String(recording.color), String(awake.indicatorColor))
        }
        Appearance.DesktopTheme.current = original
    }

    function test_preview(data) {
        const component = Qt.createComponent(Qt.resolvedUrl("../main.qml"))
        compare(component.status, Component.Ready, component.errorString())
        const preview = createTemporaryObject(component, test, { width: data.width, height: 300 })
        verify(preview)
        const bar = findChild(preview, "topBar")
        const workspaces = findChild(preview, "workspaces")
        const clock = findChild(preview, "dateTime")
        const time = findChild(preview, "clockTime")
        const awake = findChild(preview, "stayAwakeIndicator")
        const quiet = findChild(preview, "doNotDisturbIndicator")
        const recording = findChild(preview, "recordingIndicator")
        const activity = findChild(preview, "activityIndicators")
        const resourceIcon = findChild(preview, "resources")
        bar.powerInfo = { awake: false }
        tryCompare(bar, "width", data.width)
        tryVerify(() => Math.abs(clock.x + clock.width / 2 - bar.width / 2) <= 1)
        verify(!awake.visible)
        verify(!quiet.visible)
        verify(!recording.visible)
        const clockX = clock.x
        function checkClockSpacing() {
            fuzzyCompare(clock.x - (activity.x + activity.width), bar.clockStatusGap, 0.1)
            fuzzyCompare(resourceIcon.x - (clock.x + clock.width), bar.clockStatusGap, 0.1)
            fuzzyCompare(activity.y + activity.height / 2, resourceIcon.y + resourceIcon.height / 2, 0.1)
            fuzzyCompare(clock.x, clockX, 0.1)
        }
        bar.powerInfo = { awake: true }
        tryCompare(awake, "visible", true)
        tryCompare(activity, "width", resourceIcon.width)
        compare(awake.width, resourceIcon.width)
        checkClockSpacing()
        bar.recordingActive = true
        tryCompare(recording, "visible", true)
        tryCompare(activity, "width", 2 * resourceIcon.width + bar.clockStatusGap)
        compare(recording.width, resourceIcon.width)
        fuzzyCompare(recording.x - (awake.x + awake.width), bar.clockStatusGap, 0.1)
        checkClockSpacing()
        verify(workspaces.x + workspaces.width <= activity.x)
        compare(String(awake.indicatorColor), "#e4e3e8")
        compare(String(findChild(preview, "recordingIndicatorDot").color), "#e4e3e8")
        const originalTheme = Appearance.DesktopTheme.current
        Appearance.DesktopTheme.current = originalTheme === "lula-dark" ? "oraculo-dark" : "lula-dark"
        compare(String(awake.indicatorColor), "#e4e3e8")
        compare(String(findChild(preview, "recordingIndicatorDot").color), "#e4e3e8")
        Appearance.DesktopTheme.current = originalTheme
        preview.panels.notifications.fixtureQuiet = true
        tryCompare(quiet, "visible", true)
        tryCompare(activity, "width", 3 * resourceIcon.width + 2 * bar.clockStatusGap)
        compare(quiet.width, resourceIcon.width)
        compare(quiet.color, awake.indicatorColor)
        fuzzyCompare(quiet.x - (awake.x + awake.width), bar.clockStatusGap, 0.1)
        fuzzyCompare(recording.x - (quiet.x + quiet.width), bar.clockStatusGap, 0.1)
        checkClockSpacing()
        verify(workspaces.x + workspaces.width <= activity.x)
        verify(workspaces.currentItem !== null)
        bar.powerInfo = { awake: false }
        tryCompare(awake, "visible", false)
        tryCompare(activity, "width", 2 * resourceIcon.width + bar.clockStatusGap)
        checkClockSpacing()
        bar.recordingActive = false
        tryCompare(activity, "width", resourceIcon.width)
        checkClockSpacing()
        mouseMove(quiet)
        tryCompare(bar, "hoveredStatusText", "Não perturbe ativo")
        tryCompare(bar, "statusTooltipReady", true)
        preview.panels.notifications.fixtureQuiet = false
        tryCompare(quiet, "visible", false)
        tryCompare(bar, "hoveredStatusText", "")
        tryCompare(activity, "visible", false)
        fuzzyCompare(clock.x, clockX, 0.1)
        const date = findChild(preview, "clockDate")
        const statuses = findChild(preview, "statusItems")
        const tray = findChild(preview, "systemTray")
        const trayGlyph = findChild(preview, "trayGlyph")
        const arch = findChild(preview, "archLogo")
        tryCompare(bar, "width", data.width)
        tryCompare(bar, "textFamily", preview.monoAvailable ? "IBM Plex Mono" : "IBM Plex Sans")
        compare(bar.height, 34)
        compare(bar.radius, 0)
        compare(time.text, "23:27")
        compare(date.text, bar.compact ? "Qui." : "Quinta-feira")
        verify(date.x + date.width < time.x)
        compare(arch.text, "\uf303")
        if (bar.nerdFontAvailable)
            tryCompare(arch.fontInfo, "family", "Symbols Nerd Font Mono")
        compare(arch.x, bar.horizontalInset)
        verify(arch.x + arch.width < workspaces.x)
        const roles = statuses.children.filter(item => item.width > 0)
        compare(roles.map(item => item.objectName), ["systemTray", "ai", "notifications", "wifi", "bluetooth", "volume", "monitor"])
        for (const item of roles.slice(1)) {
            tryCompare(item.font, "family", item.objectName === "resources" ? "Symbols Nerd Font Mono" : "Material Symbols Rounded")
            verify(item.implicitWidth > 0 || (item.objectName === "wifi" && findChild(item, "wifiSignal").visible))
        }
        compare(resourceIcon.font.family, bar.iconFamily)
        verify(resourceIcon.x >= clock.x + clock.width)
        verify(resourceIcon.x + resourceIcon.width <= statuses.x)
        bar.powerInfo = { awake: false, percent: 72 }
        const batteryIcon = statuses.children.find(item => item.objectName === "energy")
        tryCompare(batteryIcon, "visible", true)
        compare(statuses.children.filter(item => item.width > 0).slice(-1)[0].objectName, "energy")
        bar.twelveHourClock = true
        tryVerify(() => resourceIcon.x + resourceIcon.width <= statuses.x)
        bar.twelveHourClock = false
        bar.powerInfo = { awake: false }
        tryCompare(batteryIcon, "visible", false)
        compare(trayGlyph.text, "<")
        tryCompare(workspaces, "count", 6)
        compare(Array.from(bar.visibleWorkspaces), [1, 2, 3, 4, 5, 7])
        verify(workspaces.x + workspaces.width < clock.x)
        verify(clock.x + clock.width < statuses.x)
        fuzzyCompare(clock.x + clock.width / 2, bar.width / 2, 1)
        tryVerify(() => workspaces.itemAtIndex(3) !== null)
        compare(workspaces.itemAtIndex(0).color, bar.emptyColor)
        compare(workspaces.itemAtIndex(1).color, bar.activeColor)
        compare(workspaces.itemAtIndex(3).color, bar.occupiedColor)

        mouseMove(tray, tray.width / 2, tray.height / 2)
        tryCompare(trayGlyph.anchors, "horizontalCenterOffset", -3)
        mouseMove(clock, clock.width / 2, clock.height / 2)
        tryCompare(trayGlyph.anchors, "horizontalCenterOffset", 0)
        mouseClick(clock, clock.width / 2, clock.height / 2)
        const calendar = findChild(preview, "calendarPanel")
        tryCompare(calendar, "opened", true)
        compare(date.color, time.color)
        verify(contrast(time.color, Qt.color(Appearance.DesktopTheme.colors.selected)) >= 4.49)
        keyClick(Qt.Key_Escape)
        tryCompare(calendar, "visible", false)
        compare(String(date.color), String(bar.emptyColor))
        compare(time.color, bar.foreground)
        clock.forceActiveFocus()
        compare(String(date.color), String(bar.emptyColor))
        compare(time.color, bar.foreground)
        verify(findChild(bar, "clockFocusOutline").visible)
        keyClick(Qt.Key_Return)
        tryCompare(calendar, "opened", true)
        keyClick(Qt.Key_Escape)
        tryCompare(calendar, "visible", false)
        keyClick(Qt.Key_T)
        compare(time.text, "11:27 PM")
        tryVerify(() => time.x === date.width + time.parent.spacing)
        tryCompare(clock, "width", time.width + date.width + time.parent.spacing + 2 * clock.labelInset)
        if (clock.x + clock.width / 2 < bar.width / 2 - 1)
            fuzzyCompare(resourceIcon.x + resourceIcon.width, statuses.x - Appearance.ShellStyle.rowGap, 1)
        else
            fuzzyCompare(clock.x + clock.width / 2, bar.width / 2, 1)
        verify(resourceIcon.x + resourceIcon.width <= statuses.x, "Resource and status groups overlap in 12-hour mode")
        verify(workspaces.x + workspaces.width <= clock.x, "Workspaces and 12-hour clock overlap")
        verify(workspaces.width >= workspaces.count * workspaces.cellWidth, "sample workspaces are clipped in 12-hour mode")
        bar.clockDate = new Date(2026, 11, 3, 9, 5)
        compare(time.text, "9:05 AM")
        bar.clockDate = new Date(2026, 11, 3, 12, 0)
        compare(time.text, "12:00 PM")
        bar.clockDate = new Date(2026, 11, 4, 0, 0)
        compare(time.text, "12:00 AM")
        compare(date.text, bar.compact ? "Sex." : "Sexta-feira")
        keyClick(Qt.Key_T)
        compare(time.text, "00:00")
        bar.clockDate = new Date(2026, 11, 3, 23, 27)

        bar.occupiedWorkspaces = [7, 7, 5, 11]
        bar.activeWorkspace = 9
        compare(Array.from(bar.visibleWorkspaces), [1, 2, 3, 4, 5, 7, 9, 11])
        tryCompare(workspaces, "count", 8)
        tryVerify(() => {
            const active = workspaces.itemAtIndex(6)
            return active && active.x >= workspaces.contentX
                && active.x + active.width <= workspaces.contentX + workspaces.width
        })
        bar.activeWorkspace = 2
        bar.occupiedWorkspaces = [2, 4, 7]
        tryCompare(workspaces, "count", 6)
        tryCompare(workspaces, "contentX", 0)
        const image = grabImage(preview.contentItem)
        compare(image.pixel(0, 0), bar.strokeColor)
        compare(image.pixel(data.width - 1, 33), bar.strokeColor)
        compare(image.pixel(0, 34), preview.color)
    }
}
