pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var data: ({})
    property var from: ({})
    property var to: ({})
    property real t: 1

    function mix(name) {
        const b = to[name];
        if (!b)
            return "transparent";
        const a = from[name] || b;
        const k = t;
        return Qt.rgba((a[0] + (b[0] - a[0]) * k) / 255, (a[1] + (b[1] - a[1]) * k) / 255, (a[2] + (b[2] - a[2]) * k) / 255, a[3] + (b[3] - a[3]) * k);
    }

    function load(text) {
        const next = JSON.parse(text);
        from = data.colors || next.colors;
        to = next.colors;
        data = next;
        t = 0;
        fade.restart();
    }

    property string font: data.font || "Terminess Nerd Font Propo"
    property int fontSize: data.fontSize || 14
    property int height: data.height || 28
    property int radius: data.radius || 5
    property int panelRadius: data.panelRadius || 12
    property int frame: data.frame || 10
    property int frameRadius: data.frameRadius || 16
    property string wallpaper: data.wallpaper || ""

    property color fg: mix("fg")
    property color dim: mix("dim")
    property color faint: mix("faint")
    property color accent: mix("accent")
    property color onAccent: mix("onAccent")
    property color shadow: mix("shadow")
    property color surface: mix("surface")
    property color rim: mix("rim")
    property color separator: mix("separator")
    property color hover: mix("hover")
    property color track: mix("track")
    property color pill: mix("pill")
    property color pillBorder: mix("pillBorder")
    property color selected: mix("selected")

    NumberAnimation {
        id: fade
        target: root
        property: "t"
        from: 0
        to: 1
        duration: 900
        easing.type: Easing.InOutCubic
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/hypr/theme/theme.json"
        blockLoading: true
        onLoaded: root.load(text())
    }

    IpcHandler {
        target: "theme"
        function reload(): void {
            file.reload();
        }
    }
}
