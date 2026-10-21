import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

Row {
    id: root
    required property var window
    spacing: 4

    Repeater {
        model: SystemTray.items

        Item {
            id: entry
            required property var modelData
            implicitWidth: 22
            implicitHeight: Theme.height

            Rectangle {
                anchors.centerIn: parent
                width: 22
                height: 22
                radius: Theme.radius
                color: area.containsMouse ? Theme.hover : "transparent"
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: entry.modelData.icon
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: event => {
                    const item = entry.modelData;
                    const pos = entry.mapToItem(root.window.contentItem, 0, entry.height);
                    if (event.button === Qt.LeftButton && !item.onlyMenu)
                        item.activate();
                    else if (event.button === Qt.MiddleButton)
                        item.secondaryActivate();
                    else if (item.hasMenu)
                        item.display(root.window, pos.x, pos.y);
                }
                onWheel: wheel => entry.modelData.scroll(wheel.angleDelta.y, false)
            }
        }
    }
}
