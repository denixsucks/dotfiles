import QtQuick

Item {
    id: root
    default property alias content: row.data
    property bool separator: false
    property bool hovered: mouse.containsMouse
    signal clicked(var mouse)
    signal scrolled(var wheel)

    implicitWidth: row.implicitWidth + 14
    implicitHeight: Theme.height

    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        radius: Theme.radius
        color: root.hovered ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }
    }

    Rectangle {
        visible: root.separator
        width: 1
        height: parent.height - 10
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.separator
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => root.clicked(event)
        onWheel: event => root.scrolled(event)
    }
}
