import QtQuick
import Quickshell.Services.Pipewire

PanelBase {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: !sink || !sink.audio || sink.audio.muted
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0

    implicitWidth: 260
    implicitHeight: 32

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Label {
            width: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.muted ? "" : root.volume < 0.34 ? "" : root.volume < 0.67 ? "" : ""
            color: root.muted ? Theme.faint : Theme.accent
            font.pixelSize: Theme.fontSize + 4
        }
        Slider {
            width: 176
            anchors.verticalCenter: parent.verticalCenter
            value: root.volume
            muted: root.muted
            onMoved: v => { if (root.sink) root.sink.audio.volume = v; }
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(root.volume * 100)
            color: Theme.dim
        }
    }
}
