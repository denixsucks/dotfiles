import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

PanelBase {
    id: root
    property var bar
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var nodes: Pipewire.nodes.values
    readonly property var sinks: nodes.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: nodes.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var apps: nodes.filter(n => n.audio && n.isSink && n.isStream)

    implicitWidth: 340
    implicitHeight: column.implicitHeight

    function label(node) {
        if (!node)
            return "";
        const p = node.properties || {};
        return p["application.name"] || node.nickname || node.description || node.name;
    }

    function volume(node) {
        return node && node.audio ? node.audio.volume : 0;
    }

    function muted(node) {
        return !node || !node.audio || node.audio.muted;
    }

    PwObjectTracker { objects: root.nodes }

    Column {
        id: column
        width: root.implicitWidth
        spacing: 10

        Heading { width: parent.width; text: "Output"; detail: root.label(root.sink) }

        Row {
            spacing: 12
            RoundButton {
                icon: root.muted(root.sink) ? "" : ""
                checked: !root.muted(root.sink)
                onClicked: if (root.sink) root.sink.audio.muted = !root.sink.audio.muted
            }
            Slider {
                width: 236
                anchors.verticalCenter: parent.verticalCenter
                value: root.volume(root.sink)
                muted: root.muted(root.sink)
                onMoved: v => { if (root.sink) root.sink.audio.volume = v; }
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                text: Math.round(root.volume(root.sink) * 100) + "%"
                color: Theme.dim
            }
        }

        Column {
            width: parent.width
            spacing: 2
            visible: root.sinks.length > 1
            Repeater {
                model: root.sinks
                Choice {
                    required property var modelData
                    width: parent.width
                    icon: ""
                    text: root.label(modelData)
                    selected: root.sink === modelData
                    onClicked: Pipewire.preferredDefaultAudioSink = modelData
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.separator }

        Heading { width: parent.width; text: "Input"; detail: root.label(root.source) }

        Row {
            spacing: 12
            visible: root.source !== null
            RoundButton {
                icon: root.muted(root.source) ? "" : ""
                checked: !root.muted(root.source)
                onClicked: if (root.source) root.source.audio.muted = !root.source.audio.muted
            }
            Slider {
                width: 236
                anchors.verticalCenter: parent.verticalCenter
                value: root.volume(root.source)
                muted: root.muted(root.source)
                onMoved: v => { if (root.source) root.source.audio.volume = v; }
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                text: Math.round(root.volume(root.source) * 100) + "%"
                color: Theme.dim
            }
        }

        Column {
            width: parent.width
            spacing: 2
            visible: root.sources.length > 1
            Repeater {
                model: root.sources
                Choice {
                    required property var modelData
                    width: parent.width
                    icon: ""
                    text: root.label(modelData)
                    selected: root.source === modelData
                    onClicked: Pipewire.preferredDefaultAudioSource = modelData
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.separator; visible: root.apps.length > 0 }

        Heading { width: parent.width; text: "Apps"; visible: root.apps.length > 0 }

        Repeater {
            model: root.apps
            Column {
                required property var modelData
                width: column.width
                spacing: 2
                Label {
                    text: root.label(modelData)
                    textFormat: Text.PlainText
                    width: parent.width
                    elide: Text.ElideRight
                    color: Theme.dim
                    font.pixelSize: Theme.fontSize - 1
                }
                Row {
                    spacing: 12
                    Slider {
                        width: 280
                        value: root.volume(modelData)
                        muted: root.muted(modelData)
                        onMoved: v => modelData.audio.volume = v
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Math.round(root.volume(modelData) * 100) + "%"
                        color: Theme.faint
                        font.pixelSize: Theme.fontSize - 1
                    }
                }
            }
        }

        Footer { width: parent.width; text: "Sound settings"; command: "kcmshell6 kcm_pulseaudio"; bar: root.bar }
    }
}
