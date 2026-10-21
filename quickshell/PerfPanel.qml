import QtQuick

PanelBase {
    id: root
    property var bar
    implicitWidth: 360
    implicitHeight: column.implicitHeight

    Column {
        id: column
        width: root.implicitWidth
        spacing: 14

        Heading { width: parent.width; text: "Performance"; detail: "RX 9070 XT" }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18
            Ring { value: Stats.cpu / 100; label: "cpu"; detail: Stats.cputemp + "°C" }
            Ring { value: Stats.gpu / 100; label: "gpu"; detail: Stats.gputemp + "°C" }
            Ring { value: Stats.ram / 100; label: "ram"; detail: "memory" }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.separator }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 30
            Label { text: "<font color=\"" + Theme.accent + "\">↓</font> " + Stats.speed(Stats.down) }
            Label { text: "<font color=\"" + Theme.accent + "\">↑</font> " + Stats.speed(Stats.up) }
        }

        Footer { width: parent.width; text: "Open btop"; command: "kitty -e btop"; bar: root.bar }
    }
}
