import QtQuick
import QtQuick.Layouts

// Layout adapted from SystemUsageContent.qml at the pinned Minflair revision.
Item {
    id:root
    required property var usageState
    property bool animationsEnabled:true
    property real availableWidth:650
    readonly property bool compact:availableWidth < 650
    property int diskIndex:0
    property int gpuIndex:0
    readonly property var disk:usageState.disks.length ? usageState.disks[Math.min(diskIndex,usageState.disks.length-1)] : null
    readonly property var gpu:usageState.hasGpu && usageState.gpus.length ? usageState.gpus[Math.min(gpuIndex,usageState.gpus.length-1)] : null
    objectName:"systemUsage"; implicitWidth:compact ? Math.max(220, availableWidth) : 650; implicitHeight:mainLayout.implicitHeight; width:implicitWidth; height:implicitHeight
    function cleanCpu(name) { if(!name) return "CPU"; return name.replace(/\(R\)|\(TM\)/g,"").replace(/\s*(?:Processor|CPU|APU|\d+-Core|\d+\s*cores?|with.*Graphics)\s*/gi," ").replace(/@\s*\d+(?:\.\d+)?\s*[Gg][Hh][Zz]/g,"").replace(/\s+/g," ").trim() }
    function cleanGpu(name) { if(!name) return "GPU"; return name.replace(/\(R\)|\(TM\)/g,"").replace(/\s*(?:Corporation|Graphics\s*Controller|Graphics|Laptop\s*GPU|Mobile|PCIe|DirectX)\s*/gi," ").replace(/\s+/g," ").trim() }
    function diskLabel(d) { if(!d) return ""; return /^[0-9a-f]{8}-/i.test(d.name) ? d.name.substring(0,8)+"…" : d.name }
    Connections { target:root.usageState; function onDisksChanged(){if(root.diskIndex>=root.usageState.disks.length) root.diskIndex=0} function onGpusChanged(){if(root.gpuIndex>=root.usageState.gpus.length) root.gpuIndex=0} }
    ColumnLayout {
        id:mainLayout; anchors.fill:parent; spacing:16
        GridLayout { objectName:"usageTopRow"; Layout.fillWidth:true; columns:root.compact ? 1 : 2; rowSpacing:16; columnSpacing:16
            UsageCard { kind:"storage"; icon:"▣"; title:root.diskLabel(root.disk); usage:root.disk ? root.disk.usage : 0; choices:root.usageState.disks.map(d=>root.diskLabel(d)); selectedIndex:root.diskIndex; animationsEnabled:root.animationsEnabled; Layout.preferredWidth:root.compact ? -1 : 380; Layout.fillWidth:root.compact; Layout.fillHeight:true
                metrics:root.disk ? [{label:"used",value:root.disk.usedGib.toFixed(1)+" GiB"},{label:"total",value:root.disk.totalGib.toFixed(1)+" GiB"},{label:"mount",value:root.disk.mount==="/" ? "/" : root.disk.mount.split("/").pop()}] : []
                onSelectionRequested:index=>root.diskIndex=index
            }
            UsageCard { kind:"memory"; icon:"▤"; title:"RAM"; usage:Math.round(root.usageState.memory.usage); animationsEnabled:root.animationsEnabled; Layout.fillWidth:true; Layout.fillHeight:true
                metrics:[{label:"used",value:root.usageState.memory.usedGib.toFixed(1)+" GiB"},{label:"total",value:root.usageState.memory.total}]
            }
        }
        GridLayout { objectName:"usageBottomRow"; Layout.fillWidth:true; columns:root.compact ? 1 : 2; rowSpacing:16; columnSpacing:16
            UsageCard { kind:"cpu"; icon:"▦"; title:root.cleanCpu(root.usageState.cpu.name); usage:Math.round(root.usageState.cpu.usage); animationsEnabled:root.animationsEnabled; Layout.preferredWidth:root.compact ? -1 : 290; Layout.fillWidth:true; Layout.fillHeight:true
                metrics:[{label:"temp",value:root.usageState.cpu.temp},{label:"speed",value:root.usageState.cpu.speed},{label:"cores",value:root.usageState.cpu.cores}]
            }
            UsageCard { kind:"gpu"; icon:"◇"; visible:root.gpu!==null; title:root.gpu ? root.cleanGpu(root.gpu.name) : ""; usage:root.gpu ? Math.round(root.gpu.usage) : 0; choices:root.usageState.gpus.map(g=>root.cleanGpu(g.name)); selectedIndex:root.gpuIndex; animationsEnabled:root.animationsEnabled; Layout.fillWidth:visible; Layout.fillHeight:true
                metrics:root.gpu ? [{label:"temp",value:root.gpu.temp},{label:"vram",value:root.gpu.vram,visible:root.gpu.vram!=="None"}] : []
                onSelectionRequested:index=>root.gpuIndex=index
            }
        }
    }
}
