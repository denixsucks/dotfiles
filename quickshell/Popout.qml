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
    readonly property var panels: ({ sound: sound, wifi: wifi, calendar: calendar, media: media, perf: perf, osd: osd, dash: dash, tray: tray })
    readonly property Item panel: panels[shown] || calendar
    readonly property real targetW: panel.implicitWidth + 36
    readonly property real targetH: open ? panel.implicitHeight + 30 : 0

    onCurrentChanged: if (current !== "") shown = current

    property bool snap: false

    function place(name, item) {
        const p = item.mapToItem(null, item.width / 2, 0);
        if (!open && card.height < 1) {
            snap = true;
            anchorX = p.x;
            current = name;
            Qt.callLater(() => snap = false);
        } else {
            anchorX = p.x;
            current = name;
        }
    }

    function show(name, item) {
        place(name, item);
    }

    function toggle(name, item) {
        if (current === name)
            current = "";
        else
            place(name, item);
    }

    screen: bar.screen
    anchors { bottom: true; left: true; right: true }
    margins.bottom: Theme.height
    exclusionMode: ExclusionMode.Ignore
    implicitHeight: 620
    color: "transparent"
    visible: open || card.height > 0.5
    mask: Region { item: frame }
    WlrLayershell.namespace: "quickshell-popout"
    WlrLayershell.keyboardFocus: open && current === "wifi" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    HyprlandFocusGrab {
        windows: [root, root.bar]
        active: root.open && root.current !== "osd"
        onCleared: root.current = ""
    }

    Item {
        id: frame
        x: Math.max(Theme.frame, Math.min(root.width - width - Theme.frame, root.anchorX - width / 2))
        y: root.height - height
        width: root.targetW + root.corner * 2
        height: card.height
        Behavior on x { enabled: !root.snap; NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }
        Behavior on width { enabled: !root.snap; NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }

        Corner { x: 0; y: frame.height - root.corner; size: root.corner; opacity: Math.min(1, card.height / root.corner) }
        Corner { x: frame.width - root.corner; y: frame.height - root.corner; size: root.corner; mirrored: true; opacity: Math.min(1, card.height / root.corner) }

        Rectangle {
            id: card
            x: root.corner
            width: frame.width - root.corner * 2
            height: root.targetH
            clip: true
            topLeftRadius: Theme.panelRadius
            topRightRadius: Theme.panelRadius
            color: Theme.surface
            Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: Theme.panelRadius; rightMargin: Theme.panelRadius }
                height: 1
                color: Theme.rim
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 14
                width: root.panel.implicitWidth
                height: root.panel.implicitHeight

                SoundPanel { id: sound; active: root.open && root.shown === "sound"; bar: root.bar }
                WifiPanel { id: wifi; active: root.open && root.shown === "wifi"; bar: root.bar }
                CalendarPanel { id: calendar; active: root.open && root.shown === "calendar" }
                MediaPanel { id: media; active: root.open && root.shown === "media"; bar: root.bar }
                PerfPanel { id: perf; active: root.open && root.shown === "perf"; bar: root.bar }
                OsdPanel { id: osd; active: root.open && root.shown === "osd" }
                DashPanel { id: dash; active: root.open && root.shown === "dash"; bar: root.bar }
                TrayMenuPanel { id: tray; active: root.open && root.shown === "tray"; bar: root.bar }
            }
        }
    }
}
