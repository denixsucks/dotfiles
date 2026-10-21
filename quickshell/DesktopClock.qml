import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    anchors { top: true; left: true }
    margins { top: Theme.frame + 60; left: Theme.frame + 70 }
    implicitWidth: 360
    implicitHeight: 360
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "quickshell-desktop"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        spacing: 6
        Text {
            text: Qt.formatDateTime(clock.date, "HH")
            font.family: Theme.font
            font.pixelSize: 120
            font.bold: true
            color: Theme.accent
            style: Text.Raised
            styleColor: Theme.shadow
            height: 108
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            text: Qt.formatDateTime(clock.date, "mm")
            font.family: Theme.font
            font.pixelSize: 120
            font.bold: true
            color: Theme.fg
            style: Text.Raised
            styleColor: Theme.shadow
            height: 108
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM").toLowerCase()
            font.family: Theme.font
            font.pixelSize: 22
            color: Theme.fg
            style: Text.Outline
            styleColor: Theme.shadow
        }
    }
}
