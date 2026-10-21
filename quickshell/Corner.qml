import QtQuick

Canvas {
    id: root
    property int size: 14
    property bool mirrored: false
    width: size
    height: size
    transform: Scale { origin.x: root.size / 2; xScale: root.mirrored ? -1 : 1 }
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.fillStyle = Theme.surface;
        ctx.beginPath();
        ctx.moveTo(0, size);
        ctx.lineTo(size, size);
        ctx.lineTo(size, 0);
        ctx.arc(0, 0, size, 0, Math.PI / 2, false);
        ctx.closePath();
        ctx.fill();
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
