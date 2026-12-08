pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.Pipewire

QtObject {
    id: audio

    readonly property PwNode output: Pipewire.defaultAudioSink
    readonly property PwNode input: Pipewire.defaultAudioSource
    readonly property PwNodeAudio outputAudio: output?.ready ? output.audio : null
    readonly property PwNodeAudio inputAudio: input?.ready ? input.audio : null
    readonly property bool outputAvailable: outputAudio !== null
    readonly property bool inputAvailable: inputAudio !== null
    readonly property real outputVolume: (outputAudio?.volume ?? 0) * 100
    readonly property real inputVolume: (inputAudio?.volume ?? 0) * 100
    readonly property bool muted: outputAudio?.muted ?? false
    readonly property bool inputMuted: inputAudio?.muted ?? false
    readonly property var nodeModel: Pipewire.nodes
    readonly property var devices: nodeModel.values.filter(node => node.audio && !node.isStream)
    readonly property var outputs: devices.filter(node => node.isSink)
    readonly property var inputs: devices.filter(node => !node.isSink)
    readonly property var playbackStreams: nodeModel.values.filter(node => node.type === PwNodeType.AudioOutStream)
    readonly property var outputNames: outputs.map(node => node.description || node.nickname || node.name)
    readonly property var inputNames: inputs.map(node => node.description || node.nickname || node.name)
    readonly property int outputIndex: outputs.indexOf(output)
    readonly property int inputIndex: inputs.indexOf(input)

    readonly property PwObjectTracker tracker: PwObjectTracker {
        objects: [audio.output, audio.input].concat(audio.playbackStreams)
    }

    function selectOutput(index: int) {
        if (index >= 0 && index < outputs.length)
            Pipewire.preferredDefaultAudioSink = outputs[index]
    }

    function selectInput(index: int) {
        if (index >= 0 && index < inputs.length)
            Pipewire.preferredDefaultAudioSource = inputs[index]
    }

    function setOutputVolume(level: real) {
        if (outputAvailable)
            outputAudio.volume = level / 100
    }

    function setInputVolume(level: real) {
        if (inputAvailable)
            inputAudio.volume = level / 100
    }

    function setMuted(mute: bool) {
        if (outputAvailable)
            outputAudio.muted = mute
    }

    function setInputMuted(mute: bool) {
        if (inputAvailable)
            inputAudio.muted = mute
    }

    function setPlaybackVolume(id: int, level: real) {
        const node = playbackStreams.find(stream => stream.id === id)
        if (node?.ready)
            node.audio.volume = level / 100
    }

    function setPlaybackMuted(id: int, mute: bool) {
        const node = playbackStreams.find(stream => stream.id === id)
        if (node?.ready)
            node.audio.muted = mute
    }
}
