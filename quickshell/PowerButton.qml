import QtQuick
import Quickshell

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property string command: ""
    property bool armed: false

    implicitWidth: 118
    implicitHeight: 40
    radius: 12
    color: armed ? "#e0475b" : area.containsMouse ? Theme.hover : Theme.track
    Behavior on color { ColorAnimation { duration: 160 } }

    Timer { id: disarm; interval: 2500; onTriggered: root.armed = false }

    Label {
        anchors.centerIn: parent
        width: root.width - 16
        horizontalAlignment: Text.AlignHCenter
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: Theme.fontSize - 4
        elide: Text.ElideRight
        text: root.armed ? "sure?" : root.icon + "  " + root.text
        color: root.armed ? "#ffffff" : Theme.fg
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.armed) {
                root.armed = false;
                Quickshell.execDetached(["sh", "-c", root.command]);
            } else {
                root.armed = true;
                disarm.restart();
            }
        }
    }
}
