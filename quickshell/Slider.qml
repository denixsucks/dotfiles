import QtQuick

Item {
    id: root
    property real value: 0
    property bool muted: false
    signal moved(real value)

    implicitWidth: 220
    implicitHeight: 24

    function set(x) {
        moved(Math.max(0, Math.min(1, x / width)));
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 8
        radius: 4
        color: Theme.track

        Rectangle {
            width: Math.max(parent.height, parent.width * Math.min(1, root.value))
            height: parent.height
            radius: 4
            color: root.muted ? Theme.faint : Theme.accent
            Behavior on width { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    Rectangle {
        width: 18
        height: 18
        radius: 9
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(root.width - width, root.width * Math.min(1, root.value) - width / 2))
        color: "#ffffff"
        border.width: 2
        border.color: root.muted ? Theme.faint : Theme.accent
        scale: area.pressed ? 1.2 : area.containsMouse ? 1.1 : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
        Behavior on x { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: event => root.set(event.x)
        onPositionChanged: event => { if (pressed) root.set(event.x); }
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + (event.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
