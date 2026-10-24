import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: root
    property var modelData: null
    property var screen: modelData
    property bool paintBar: true

    PanelWindow {
        screen: root.screen
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "quickshell-frame"
        WlrLayershell.layer: WlrLayer.Top

        Canvas {
            id: canvas
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            Connections {
                target: Theme
                function onSurfaceChanged() { canvas.requestPaint(); }
                function onRimChanged() { canvas.requestPaint(); }
                function onAccentChanged() { canvas.requestPaint(); }
                function onTrackChanged() { canvas.requestPaint(); }
                function onFgChanged() { canvas.requestPaint(); }
            }

            onPaint: {
                const ctx = getContext("2d");
                const t = Theme.frame;
                const r = Theme.frameRadius;
                const x = t, y = t, w = width - 2 * t, h = height - t - Theme.height;

                function inner(inset) {
                    const a = x + inset, b = y + inset, c = x + w - inset, d = y + h - inset;
                    ctx.moveTo(a + r, b);
                    ctx.lineTo(c - r, b);
                    ctx.arcTo(c, b, c, b + r, r);
                    ctx.lineTo(c, d - r);
                    ctx.arcTo(c, d, c - r, d, r);
                    ctx.lineTo(a + r, d);
                    ctx.arcTo(a, d, a, d - r, r);
                    ctx.lineTo(a, b + r);
                    ctx.arcTo(a, b, a + r, b, r);
                    ctx.closePath();
                }

                ctx.reset();
                ctx.fillStyle = Theme.surface;
                ctx.fillRule = Qt.OddEvenFill;
                ctx.beginPath();
                ctx.rect(0, 0, width, root.paintBar ? height : height - Theme.height);
                inner(0);
                ctx.fill();

                ctx.beginPath();
                inner(0.5);
                ctx.lineWidth = 1;
                ctx.strokeStyle = Theme.rim;
                ctx.stroke();
            }
        }
    }

    Variants {
        model: ["left", "right", "top"]

        PanelWindow {
            required property string modelData
            screen: root.screen
            anchors {
                left: modelData !== "right"
                right: modelData !== "left"
                top: true
                bottom: modelData !== "top"
            }
            implicitWidth: Theme.frame
            implicitHeight: Theme.frame
            exclusiveZone: Theme.frame
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "quickshell-frame-zone"
        }
    }
}
