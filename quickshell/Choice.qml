import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property string detail: ""
    property bool selected: false
    default property alias extra: slot.data
    signal clicked()

    implicitWidth: 320
    implicitHeight: Math.max(34, slot.implicitHeight + 10)
    radius: 8
    color: selected ? Theme.selected : area.containsMouse ? Theme.hover : "transparent"
    border.width: selected ? 1 : 0
    border.color: Theme.pillBorder
    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    Row {
        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 10
        Label {
            width: 18
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
            color: root.selected ? Theme.accent : Theme.dim
        }
        Label {
            text: root.text
            textFormat: Text.PlainText
            width: Math.min(implicitWidth, root.width - 120)
            elide: Text.ElideRight
            color: root.selected ? Theme.fg : Theme.dim
        }
    }

    Row {
        id: slot
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 8
        Label {
            visible: root.detail !== ""
            text: root.detail
            color: Theme.faint
            font.pixelSize: Theme.fontSize - 2
        }
    }
}
