import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    required property var screen

    anchors { top: true; left: true }
    margins { top: Theme.frame + 60; left: Theme.frame + 70 }
    implicitWidth: 360
    implicitHeight: 300
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "quickshell-desktop"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        spacing: -18
        Text {
            text: Qt.formatDateTime(clock.date, "HH")
            font.family: Theme.font
            font.pixelSize: 120
            font.bold: true
            color: Theme.accent
            style: Text.Raised
            styleColor: Theme.shadow
        }
        Text {
            text: Qt.formatDateTime(clock.date, "mm")
            font.family: Theme.font
            font.pixelSize: 120
            font.bold: true
            color: Theme.fg
            style: Text.Raised
            styleColor: Theme.shadow
        }
        Text {
            topPadding: 22
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM").toLowerCase()
            font.family: Theme.font
            font.pixelSize: 22
            color: Theme.fg
            style: Text.Raised
            styleColor: Theme.shadow
        }
    }
}
