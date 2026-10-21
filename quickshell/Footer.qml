import QtQuick
import Quickshell

Rectangle {
    id: root
    property string text: "Settings"
    property string command: ""
    property var bar
    implicitWidth: 320
    implicitHeight: 32
    radius: 8
    color: area.containsMouse ? Theme.hover : "transparent"
    border.width: 1
    border.color: Theme.separator

    Label {
        anchors.centerIn: parent
        text: "  " + root.text
        color: Theme.dim
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Quickshell.execDetached(["sh", "-c", root.command]);
            if (root.bar)
                root.bar.closePopout();
        }
    }
}
