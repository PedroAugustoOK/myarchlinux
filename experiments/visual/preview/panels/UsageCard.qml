import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Source-derived SystemUsageCard/Metric; data and icons are synthetic.
Rectangle {
    id:root
    property string kind:"usage"
    property string title:""
    property real usage:0
    property var metrics:[]
    property var choices:[]
    property int selectedIndex:0
    property bool animationsEnabled:true
    property Flickable selectorViewport: null
    readonly property color metricForeground: "#d1d1d1"
    readonly property color metricMuted: Qt.rgba(metricForeground.r, metricForeground.g, metricForeground.b, 0.4)
    signal selectionRequested(int index)
    signal selectorFocused(Item selector)
    objectName:kind+"Card"
    color:"#27232e"; radius:16; border.width:1; border.color:"#514b5b"; clip:true
    implicitWidth:Math.max(220,mainRow.implicitWidth+24); implicitHeight:mainRow.implicitHeight+24
    RowLayout {
        id:mainRow; anchors.fill:parent; anchors.margins:12; spacing:14
        ColumnLayout {
            Layout.fillWidth:true; Layout.fillHeight:true; spacing:12
            RowLayout { Layout.fillWidth:true; spacing:8
                Rectangle { Layout.preferredWidth:24; Layout.preferredHeight:24; radius:8; color:"#3b304c"
                    UsageDeviceIcon {
                        objectName: root.kind + "DeviceIcon"
                        anchors.centerIn: parent
                        kind: root.kind
                    }
                }
                Item { Layout.fillWidth:true; implicitHeight:root.choices.length>1 ? 32 : titleText.implicitHeight; clip:true
                    Text { id:titleText; objectName:root.kind+"Title"; anchors.verticalCenter:parent.verticalCenter; width:parent.width; visible:root.choices.length<=1; text:root.title; color:"#d1d1d1"; font.family:"Geist"; font.pixelSize:12; font.weight:Font.DemiBold; elide:Text.ElideRight }
                    ComboBox { id:selector; objectName:root.kind+"Selector"; anchors.fill:parent; visible:root.choices.length>1; model:root.choices; currentIndex:root.selectedIndex
                        onActivated:index=>root.selectionRequested(index)
                        onActiveFocusChanged: if (activeFocus) root.selectorFocused(selector)
                        onVisibleChanged: if (!visible && popup && popup.visible) popup.close()
                        leftPadding: 10
                        rightPadding: 30
                        font.family:"Geist"; font.pixelSize:12; font.weight:Font.DemiBold
                        contentItem:Text { text:selector.displayText; color:selector.popup.visible ? "#a77ef5" : "#d1d1d1"; font:selector.font; verticalAlignment:Text.AlignVCenter; elide:Text.ElideRight }
                        background:Rectangle {
                            radius:8
                            color:selector.hovered || selector.down || selector.popup.visible ? "#302838" : "#211e27"
                            border.color:selector.popup.visible || selector.visualFocus ? "#a77ef5" : "#514b5b"
                        }
                        indicator:NavigationIcon { objectName:root.kind+"SelectorChevron"; width:13; height:13; x:selector.width-width-10; y:(selector.height-height)/2; symbol:"down"; color:selector.popup.visible ? "#a77ef5" : "#aaa3b3"; rotation:selector.popup.visible ? 180 : 0
                            Behavior on rotation { enabled:root.animationsEnabled; NumberAnimation { duration:250; easing.type:Easing.OutBack } }
                        }
                        delegate:ItemDelegate { required property var modelData; required property int index; width:ListView.view ? ListView.view.width : 0; height:32; highlighted:selector.highlightedIndex===index
                            contentItem:Text { text:parent.modelData; color:parent.highlighted ? "#a77ef5" : "#d1d1d1"; font.family:"Geist"; font.pixelSize:12; verticalAlignment:Text.AlignVCenter; elide:Text.ElideRight }
                            background:Rectangle { radius:8; color:parent.highlighted ? "#393044" : "transparent" }
                        }
                        popup:Popup {
                            readonly property real preferredHeight: Math.min(contentItem.implicitHeight + 2 * padding, 200)
                            readonly property real controlTop: root.selectorViewport
                                ? selector.mapToItem(root.selectorViewport.contentItem, 0, 0).y - root.selectorViewport.contentY
                                : 0
                            readonly property real spaceAbove: Math.max(0, controlTop - 2)
                            readonly property real spaceBelow: root.selectorViewport
                                ? Math.max(0, root.selectorViewport.height - controlTop - selector.height - 2)
                                : 200
                            readonly property bool opensAbove: preferredHeight > spaceBelow && spaceAbove > spaceBelow
                            y: opensAbove ? -height - 2 : selector.height + 2
                            width: selector.width
                            padding: 8
                            implicitHeight: Math.min(preferredHeight, opensAbove ? spaceAbove : spaceBelow)
                            background:Rectangle { radius:12; color:"#211e27"; border.width:1; border.color:"#514b5b" }
                            contentItem:ListView { clip:true; implicitHeight:contentHeight; model:selector.popup.visible ? selector.delegateModel : null; currentIndex:selector.highlightedIndex }
                        }
                    }
                }
            }
            ColumnLayout { Layout.fillWidth:true; spacing:2
                Repeater { model:root.metrics
                    RowLayout { required property var modelData; spacing:4; visible:modelData.visible!==false
                        Text {
                            objectName: root.kind + "MetricLabel-" + modelData.label
                            text: modelData.label.toUpperCase()
                            color: root.metricMuted
                            font.family: "Geist"
                            font.pixelSize: 8
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                        Text {
                            objectName: root.kind + "Metric-" + modelData.label
                            text: modelData.value
                            color: root.metricForeground
                            font.family: "Geist"
                            font.pixelSize: 9
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }
            }
            Item { Layout.fillHeight:true }
        }
        UsageRing { kind:root.kind; usage:root.usage; animationsEnabled:root.animationsEnabled; Layout.preferredWidth:90; Layout.preferredHeight:90; Layout.alignment:Qt.AlignVCenter|Qt.AlignRight }
    }
}
