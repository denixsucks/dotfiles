import QtQuick
import Quickshell

PanelBase {
    id: root
    property int month: clock.date.getMonth()
    property int year: clock.date.getFullYear()
    readonly property var days: {
        const first = new Date(year, month, 1);
        const start = (first.getDay() + 6) % 7;
        const cells = [];
        for (let i = 0; i < 42; i++)
            cells.push(new Date(year, month, 1 - start + i));
        return cells;
    }

    implicitWidth: 300
    implicitHeight: column.implicitHeight

    onActiveChanged: if (active) { month = clock.date.getMonth(); year = clock.date.getFullYear(); }

    function shift(step) {
        const d = new Date(year, month + step, 1);
        month = d.getMonth();
        year = d.getFullYear();
    }

    function sameDay(a, b) {
        return a.getDate() === b.getDate() && a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear();
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        id: column
        width: root.implicitWidth
        spacing: 8

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: 34
            font.bold: true
            color: Theme.fg
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
            color: Theme.dim
        }

        Rectangle { width: parent.width; height: 1; color: Theme.separator }

        Item {
            width: parent.width
            height: 30
            RoundButton { anchors.left: parent.left; size: 28; icon: ""; onClicked: root.shift(-1) }
            Label {
                anchors.centerIn: parent
                text: Qt.formatDate(new Date(root.year, root.month, 1), "MMMM yyyy")
                font.bold: true
                color: Theme.fg
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { root.month = clock.date.getMonth(); root.year = clock.date.getFullYear(); }
                }
            }
            RoundButton { anchors.right: parent.right; size: 28; icon: ""; onClicked: root.shift(1) }
        }

        Grid {
            columns: 7
            width: parent.width

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Label {
                    required property string modelData
                    required property int index
                    width: column.width / 7
                    height: 26
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: index >= 5 ? Theme.accent : Theme.faint
                    font.pixelSize: Theme.fontSize - 2
                }
            }

            Repeater {
                model: root.days
                Item {
                    id: day
                    required property var modelData
                    readonly property bool today: root.sameDay(modelData, clock.date)
                    readonly property bool inMonth: modelData.getMonth() === root.month
                    width: column.width / 7
                    height: 34

                    Rectangle {
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        color: day.today ? Theme.accent : hover.containsMouse ? Theme.hover : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                    Label {
                        anchors.centerIn: parent
                        text: day.modelData.getDate()
                        font.bold: day.today
                        color: day.today ? Theme.onAccent : day.inMonth ? Theme.fg : Theme.faint
                        opacity: day.inMonth ? 1 : 0.5
                    }
                    MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true }
                }
            }
        }
    }
}
