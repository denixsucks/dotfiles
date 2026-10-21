import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: root
    required property var bar
    property string current: ""
    property string shown: ""
    property real anchorX: 0
    readonly property bool open: current !== ""
    readonly property int corner: 14
    readonly property Item panel: shown === "sound" ? sound : shown === "wifi" ? wifi : calendar
    readonly property real targetW: panel.implicitWidth + 36
    readonly property real targetH: open ? panel.implicitHeight + 30 : 0

    onCurrentChanged: if (current !== "") shown = current

    function toggle(name, item) {
        const p = item.mapToItem(null, item.width / 2, 0);
        anchorX = p.x;
        current = current === name ? "" : name;
    }

    screen: bar.screen
    anchors { top: true; left: true; right: true }
    margins.top: Theme.height
    exclusionMode: ExclusionMode.Ignore
    implicitHeight: 620
    color: "transparent"
    visible: open || card.height > 0.5
    mask: Region { item: frame }
    WlrLayershell.namespace: "quickshell-popout"
    WlrLayershell.keyboardFocus: open && current === "wifi" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    HyprlandFocusGrab {
        windows: [root, root.bar]
        active: root.open
        onCleared: root.current = ""
    }

    Item {
        id: frame
        x: Math.max(6, Math.min(root.width - width - 6, root.anchorX - width / 2))
        width: root.targetW + root.corner * 2
        height: card.height
        Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }
        Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }

        Corner { x: 0; size: root.corner; opacity: Math.min(1, card.height / root.corner) }
        Corner { x: frame.width - root.corner; size: root.corner; mirrored: true; opacity: Math.min(1, card.height / root.corner) }

        Rectangle {
            id: card
            x: root.corner
            width: frame.width - root.corner * 2
            height: root.targetH
            clip: true
            bottomLeftRadius: Theme.panelRadius
            bottomRightRadius: Theme.panelRadius
            border.width: 0
            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.glassBottom }
                GradientStop { position: 0.12; color: Theme.panel }
                GradientStop { position: 1.0; color: Theme.panelBottom }
            }
            Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 1
                color: Theme.panelEdge
                opacity: 0.6
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 14
                width: root.panel.implicitWidth
                height: root.panel.implicitHeight

                SoundPanel { id: sound; active: root.open && root.shown === "sound"; bar: root.bar }
                WifiPanel { id: wifi; active: root.open && root.shown === "wifi"; bar: root.bar }
                CalendarPanel { id: calendar; active: root.open && root.shown === "calendar" }
            }
        }
    }
}
