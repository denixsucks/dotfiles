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
        ctx.fillStyle = Theme.glassBottom;
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(size, 0);
        ctx.lineTo(size, size);
        ctx.arc(0, size, size, 0, -Math.PI / 2, true);
        ctx.closePath();
        ctx.fill();
    }
}
