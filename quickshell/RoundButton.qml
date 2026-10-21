import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property bool checked: false
    property int size: 32
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: checked ? Theme.accent : area.containsMouse ? Theme.hover : Theme.track
    Behavior on color { ColorAnimation { duration: 150 } }
    scale: area.pressed ? 0.92 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }

    Label {
        anchors.centerIn: parent
        text: root.icon
        color: root.checked ? Theme.onAccent : Theme.fg
        font.pixelSize: Theme.fontSize + 2
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
