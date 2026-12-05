// Adapted from Minflair DashboardContent.qml, d2d47d005932455ba5dadf82d7b7fec48c0d0ad6; see ../../README.md and LICENSE.
import QtQuick
import QtQuick.Layouts

Flickable {
    id: root
    property real availableWidth: 714
    property real availableHeight: 10000
    readonly property bool compact: availableWidth < 714
    implicitWidth: compact ? availableWidth : layout.implicitWidth
    implicitHeight: compact ? Math.min(layout.implicitHeight, availableHeight) : layout.implicitHeight
    width: implicitWidth; height: implicitHeight
    contentWidth: width; contentHeight: layout.implicitHeight
    clip: true; boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick

    property bool profileAvailable: true
    property bool profileLoading: false
    property string updateState: "available"
    property int quoteIndex: 0
    property bool animationsEnabled: true
    property var widget
    property bool isVertical: compact

    function revealCard(card) {
        if (contentHeight <= height)
            return
        cancelFlick()
        const top = card.mapToItem(contentItem, 0, 0).y
        const bottom = top + Math.min(card.height, height)
        contentY = Math.max(bottom - height, Math.min(contentY, top))
    }

    GridLayout {
    id: layout
    width: root.width; height: implicitHeight

    columns: root.isVertical ? 1 : 2
    rows: root.isVertical ? 2 : 1
    rowSpacing: root.isVertical ? 16 : 14
    columnSpacing: 14
    implicitWidth: root.isVertical ? root.availableWidth : (leftCol.implicitWidth + rightCol.implicitWidth + columnSpacing)
    implicitHeight: root.isVertical ? (leftCol.implicitHeight + rightCol.implicitHeight + rowSpacing) : Math.max(leftCol.implicitHeight, rightCol.implicitHeight)

    ColumnLayout {
        id: leftCol

        spacing: root.isVertical ? 16 : 14
        Layout.minimumWidth: root.compact ? 0 : -1
        Layout.fillWidth: true
        Layout.preferredWidth: root.isVertical ? -1 : githubWidget.implicitWidth
        Layout.fillHeight: !root.isVertical
        implicitWidth: githubWidget.implicitWidth
        implicitHeight: githubWidget.implicitHeight

        ProfileCard {
            Layout.minimumWidth: root.compact ? 0 : -1
            animationsEnabled: root.animationsEnabled
            profileAvailable: root.profileAvailable
            profileLoading: root.profileLoading
            id: githubWidget

            Layout.fillWidth: true
            Layout.fillHeight: !root.isVertical
        }

    }

    ColumnLayout {
        id: rightCol

        readonly property real contentColWidth: Math.max(githubContributionsWidget.implicitWidth, updatesCard.implicitWidth, quoteWidget.implicitWidth)

        Layout.alignment: Qt.AlignTop
        spacing: root.isVertical ? 16 : 14
        Layout.minimumWidth: root.compact ? 0 : -1
        Layout.fillWidth: true
        Layout.preferredWidth: root.isVertical ? -1 : contentColWidth
        Layout.fillHeight: !root.isVertical
        implicitWidth: contentColWidth
        implicitHeight: githubContributionsWidget.implicitHeight + updatesCard.implicitHeight + quoteWidget.implicitHeight + spacing * 2

        ContributionsCard {
            Layout.minimumWidth: root.compact ? 0 : -1
            id: githubContributionsWidget

            Layout.fillWidth: true
            Layout.fillHeight: false

            Connections {
                target: githubContributionsWidget.scroll
                function onActiveFocusChanged() {
                    if (githubContributionsWidget.scroll.activeFocus)
                        root.revealCard(githubContributionsWidget)
                }
            }
        }

        UpdatesCard {
            Layout.minimumWidth: root.compact ? 0 : -1
            updateState: root.updateState
            animationsEnabled: root.animationsEnabled
            id: updatesCard

            widget: root.widget
            Layout.fillWidth: true
            Layout.fillHeight: false

            Connections {
                target: updatesCard.actionButton
                function onActiveFocusChanged() {
                    if (updatesCard.actionButton.activeFocus)
                        root.revealCard(updatesCard)
                }
            }
        }

        QuoteCard {
            Layout.minimumWidth: root.compact ? 0 : -1
            quoteIndex: root.quoteIndex
            animationsEnabled: root.animationsEnabled
            id: quoteWidget

            Layout.fillWidth: true
            Layout.fillHeight: !root.isVertical
            onActiveFocusChanged: {
                if (activeFocus)
                    root.revealCard(quoteWidget)
            }
        }

    }

    }
}
