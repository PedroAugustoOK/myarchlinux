import QtQuick
import QtQuick.Layouts

// Layout adapted from SystemUsageContent.qml at the pinned Minflair revision.
Item {
    id:root
    required property var usageState
    property bool animationsEnabled:true
    property real availableWidth:650
    property real availableHeight: Infinity
    property Item focusedSelector: null
    readonly property bool compact:availableWidth < 650
    property int diskIndex:0
    property int gpuIndex:0
    readonly property var disk:usageState.disks.length ? usageState.disks[Math.min(diskIndex,usageState.disks.length-1)] : null
    readonly property var gpu:usageState.hasGpu && usageState.gpus.length ? usageState.gpus[Math.min(gpuIndex,usageState.gpus.length-1)] : null
    objectName:"systemUsage"; implicitWidth:compact ? Math.max(220, availableWidth) : 650; implicitHeight:Math.min(mainLayout.implicitHeight, availableHeight); width:implicitWidth; height:implicitHeight
    function cleanCpu(name) { if(!name) return "CPU"; return name.replace(/\(R\)|\(TM\)/g,"").replace(/\s*(?:Processor|CPU|APU|\d+-Core|\d+\s*cores?|with.*Graphics)\s*/gi," ").replace(/@\s*\d+(?:\.\d+)?\s*[Gg][Hh][Zz]/g,"").replace(/\s+/g," ").trim() }
    function cleanGpu(name) { if(!name) return "GPU"; return name.replace(/\(R\)|\(TM\)/g,"").replace(/\s*(?:Corporation|Graphics\s*Controller|Graphics|Laptop\s*GPU|Mobile|PCIe|DirectX)\s*/gi," ").replace(/\s+/g," ").trim() }
    function diskLabel(d) { if(!d) return ""; return /^[0-9a-f]{8}-/i.test(d.name) ? d.name.substring(0,8)+"…" : d.name }
    function revealFocusedSelector() {
        const selector = focusedSelector
        if (!selector || !selector.activeFocus || !viewport.interactive)
            return
        const top = selector.mapToItem(viewport, 0, 0).y
        const offset = top < 0 ? top : Math.max(0, top + selector.height - viewport.height)
        const maxY = Math.max(0, viewport.contentHeight - viewport.height)
        viewport.contentY = Math.max(0, Math.min(maxY, viewport.contentY + offset))
    }
    function focusSelector(selector) {
        focusedSelector = selector
        revealFocusedSelector()
    }
    Connections { target:root.usageState; function onDisksChanged(){if(root.diskIndex>=root.usageState.disks.length) root.diskIndex=0} function onGpusChanged(){if(root.gpuIndex>=root.usageState.gpus.length) root.gpuIndex=0} }
    Flickable {
        id: viewport
        anchors.fill: parent
        contentWidth: width
        contentHeight: mainLayout.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        onHeightChanged: Qt.callLater(root.revealFocusedSelector)
        ColumnLayout {
            id:mainLayout; width:viewport.width; height:implicitHeight; spacing:16
            GridLayout { objectName:"usageTopRow"; Layout.fillWidth:true; columns:root.compact ? 1 : 2; rowSpacing:16; columnSpacing:16
                UsageCard { kind:"storage"; title:root.diskLabel(root.disk); usage:root.disk ? root.disk.usage : 0; choices:root.usageState.disks.map(d=>root.diskLabel(d)); selectedIndex:root.diskIndex; animationsEnabled:root.animationsEnabled; Layout.preferredWidth:root.compact ? -1 : 380; Layout.fillWidth:root.compact; Layout.fillHeight:true
                    metrics:root.disk ? [{label:"used",value:root.disk.usedGib.toFixed(1)+" GiB"},{label:"total",value:root.disk.totalGib.toFixed(1)+" GiB"},{label:"mount",value:root.disk.mount==="/" ? "/" : root.disk.mount.split("/").pop()}] : []
                    selectorViewport: viewport.interactive ? viewport : null
                    onSelectionRequested:index=>root.diskIndex=index
                    onSelectorFocused: selector => root.focusSelector(selector)
                }
                UsageCard { kind:"memory"; title:"RAM"; usage:Math.round(root.usageState.memory.usage); animationsEnabled:root.animationsEnabled; Layout.fillWidth:true; Layout.fillHeight:true
                    metrics:[{label:"used",value:root.usageState.memory.usedGib.toFixed(1)+" GiB"},{label:"total",value:root.usageState.memory.total}]
                }
            }
            GridLayout { objectName:"usageBottomRow"; Layout.fillWidth:true; columns:root.compact ? 1 : 2; rowSpacing:16; columnSpacing:16
                UsageCard { kind:"cpu"; title:root.cleanCpu(root.usageState.cpu.name); usage:Math.round(root.usageState.cpu.usage); animationsEnabled:root.animationsEnabled; Layout.preferredWidth:root.compact ? -1 : 290; Layout.fillWidth:true; Layout.fillHeight:true
                    metrics:[{label:"temp",value:root.usageState.cpu.temp},{label:"speed",value:root.usageState.cpu.speed},{label:"cores",value:root.usageState.cpu.cores}]
                }
                UsageCard { kind:"gpu"; visible:root.gpu!==null; title:root.gpu ? root.cleanGpu(root.gpu.name) : ""; usage:root.gpu ? Math.round(root.gpu.usage) : 0; choices:root.usageState.gpus.map(g=>root.cleanGpu(g.name)); selectedIndex:root.gpuIndex; animationsEnabled:root.animationsEnabled; Layout.fillWidth:visible; Layout.fillHeight:true
                    metrics:root.gpu ? [{label:"temp",value:root.gpu.temp},{label:"vram",value:root.gpu.vram,visible:root.gpu.vram!=="None"}] : []
                    selectorViewport: viewport.interactive ? viewport : null
                    onSelectionRequested:index=>root.gpuIndex=index
                    onSelectorFocused: selector => root.focusSelector(selector)
                }
            }
        }
    }
}
