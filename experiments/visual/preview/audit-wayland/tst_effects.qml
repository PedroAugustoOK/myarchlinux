import QtQuick
import QtQuick.Effects
import QtTest
import ".." as Preview
import "../../adapted" as Adapted

TestCase {
    id: test
    name: "PrivateWaylandEffects"
    when: windowShown
    width: 1280
    height: 720
    visible: true

    component MaskControl: Rectangle {
        id: control
        property bool masked: true
        property bool hasContent: true
        width: 80; height: 80; color: "black"
        Item {
            id: layerContent
            anchors.fill: parent
            layer.enabled: true
            Rectangle { anchors.fill: parent; color: "red"; visible: control.hasContent }
            layer.effect: MultiEffect {
                maskEnabled: control.masked
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
                maskSource: ShaderEffectSource {
                    visible: false
                    hideSource: true
                    sourceItem: Rectangle {
                        width: layerContent.width
                        height: layerContent.height
                        radius: width / 2
                        color: "white"
                    }
                }
            }
        }
    }
    Component { id: maskFactory; MaskControl {} }
    Component { id: sceneFactory; Preview.PreviewScene { width: 1280; height: 720; animationsEnabled: false } }
    Component { id: shadowFrame; Rectangle { width: 400; height: 150; color: "white" } }
    Component { id: adaptedNotification; Adapted.NotificationBody {} }
    Component {
        id: unmaskedArtwork
        Image {
            fillMode: Image.PreserveAspectCrop
            horizontalAlignment: Image.AlignLeft
            sourceSize: Qt.size(width, height)
        }
    }
    Component {
        id: adaptedShadow
        Adapted.IslandBackground {
            color: "#888888"
            shadowColor: "#cc000000"
            compositorShadow: true
            shadowRange: 12
            shadowSpread: 2
            colorAnimationDuration: 0
        }
    }
    Component {
        id: adaptedConvex
        Adapted.ConvexShape {
            color: "#888888"
            shadowColor: "#cc000000"
            compositorShadow: true
            shadowRange: 12
            colorAnimationDuration: 0
        }
    }
    Component {
        id: gradientFactory
        Rectangle {
            id: tile
            property bool shade: false
            width: 80; height: 80; color: "lime"
            Rectangle {
                anchors.fill: parent
                visible: tile.shade
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: "#d9000000" }
                }
            }
        }
    }

    function test_backend_and_mask_controls() {
        const tile = createTemporaryObject(maskFactory, test, {masked: false})
        const api = tile.GraphicsInfo.api
        console.log("ObservedGraphicsAPI", api)
        verify(api === GraphicsInfo.OpenGL || api === GraphicsInfo.Vulkan, "RHI API required")
        compare(grabImage(tile).width, 80)
        verify(grabImage(tile).red(4, 4) > 230, "unmasked corner must retain red")
        tile.masked = true
        tryVerify(() => grabImage(tile).red(4, 4) < 25)
        verify(grabImage(tile).red(40, 40) > 230, "masked center must retain red")
        tile.hasContent = false
        tryVerify(() => grabImage(tile).red(40, 40) < 25)
    }

    function test_gradient_controls() {
        const tile = createTemporaryObject(gradientFactory, test)
        verify(grabImage(tile).green(40, 72) > 230)
        tile.shade = true
        let shaded
        tryVerify(() => {
            shaded = grabImage(tile)
            return shaded.green(40, 72) < 77
        })
        verify(shaded.green(40, 4) > 230)
    }

    function sample(frame, origin, x, y) {
        return frame.pixel(Math.round(origin.x + x), Math.round(origin.y + y))
    }

    function test_island_shadow_reference() {
        const originalFactory = Qt.createComponent("../../original/IslandBackground.qml")
        tryCompare(originalFactory, "status", Component.Ready)
        const frame = createTemporaryObject(shadowFrame, test)
        const original = createTemporaryObject(originalFactory, frame, {
            x: 40, y: 48, width: 120, height: 54, radius: 16
        })
        const adapted = createTemporaryObject(adaptedShadow, frame, {
            x: 240, y: 48, width: 120, height: 54, radius: 16
        })

        let enabled
        tryVerify(() => {
            enabled = grabImage(frame)
            return enabled.red(100, 44) < 230 && enabled.red(300, 44) < 230
        })
        verify(enabled.red(100, 20) > 250)
        verify(Math.abs(enabled.red(100, 70) - 136) <= 2)
        for (const point of [[100, 40], [100, 44], [36, 75], [164, 75], [100, 106]]) {
            const left = enabled.red(point[0], point[1])
            const right = enabled.red(point[0] + 200, point[1])
            verify(Math.abs(left - right) <= 2, "matched shadow sample at " + point)
        }

        original.enableShadow = false
        adapted.enableShadow = false
        tryVerify(() => {
            const disabled = grabImage(frame)
            return disabled.red(100, 44) > 250 && disabled.red(300, 44) > 250
                && Math.abs(disabled.red(100, 70) - 136) <= 2
        })
    }

    function test_convex_layer_shadow_reference() {
        const originalFactory = Qt.createComponent("../../original/ConvexShape.qml")
        tryCompare(originalFactory, "status", Component.Ready)
        const frame = createTemporaryObject(shadowFrame, test, {width: 620})
        const geometry = {
            x: 35, y: 32, width: 220, height: 86, baseHeight: 44,
            leftW: 48, centerX: 64, centerW: 96, centerHeight: 68, rightW: 48
        }
        const original = createTemporaryObject(originalFactory, frame, geometry)
        geometry.x += 310
        const adapted = createTemporaryObject(adaptedConvex, frame, geometry)
        verify(original.children[0].layer.enabled && adapted.children[0].layer.enabled)

        let enabled
        tryVerify(() => {
            enabled = grabImage(frame)
            return enabled.red(147, 103) < 235 && enabled.red(457, 103) < 235
        })
        verify(enabled.red(147, 120) > 250)
        verify(Math.abs(enabled.red(147, 76) - 136) <= 2)
        for (const point of [[147, 103], [147, 106], [42, 80], [245, 80], [147, 76]]) {
            const left = enabled.red(point[0], point[1])
            const right = enabled.red(point[0] + 310, point[1])
            verify(Math.abs(left - right) <= 2, "matched Convex sample at " + point)
        }

        original.enableShadow = false
        adapted.enableShadow = false
        verify(!original.children[0].layer.enabled && !adapted.children[0].layer.enabled)
        tryVerify(() => {
            const disabled = grabImage(frame)
            return disabled.red(147, 103) > 250 && disabled.red(457, 103) > 250
                && Math.abs(disabled.red(147, 76) - 136) <= 2
        })
    }

    function test_music_cover_and_fallback() {
        const scene = createTemporaryObject(sceneFactory, test, {singlePill: true, mediaMode: 1})
        scene.requestNamedPanel("music")
        tryVerify(() => scene.centerPill.activeItem !== null)
        const panel = scene.centerPill.activeItem
        tryCompare(panel.parent, "opacity", 1)
        const artwork = findChild(panel, "musicArtwork")
        const image = findChild(panel, "musicArtworkImage")
        const effect = findChild(panel, "musicArtworkEffect")
        const fallback = findChild(panel, "musicArtworkFallback")
        tryCompare(image, "status", Image.Ready)
        verify(effect.visible && !fallback.visible)
        compare(artwork.width, artwork.height)
        verify(Math.abs(image.paintedWidth - artwork.width) < 1)
        verify(image.paintedHeight > artwork.height)
        const origin = artwork.mapToItem(scene, 0, 0)
        const midpoint = Math.round(artwork.width / 2)
        let frame
        tryVerify(() => {
            frame = grabImage(scene)
            return sample(frame, origin, midpoint, midpoint).g > 0.5
        })
        const corner = sample(frame, origin, 2, 2)
        const backdrop = sample(frame, origin, -2, 2)
        verify(Math.abs(corner.g - backdrop.g) < 0.03
               && Math.abs(corner.r - backdrop.r) < 0.03
               && Math.abs(corner.b - backdrop.b) < 0.03, "rounded cover corner")

        scene.syntheticState.artwork = false
        verify(fallback.visible && !fallback.standIn && !effect.visible)
        compare(image.source.toString(), "")
        tryVerify(() => sample(grabImage(scene), origin, midpoint / 2, midpoint / 2).g < 0.2)
        scene.syntheticState.artwork = true
        tryCompare(image, "status", Image.Ready)
        scene.mediaMode = 0
        verify(fallback.visible && !fallback.standIn && !effect.visible)
        compare(image.source.toString(), "")
    }

    function findText(item, value) {
        if (item.visible && item.text === value)
            return item
        for (const child of item.children) {
            const match = findText(child, value)
            if (match)
                return match
        }
        return null
    }

    function countTextInk(frame, container, text) {
        const origin = text.mapToItem(container, 0, 0)
        let count = 0
        for (let y = 0; y < Math.ceil(text.paintedHeight); ++y)
            for (let x = 0; x < Math.ceil(text.width); ++x)
                if (sample(frame, origin, x, y).r > 0.16)
                    ++count
        return count
    }

    function test_notification_text_reference_data() {
        const longBody = "Words in a synthetic message wrap and elide at the allocated width. ".repeat(12).trim()
        return [
            {tag: "wide-short", width: 356, title: "Example notification", body: "Short message", lines: 1},
            {tag: "wide-long", width: 356, title: "A long synthetic title ".repeat(8).trim(), body: longBody, lines: 2},
            {tag: "compact-short", width: 256, title: "Example notification", body: "Short message", lines: 1},
            {tag: "compact-long", width: 256, title: "A long synthetic title ".repeat(8).trim(), body: longBody, lines: 2}
        ]
    }

    function notificationTextPair(data) {
        const originalFactory = Qt.createComponent("../../original/NotificationDelegateContent.qml")
        tryCompare(originalFactory, "status", Component.Ready)
        const frame = createTemporaryObject(shadowFrame, test, {width: 1000, color: "#030107"})
        const original = createTemporaryObject(originalFactory, frame, {
            x: 20, y: 20, width: data.width + 24, height: 106,
            notifData: {appName: data.app ?? "", summary: data.title, body: data.body,
                        appIcon: "", image: false}
        })
        const adapted = createTemporaryObject(adaptedNotification, frame, {
            x: 532, y: 32, width: data.width, height: 82,
            notifData: {app: "", title: data.title, body: data.body}
        })
        return { frame: frame, original: original, adapted: adapted }
    }

    function test_notification_text_reference(data) {
        const { frame, original, adapted } = notificationTextPair(data)
        const originalTitle = findText(original, data.title)
        const originalMessage = findText(original, data.body)
        const adaptedTitle = findChild(adapted, "notificationTitle")
        const adaptedMessage = findChild(adapted, "notificationMessage")
        verify(originalTitle && originalMessage && adaptedTitle && adaptedMessage)
        tryCompare(originalMessage, "lineCount", data.lines)
        tryCompare(adaptedMessage, "lineCount", data.lines)
        tryCompare(adaptedMessage, "width", originalMessage.width)

        for (const [reference, actual] of [[originalTitle, adaptedTitle], [originalMessage, adaptedMessage]]) {
            compare(actual.fontInfo.family, reference.fontInfo.family)
            compare(actual.font.pixelSize, reference.font.pixelSize)
            compare(actual.font.weight, reference.font.weight)
            compare(actual.truncated, reference.truncated)
            fuzzyCompare(actual.paintedWidth, reference.paintedWidth, 0.5)
            fuzzyCompare(actual.paintedHeight, reference.paintedHeight, 0.5)
            fuzzyCompare(actual.color.r, reference.color.r, 1 / 255)
            fuzzyCompare(actual.color.a, reference.color.a, 1 / 255)
            let raster
            tryVerify(() => {
                raster = grabImage(frame)
                return countTextInk(raster, frame, reference) > 30 && countTextInk(raster, frame, actual) > 30
            })
        }
        console.log("Notification font metrics", adaptedTitle.fontInfo.family,
                    adaptedTitle.font.pixelSize, adaptedMessage.font.pixelSize)
    }

    function test_notification_app_label_data() {
        const title = "Example notification"
        const body = "A local synthetic message uses the same title and body at both widths. ".repeat(5).trim()
        return [
            { tag: "regular-app", width: 356, title: title, body: body,
              app: "Synthetic Notebook", elided: false },
            { tag: "compact-app", width: 256, title: title, body: body,
              app: "Local Synthetic Application ".repeat(8).trim(), elided: true },
        ]
    }

    function test_notification_app_label(data) {
        const { frame, original, adapted } = notificationTextPair(data)
        adapted.height = Qt.binding(() => adapted.implicitHeight)
        const label = findChild(adapted, "notificationApp")
        const title = findChild(adapted, "notificationTitle")
        const message = findChild(adapted, "notificationMessage")
        tryCompare(message, "lineCount", 2)
        const firstHeight = adapted.implicitHeight
        const firstWidth = message.width
        verify(!label.visible)
        compare(original.parsedNotif.app, data.app)
        compare(findText(original, data.app), null)

        adapted.notifData = { app: data.app, title: data.title, body: data.body }
        tryVerify(() => label.visible && adapted.implicitHeight > firstHeight)
        verify(waitForRendering(adapted))
        compare(label.text, data.app)
        compare(label.font.pixelSize, 9)
        compare(label.fontInfo.family, title.fontInfo.family)
        compare(label.lineCount, 1)
        compare(label.truncated, data.elided)
        compare(message.lineCount, 2)
        compare(message.width, firstWidth)
        const heightDelta = adapted.implicitHeight - firstHeight
        fuzzyCompare(heightDelta, label.implicitHeight, 0.5)
        const labelPosition = label.mapToItem(adapted, 0, 0)
        const titlePosition = title.mapToItem(adapted, 0, 0)
        const messagePosition = message.mapToItem(adapted, 0, 0)
        verify(labelPosition.y >= -0.5 && labelPosition.y + label.paintedHeight <= titlePosition.y + 0.5)
        verify(titlePosition.y + title.paintedHeight <= messagePosition.y + 0.5)
        verify(messagePosition.y + message.paintedHeight <= adapted.height + 0.5)
        tryVerify(() => countTextInk(grabImage(frame), frame, label) > 10)
        console.log("Notification application label height delta", data.width, heightDelta)

        adapted.notifData = { app: "", title: data.title, body: data.body }
        tryCompare(adapted, "implicitHeight", firstHeight)
        verify(!label.visible)
    }

    function test_notification_artwork_reference_data() {
        return [
            { tag: "wide-short-artwork", width: 356, title: "Synthetic artwork",
              body: "Short local image fixture.", lines: 1 },
            { tag: "compact-long-artwork", width: 256, title: "Synthetic artwork",
              body: "The synthetic art box follows the measured notification text. ".repeat(6).trim(),
              lines: 2 },
        ]
    }

    function test_notification_artwork_reference(data) {
        const factory = Qt.createComponent("../../original/NotificationDelegateContent.qml")
        tryCompare(factory, "status", Component.Ready)
        const frame = createTemporaryObject(shadowFrame, test, { width: 740, color: "#030107" })
        const source = Qt.resolvedUrl("../wallpapers/synthetic-2.png")
        const reference = createTemporaryObject(factory, frame, {
            x: 20, y: 20, width: data.width + 24, height: 106,
            notifData: { summary: data.title, body: data.body, image: source }
        })
        const row = reference.children.find(child =>
            child.children.some(item => item.hasAppIcon !== undefined))
        verify(row !== undefined)
        const icon = row.children.find(item => item.hasAppIcon !== undefined)
        const backdrop = icon.children.find(item => item.children.some(child => child.status !== undefined))
        const picture = backdrop.children.find(child => child.status !== undefined)
        verify(icon.hasAppIcon && !icon.isUrgencyIcon)
        tryCompare(picture, "status", Image.Ready)
        tryCompare(findText(reference, data.body), "lineCount", data.lines)
        tryCompare(icon, "width", reference.calculatedIconSize)
        compare(icon.height, icon.width)
        verify(icon.width > 16)
        compare(picture.horizontalAlignment, Image.AlignLeft)
        verify(picture.paintedHeight > icon.height)

        const control = createTemporaryObject(unmaskedArtwork, frame, {
            x: 500, y: 35, width: icon.width, height: icon.height, source: source
        })
        tryCompare(control, "status", Image.Ready)
        const iconOrigin = icon.mapToItem(frame, 0, 0)
        const controlOrigin = control.mapToItem(frame, 0, 0)
        const center = Math.floor(icon.width / 2)
        let raster
        tryVerify(() => {
            raster = grabImage(frame)
            return sample(raster, iconOrigin, center, center).g > 0.2
                && sample(raster, controlOrigin, center, center).g > 0.2
        })
        const expected = sample(raster, controlOrigin, center, center)
        const actual = sample(raster, iconOrigin, center, center)
        fuzzyCompare(actual.r, expected.r, 5 / 255)
        fuzzyCompare(actual.g, expected.g, 5 / 255)
        fuzzyCompare(actual.b, expected.b, 5 / 255)
        const background = sample(raster, iconOrigin, -2, 0)
        const corner = sample(raster, iconOrigin, 0, 0)
        const square = sample(raster, controlOrigin, 0, 0)
        fuzzyCompare(corner.g, background.g, 2 / 255)
        verify(square.g - background.g > 0.1, "unmasked corner must display image pixels")
        console.log("Notification reference artwork size", data.width, icon.width)

        reference.notifData = { summary: data.title, body: data.body, appIcon: "", image: false, urgency: 2 }
        verify(!icon.hasAppIcon && icon.isUrgencyIcon)
        compare(icon.getUrgencyIcon(), "warning")
        tryCompare(icon, "width", 16)
        compare(icon.height, 16)
        compare(icon.mapToItem(row, 0, 0).y, 2)
        tryCompare(picture, "status", Image.Null)
    }

    function test_notification_artwork_preview() {
        const scene = createTemporaryObject(sceneFactory, test, { width: 320 })
        const overlay = scene.transientState
        scene.showSyntheticNotification()
        scene.showSecondNotification()
        const body = findChild(overlay, "notificationSlotB")
        const art = findChild(body, "notificationArtwork")
        const fallback = findChild(body, "notificationArtworkFallback")
        const image = findChild(body, "notificationArtworkImage")
        tryCompare(image, "status", Image.Ready)
        tryCompare(art, "width", 42)
        compare(art.height, 42)
        verify(image.visible && image.layer.enabled && !fallback.visible)
        verify(image.paintedHeight > art.height)
        compare(image.horizontalAlignment, Image.AlignLeft)

        const origin = art.mapToItem(scene, 0, 0)
        let frame
        tryVerify(() => {
            frame = grabImage(scene)
            return sample(frame, origin, 21, 21).g > 0.2
        })
        const corner = sample(frame, origin, 0, 0)
        const background = sample(frame, origin, -2, 0)
        fuzzyCompare(corner.r, background.r, 2 / 255)
        fuzzyCompare(corner.g, background.g, 2 / 255)
        fuzzyCompare(corner.b, background.b, 2 / 255)

        scene.showCriticalNotification()
        const active = findChild(overlay, "notificationSlotA")
        verify(!findChild(active, "notificationArtwork").active)
        const urgency = findChild(active, "notificationIcon")
        verify(urgency.visible && urgency.critical)
        compare(urgency.width, 16)
    }

    function test_wallpaper_effect_and_reference() {
        const scene = createTemporaryObject(sceneFactory, test)
        scene.requestNamedPanel("wallpaper")
        tryVerify(() => scene.centerPill.activeItem !== null)
        const panel = scene.centerPill.activeItem
        tryCompare(panel.parent, "opacity", 1)
        const originalFactory = Qt.createComponent("../../original/WallpaperCardDelegate.qml")
        tryCompare(originalFactory, "status", Component.Ready)

        for (let index = 0; index < 3; ++index) {
            const card = findChild(panel, "wallpaperCard-" + index)
            verify(card !== null)
            verify(!card.softwareRenderer)
            const image = findChild(card, "wallpaperImage-" + index)
            tryCompare(image, "status", Image.Ready)
            tryCompare(image, "opacity", 1)
            const original = createTemporaryObject(originalFactory, test, {
                x: 280 + index * 256, y: 350, index: index, name: card.wallpaper.name,
                filePath: card.bundledSource.toString(), rawPath: "fixture" + index,
                selectorRoot: {cardItemWidth: card.width, cardItemHeight: card.height},
                targetView: {currentIndex: 0}
            })
            verify(original !== null)
            // Quick Test crops grabImage() using local item coordinates. Map
            // nested cards into the scene and compare both from a single frame.
            const origin = card.mapToItem(scene, 0, 0)
            const referenceOrigin = original.mapToItem(scene, 0, 0)
            let frame
            tryVerify(() => {
                frame = grabImage(scene)
                return sample(frame, origin, 70, 45).g > 0.25
                    && sample(frame, referenceOrigin, 70, 45).g > 0.25
            })
            compare(card.width, 240)
            compare(card.height, 162)
            const corner = sample(frame, origin, 2, 2)
            const backdrop = sample(frame, origin, -2, 2)
            verify(Math.abs(corner.r - backdrop.r) < 0.03
                   && Math.abs(corner.g - backdrop.g) < 0.03
                   && Math.abs(corner.b - backdrop.b) < 0.03,
                   "corner " + corner + " must match nearby backdrop " + backdrop)
            verify(sample(frame, origin, 70, 149).g < sample(frame, origin, 70, 90).g - 0.07,
                   "bottom gradient must shade the wallpaper")

            const size = image.sourceSize
            verify(size.width > 0 && size.height > 0)
            const sourceAspect = [480 / 270, 270 / 480, 1][index]
            verify(Math.abs(image.paintedWidth / image.paintedHeight - sourceAspect) < 0.02)
            verify(Math.abs(Math.min(image.paintedWidth / image.width,
                                     image.paintedHeight / image.height) - 1) < 0.02)
            for (const point of [[70, 45], [120, 70], [70, 149]]) {
                const a = sample(frame, origin, point[0], point[1])
                const b = sample(frame, referenceOrigin, point[0], point[1])
                verify(Math.max(Math.abs(a.r - b.r), Math.abs(a.g - b.g),
                                Math.abs(a.b - b.b), Math.abs(a.a - b.a)) < 0.07,
                       "matched reference sample " + index + " at " + point + ": " + a + " / " + b)
            }
        }
    }
}
