// Adapted from Minflair DashboardContent.qml, d2d47d005932455ba5dadf82d7b7fec48c0d0ad6; see ../../README.md and LICENSE.
import QtQuick
import QtQuick.Layouts

GridLayout {
    id: root

    property bool profileAvailable: true
    property string updateState: "available"
    property int quoteIndex: 0
    property bool animationsEnabled: true
    property var widget
    property bool isVertical: false

    columns: isVertical ? 1 : 2
    rows: isVertical ? 2 : 1
    rowSpacing: isVertical ? 16 : 14
    columnSpacing: 14
    implicitWidth: isVertical ? 440 : (leftCol.implicitWidth + rightCol.implicitWidth + columnSpacing)
    implicitHeight: isVertical ? (leftCol.implicitHeight + rightCol.implicitHeight + rowSpacing) : Math.max(leftCol.implicitHeight, rightCol.implicitHeight)

    ColumnLayout {
        id: leftCol

        spacing: root.isVertical ? 16 : 14
        Layout.fillWidth: true
        Layout.preferredWidth: root.isVertical ? -1 : githubWidget.implicitWidth
        Layout.fillHeight: !root.isVertical
        implicitWidth: githubWidget.implicitWidth
        implicitHeight: githubWidget.implicitHeight

        ProfileCard {
            animationsEnabled: root.animationsEnabled
            profileAvailable: root.profileAvailable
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
        Layout.fillWidth: true
        Layout.preferredWidth: root.isVertical ? -1 : contentColWidth
        Layout.fillHeight: !root.isVertical
        implicitWidth: contentColWidth
        implicitHeight: githubContributionsWidget.implicitHeight + updatesCard.implicitHeight + quoteWidget.implicitHeight + spacing * 2

        ContributionsCard {
            id: githubContributionsWidget

            Layout.fillWidth: true
            Layout.fillHeight: false
        }

        UpdatesCard {
            updateState: root.updateState
            id: updatesCard

            widget: root.widget
            Layout.fillWidth: true
            Layout.fillHeight: false
        }

        QuoteCard {
            quoteIndex: root.quoteIndex
            animationsEnabled: root.animationsEnabled
            id: quoteWidget

            Layout.fillWidth: true
            Layout.fillHeight: !root.isVertical
        }

    }

}
