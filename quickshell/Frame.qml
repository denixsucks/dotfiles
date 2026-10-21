import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: root
    required property var screen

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
            onPaint: {
                const ctx = getContext("2d");
                const t = Theme.frame;
                const top = Theme.height;
                const r = Theme.frameRadius;
                const x = t, y = top, w = width - 2 * t, h = height - top - t;
                ctx.reset();
                ctx.fillStyle = Theme.glassBottom;
                ctx.beginPath();
                ctx.rect(0, top, width, height - top);
                ctx.moveTo(x + r, y);
                ctx.arcTo(x, y, x, y + r, r);
                ctx.lineTo(x, y + h - r);
                ctx.arcTo(x, y + h, x + r, y + h, r);
                ctx.lineTo(x + w - r, y + h);
                ctx.arcTo(x + w, y + h, x + w, y + h - r, r);
                ctx.lineTo(x + w, y + r);
                ctx.arcTo(x + w, y, x + w - r, y, r);
                ctx.closePath();
                ctx.fill("evenodd");
                ctx.beginPath();
                ctx.moveTo(x + r, y + 0.5);
                ctx.arcTo(x + 0.5, y + 0.5, x + 0.5, y + r, r);
                ctx.lineTo(x + 0.5, y + h - r);
                ctx.arcTo(x + 0.5, y + h - 0.5, x + r, y + h - 0.5, r);
                ctx.lineTo(x + w - r, y + h - 0.5);
                ctx.arcTo(x + w - 0.5, y + h - 0.5, x + w - 0.5, y + h - r, r);
                ctx.lineTo(x + w - 0.5, y + r);
                ctx.arcTo(x + w - 0.5, y + 0.5, x + w - r, y + 0.5, r);
                ctx.closePath();
                ctx.lineWidth = 1;
                ctx.strokeStyle = Theme.edge;
                ctx.stroke();
            }
        }
    }

    Variants {
        model: ["left", "right", "bottom"]

        PanelWindow {
            required property string modelData
            screen: root.screen
            anchors {
                left: modelData !== "right"
                right: modelData !== "left"
                bottom: true
                top: modelData !== "bottom"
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
