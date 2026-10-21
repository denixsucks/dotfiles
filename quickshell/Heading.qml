import QtQuick

Item {
    id: root
    property string text: ""
    property string detail: ""
    default property alias extra: slot.data
    implicitWidth: 320
    implicitHeight: 28

    Label {
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        text: root.text
        font.bold: true
        font.pixelSize: Theme.fontSize + 1
        color: Theme.fg
    }
    Label {
        anchors { left: parent.left; leftMargin: 90; right: slot.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
        text: root.detail
        textFormat: Text.PlainText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignRight
        color: Theme.faint
        font.pixelSize: Theme.fontSize - 2
    }
    Row {
        id: slot
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        spacing: 6
    }
}
