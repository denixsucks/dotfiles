import QtQuick

Item {
    id: root
    property real value: 0
    property string label: ""
    property string detail: ""
    property int size: 96

    implicitWidth: size
    implicitHeight: size + 22

    property real shown: value
    Behavior on shown { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
    onShownChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        width: root.size
        height: root.size
        onPaint: {
            const ctx = getContext("2d");
            const c = width / 2, r = width / 2 - 7;
            const start = Math.PI * 0.75, sweep = Math.PI * 1.5;
            ctx.reset();
            ctx.lineCap = "round";
            ctx.lineWidth = 7;
            ctx.strokeStyle = Theme.track;
            ctx.beginPath();
            ctx.arc(c, c, r, start, start + sweep, false);
            ctx.stroke();
            ctx.strokeStyle = Theme.accent;
            ctx.beginPath();
            ctx.arc(c, c, r, start, start + sweep * Math.max(0.001, Math.min(1, root.shown)), false);
            ctx.stroke();
        }
    }

    Column {
        anchors.centerIn: canvas
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(root.value * 100) + "%"
            font.bold: true
            font.pixelSize: Theme.fontSize + 4
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.detail
            color: Theme.faint
            font.pixelSize: Theme.fontSize - 2
        }
    }

    Label {
        anchors { top: canvas.bottom; horizontalCenter: canvas.horizontalCenter }
        text: root.label
        color: Theme.accent
    }

    Connections {
        target: Theme
        function onSurfaceChanged() { canvas.requestPaint(); }
        function onRimChanged() { canvas.requestPaint(); }
        function onAccentChanged() { canvas.requestPaint(); }
        function onTrackChanged() { canvas.requestPaint(); }
        function onFgChanged() { canvas.requestPaint(); }
    }
}
