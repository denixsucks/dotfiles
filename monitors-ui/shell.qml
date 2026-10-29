import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    settings.watchFiles: false

    property var theme: ({})
    property var monitors: []
    property real scale: 0.11
    readonly property string bin: Quickshell.env("HOME") + "/.local/bin/monitors"

    function col(name, fallback) {
        const c = theme.colors && theme.colors[name];
        return c ? Qt.rgba(c[0] / 255, c[1] / 255, c[2] / 255, c[3]) : fallback;
    }

    readonly property color fg: col("fg", "#f2f2f2")
    readonly property color dim: col("dim", "#b5b5b5")
    readonly property color faint: col("faint", "#8a8a8a")
    readonly property color accent: col("accent", "#e93a9a")
    readonly property color onAccent: col("onAccent", "#ffffff")
    readonly property color surface: col("surface", Qt.rgba(0.07, 0.07, 0.09, 0.85))
    readonly property color track: col("track", Qt.rgba(1, 1, 1, 0.14))
    readonly property color hover: col("hover", Qt.rgba(1, 1, 1, 0.1))
    readonly property string font: theme.font || "Terminess Nerd Font Propo"

    FileView {
        path: Quickshell.env("HOME") + "/.config/hypr/theme/theme.json"
        blockLoading: true
        onLoaded: root.theme = JSON.parse(text())
    }

    Process {
        running: true
        command: [root.bin, "json"]
        stdout: StdioCollector {
            onStreamFinished: root.monitors = JSON.parse(text)
        }
    }

    function update(index, changes) {
        const copy = monitors.map(m => Object.assign({}, m));
        Object.assign(copy[index], changes);
        monitors = normalize(copy);
    }

    function normalize(list) {
        if (list.length === 0)
            return list;
        const minX = Math.min(...list.map(m => m.x));
        const minY = Math.min(...list.map(m => m.y));
        return list.map(m => Object.assign({}, m, { x: m.x - minX, y: m.y - minY }));
    }

    function snap(index, rx, ry) {
        const me = monitors[index];
        let best = null, bestDist = Infinity;
        monitors.forEach((o, i) => {
            if (i === index)
                return;
            const spots = [
                { x: o.x - me.w, y: o.y },
                { x: o.x + o.w, y: o.y },
                { x: o.x, y: o.y - me.h },
                { x: o.x, y: o.y + o.h },
            ];
            spots.forEach(s => {
                const d = Math.hypot(s.x - rx, s.y - ry);
                if (d < bestDist) {
                    bestDist = d;
                    best = s;
                }
            });
        });
        return best || { x: rx, y: ry };
    }

    function toggle(index) {
        const on = monitors.filter(m => m.on).length;
        if (monitors[index].on && on <= 1) {
            shake.target = repeater.itemAt(index);
            shake.restart();
            return;
        }
        update(index, { on: !monitors[index].on });
    }

    function apply() {
        const args = [root.bin, "set"].concat(monitors.map(m => m.name + ":" + (m.on ? 1 : 0) + ":" + m.x + ":" + m.y));
        Quickshell.execDetached(args);
        Qt.quit();
    }

    PanelWindow {
        id: win
        color: "transparent"
        implicitWidth: 600
        implicitHeight: 400
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "monitors-ui"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Rectangle {
            id: card
            anchors.fill: parent
            radius: 16
            color: root.surface
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.16)
            focus: true
            Keys.onEscapePressed: Qt.quit()
            Keys.onReturnPressed: root.apply()
            Keys.onEnterPressed: root.apply()

            Text {
                x: 22
                y: 18
                text: "displays"
                color: root.fg
                font.family: root.font
                font.pixelSize: 20
                font.bold: true
            }
            Text {
                anchors { right: parent.right; rightMargin: 22; top: parent.top; topMargin: 24 }
                text: "click to turn on/off  ·  drag to arrange"
                color: root.faint
                font.family: root.font
                font.pixelSize: 12
            }

            Item {
                id: stage
                x: 20
                y: 60
                width: parent.width - 40
                height: 250

                readonly property real totalW: root.monitors.length ? Math.max(...root.monitors.map(m => m.x + m.w)) : 1
                readonly property real totalH: root.monitors.length ? Math.max(...root.monitors.map(m => m.y + m.h)) : 1
                readonly property real s: Math.min((width - 40) / totalW, (height - 30) / totalH, root.scale)
                readonly property real ox: (width - totalW * s) / 2
                readonly property real oy: (height - totalH * s) / 2

                Repeater {
                    id: repeater
                    model: root.monitors.length

                    Rectangle {
                        id: rect
                        required property int index
                        readonly property var m: root.monitors[index]
                        property bool dragging: false

                        width: m.w * stage.s
                        height: m.h * stage.s
                        radius: 10
                        color: m.on ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, area.containsMouse ? 0.32 : 0.22) : (area.containsMouse ? root.hover : "transparent")
                        border.width: 2
                        border.color: m.on ? root.accent : root.faint
                        opacity: m.on ? 1 : 0.6
                        z: dragging ? 10 : 1

                        Binding on x { when: !rect.dragging; value: stage.ox + rect.m.x * stage.s; restoreMode: Binding.RestoreNone }
                        Binding on y { when: !rect.dragging; value: stage.oy + rect.m.y * stage.s; restoreMode: Binding.RestoreNone }
                        Behavior on x { enabled: !rect.dragging; NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
                        Behavior on y { enabled: !rect.dragging; NumberAnimation { duration: 220; easing.type: Easing.OutQuint } }
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Column {
                            anchors.centerIn: parent
                            spacing: 4
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: ""
                                color: rect.m.on ? root.accent : root.faint
                                font.family: root.font
                                font.pixelSize: 26
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: rect.m.name
                                color: root.fg
                                font.family: root.font
                                font.pixelSize: 14
                                font.bold: true
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: rect.m.desc.replace(/^(LG Electronics|Lenovo Group Limited)\s*/, "")
                                color: root.dim
                                font.family: root.font
                                font.pixelSize: 11
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: rect.m.on ? (rect.m.w + "×" + rect.m.h) : "off"
                                color: rect.m.on ? root.dim : root.faint
                                font.family: root.font
                                font.pixelSize: 11
                            }
                        }

                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: rect.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                            drag.target: rect
                            drag.threshold: 6
                            onPressed: rect.dragging = false
                            onPositionChanged: if (drag.active) rect.dragging = true
                            onReleased: {
                                if (rect.dragging) {
                                    const rx = (rect.x - stage.ox) / stage.s;
                                    const ry = (rect.y - stage.oy) / stage.s;
                                    const spot = root.snap(rect.index, rx, ry);
                                    rect.dragging = false;
                                    root.update(rect.index, { x: Math.round(spot.x), y: Math.round(spot.y) });
                                }
                            }
                            onClicked: if (!rect.dragging) root.toggle(rect.index)
                        }
                    }
                }
            }

            SequentialAnimation {
                id: shake
                property Item target
                NumberAnimation { target: shake.target; property: "rotation"; to: -4; duration: 60 }
                NumberAnimation { target: shake.target; property: "rotation"; to: 4; duration: 80 }
                NumberAnimation { target: shake.target; property: "rotation"; to: 0; duration: 60 }
            }

            Row {
                anchors { right: parent.right; rightMargin: 20; bottom: parent.bottom; bottomMargin: 18 }
                spacing: 10

                Rectangle {
                    width: 110
                    height: 36
                    radius: 10
                    color: cancelArea.containsMouse ? root.hover : root.track
                    Text { anchors.centerIn: parent; text: "cancel"; color: root.fg; font.family: root.font; font.pixelSize: 14 }
                    MouseArea { id: cancelArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
                Rectangle {
                    width: 110
                    height: 36
                    radius: 10
                    color: root.accent
                    opacity: applyArea.containsMouse ? 0.85 : 1
                    Text { anchors.centerIn: parent; text: "apply"; color: root.onAccent; font.family: root.font; font.pixelSize: 14; font.bold: true }
                    MouseArea { id: applyArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.apply() }
                }
            }
        }
    }
}
