import QtQuick

Canvas {
    id: root
    property real outer: 0
    property real inner: 0
    implicitWidth: 18
    implicitHeight: 18
    onOuterChanged: requestPaint()
    onInnerChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d");
        const c = width / 2;
        ctx.reset();
        ctx.lineCap = "round";
        function ring(r, v, color) {
            ctx.lineWidth = 2.2;
            ctx.strokeStyle = Theme.track;
            ctx.beginPath();
            ctx.arc(c, c, r, 0, Math.PI * 2, false);
            ctx.stroke();
            ctx.strokeStyle = color;
            ctx.beginPath();
            ctx.arc(c, c, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * Math.max(0.02, Math.min(1, v)), false);
            ctx.stroke();
        }
        ring(c - 1.5, outer, Theme.accent);
        ring(c - 5, inner, Theme.fg);
    }

    Connections {
        target: Theme
        function onSurfaceChanged() { root.requestPaint(); }
        function onRimChanged() { root.requestPaint(); }
        function onAccentChanged() { root.requestPaint(); }
        function onTrackChanged() { root.requestPaint(); }
        function onFgChanged() { root.requestPaint(); }
    }
}
