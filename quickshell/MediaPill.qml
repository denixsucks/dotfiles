import QtQuick
import Quickshell
import Quickshell.Widgets

Module {
    id: root
    readonly property var player: Media.player
    visible: player !== null

    ClippingRectangle {
        width: 18
        height: 18
        radius: 4
        color: Theme.track
        anchors.verticalCenter: parent.verticalCenter
        Image {
            anchors.fill: parent
            source: root.player ? root.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(64, 64)
        }
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        height: 16
        Repeater {
            model: Cava.bars
            Rectangle {
                required property int index
                width: 3
                radius: 1.5
                anchors.bottom: parent.bottom
                height: Math.max(2, 16 * (Cava.values[index] || 0))
                color: Theme.accent
                opacity: Media.playing ? 0.95 : 0.35
                Behavior on height { NumberAnimation { duration: 60 } }
            }
        }
    }

    Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.player ? (root.player.trackTitle || root.player.identity) : ""
        textFormat: Text.PlainText
        width: Math.min(implicitWidth, 180)
        elide: Text.ElideRight
        color: Media.playing ? Theme.fg : Theme.dim
    }
}
