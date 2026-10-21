import QtQuick
import Quickshell
import Quickshell.Hyprland

Item {
    id: root
    required property var monitor
    readonly property int offset: monitor && monitor.name === "HDMI-A-2" ? 10 : 0
    readonly property int activeTag: monitor && monitor.activeWorkspace ? (monitor.activeWorkspace.id - 1) % 10 + 1 : 1

    implicitWidth: row.implicitWidth + 8
    implicitHeight: Theme.height

    function occupied(tag) {
        const id = offset + tag;
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id)
                return list[i].toplevels.values.length > 0;
        }
        return false;
    }

    function go(tag) {
        Quickshell.execDetached(["hyprctl", "eval", "goto_tag_global(" + tag + ")"]);
    }

    Rectangle {
        id: pill
        readonly property Item target: repeater.count >= root.activeTag ? repeater.itemAt(root.activeTag - 1) : null
        x: target ? row.x + target.x : 0
        width: target ? target.width : 0
        height: Theme.height - 8
        anchors.verticalCenter: parent.verticalCenter
        radius: Theme.radius
        color: Theme.pill
        border.width: 1
        border.color: Theme.pillBorder
        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: 4

        Repeater {
            id: repeater
            model: 10

            Item {
                id: tag
                required property int index
                readonly property int number: index + 1
                readonly property bool active: number === root.activeTag
                readonly property bool used: {
                    Hyprland.workspaces.values;
                    return root.occupied(number);
                }

                visible: used || active
                implicitWidth: label.implicitWidth + 14
                implicitHeight: Theme.height

                Label {
                    id: label
                    anchors.centerIn: parent
                    text: tag.number
                    font.bold: tag.active
                    color: tag.active ? Theme.accent : tag.used ? Theme.fg : Theme.faint
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.go(tag.number)
                    onWheel: wheel => root.go(wheel.angleDelta.y > 0 ? (root.activeTag + 8) % 10 + 1 : root.activeTag % 10 + 1)
                }
            }
        }
    }
}
