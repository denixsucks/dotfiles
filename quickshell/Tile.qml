import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property string detail: ""
    property bool checked: false
    signal clicked()

    implicitWidth: 160
    implicitHeight: 58
    radius: 14
    color: checked ? Theme.accent : area.containsMouse ? Theme.hover : Theme.track
    Behavior on color { ColorAnimation { duration: 160 } }
    scale: area.pressed ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }

    Row {
        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 12
        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
            font.pixelSize: Theme.fontSize + 4
            color: root.checked ? Theme.onAccent : Theme.fg
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            Label {
                text: root.text
                font.bold: true
                color: root.checked ? Theme.onAccent : Theme.fg
                width: root.width - 60
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: Theme.fontSize - 4
                elide: Text.ElideRight
            }
            Label {
                visible: root.detail !== ""
                text: root.detail
                textFormat: Text.PlainText
                width: root.width - 60
                elide: Text.ElideRight
                font.pixelSize: Theme.fontSize - 2
                color: root.checked ? Theme.onAccent : Theme.faint
                opacity: root.checked ? 0.75 : 1
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
