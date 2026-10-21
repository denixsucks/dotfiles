import QtQuick
import Quickshell
import Quickshell.Widgets

PanelBase {
    id: root
    property var bar
    readonly property var player: Media.player

    implicitWidth: 380
    implicitHeight: column.implicitHeight

    Timer {
        interval: 1000
        repeat: true
        running: root.active && Media.playing
        onTriggered: if (root.player) root.player.positionChanged()
    }

    Column {
        id: column
        width: root.implicitWidth
        spacing: 12

        Row {
            spacing: 14

            ClippingRectangle {
                width: 112
                height: 112
                radius: 12
                color: Theme.track
                Image {
                    anchors.fill: parent
                    source: root.player ? root.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(256, 256)
                }
                Label {
                    anchors.centerIn: parent
                    visible: !root.player || !root.player.trackArtUrl
                    text: ""
                    font.pixelSize: 40
                    color: Theme.faint
                }
            }

            Column {
                width: root.implicitWidth - 126
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Label {
                    width: parent.width
                    text: root.player ? (root.player.trackTitle || "Nothing playing") : "Nothing playing"
                    textFormat: Text.PlainText
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.bold: true
                    font.pixelSize: Theme.fontSize + 3
                }
                Label {
                    width: parent.width
                    text: root.player ? root.player.trackArtist : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.accent
                }
                Label {
                    width: parent.width
                    text: root.player ? root.player.identity : ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.faint
                    font.pixelSize: Theme.fontSize - 2
                }
            }
        }

        Column {
            width: parent.width
            spacing: 2
            visible: root.player !== null && root.player.lengthSupported && root.player.length > 0

            Slider {
                width: parent.width
                value: root.player && root.player.length > 0 ? root.player.position / root.player.length : 0
                onMoved: v => { if (root.player && root.player.canSeek) root.player.position = v * root.player.length; }
            }
            Item {
                width: parent.width
                height: 16
                Label { anchors.left: parent.left; text: root.player ? Media.time(root.player.position) : ""; color: Theme.faint; font.pixelSize: Theme.fontSize - 2 }
                Label { anchors.right: parent.right; text: root.player ? Media.time(root.player.length) : ""; color: Theme.faint; font.pixelSize: Theme.fontSize - 2 }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18
            RoundButton { size: 38; icon: ""; onClicked: if (root.player) root.player.previous() }
            RoundButton {
                size: 48
                icon: Media.playing ? "" : ""
                checked: true
                onClicked: if (root.player) root.player.togglePlaying()
            }
            RoundButton { size: 38; icon: ""; onClicked: if (root.player) root.player.next() }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            visible: Media.players.length > 1
            Repeater {
                model: Media.players
                Rectangle {
                    required property var modelData
                    width: name.implicitWidth + 16
                    height: 24
                    radius: 12
                    color: modelData === root.player ? Theme.selected : Theme.track
                    Label { id: name; anchors.centerIn: parent; text: modelData.identity; font.pixelSize: Theme.fontSize - 2; color: Theme.dim }
                }
            }
        }
    }
}
