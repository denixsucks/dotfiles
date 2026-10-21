import QtQuick
import Quickshell
import Quickshell.Widgets

PanelBase {
    id: root
    property var bar
    property var menu: null
    property var stack: []
    readonly property var current: stack.length > 0 ? stack[stack.length - 1] : menu

    implicitWidth: 260
    implicitHeight: column.implicitHeight

    onMenuChanged: stack = []

    function label(text) {
        return (text || "").replace(/_([^_])/g, "$1").replace(/__/g, "_");
    }

    QsMenuOpener {
        id: opener
        menu: root.current
    }

    Column {
        id: column
        width: root.implicitWidth
        spacing: 2

        Choice {
            visible: root.stack.length > 0
            width: parent.width
            icon: ""
            text: "back"
            onClicked: root.stack = root.stack.slice(0, -1)
        }

        Repeater {
            model: opener.children

            Item {
                id: entry
                required property var modelData
                width: column.width
                height: modelData.isSeparator ? 9 : 32

                Rectangle {
                    visible: entry.modelData.isSeparator
                    anchors.centerIn: parent
                    width: parent.width - 16
                    height: 1
                    color: Theme.separator
                }

                Rectangle {
                    visible: !entry.modelData.isSeparator
                    anchors.fill: parent
                    radius: 8
                    color: area.containsMouse && entry.modelData.enabled ? Theme.hover : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }
                }

                Row {
                    visible: !entry.modelData.isSeparator
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 10
                    opacity: entry.modelData.enabled ? 1 : 0.4

                    Item {
                        width: 16
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        IconImage {
                            anchors.fill: parent
                            visible: entry.modelData.icon !== "" && entry.modelData.buttonType === QsMenuButtonType.None
                            source: entry.modelData.icon
                        }
                        Rectangle {
                            anchors.fill: parent
                            visible: entry.modelData.buttonType !== QsMenuButtonType.None
                            radius: entry.modelData.buttonType === QsMenuButtonType.RadioButton ? 8 : 4
                            color: entry.modelData.checkState === Qt.Checked ? Theme.accent : "transparent"
                            border.width: 1
                            border.color: entry.modelData.checkState === Qt.Checked ? Theme.accent : Theme.faint
                            Label {
                                anchors.centerIn: parent
                                visible: entry.modelData.checkState === Qt.Checked
                                text: entry.modelData.buttonType === QsMenuButtonType.RadioButton ? "" : ""
                                color: Theme.onAccent
                                font.pixelSize: entry.modelData.buttonType === QsMenuButtonType.RadioButton ? 7 : 10
                            }
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        width: column.width - 64
                        text: root.label(entry.modelData.text)
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                    }
                }

                Label {
                    visible: entry.modelData.hasChildren
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    text: ""
                    color: Theme.faint
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    enabled: !entry.modelData.isSeparator && entry.modelData.enabled
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (entry.modelData.hasChildren) {
                            root.stack = root.stack.concat([entry.modelData]);
                        } else {
                            entry.modelData.triggered();
                            root.bar.closePopout();
                        }
                    }
                }
            }
        }
    }
}
