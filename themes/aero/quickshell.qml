pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string font: "Selawik"
    readonly property int fontSize: 14
    readonly property int height: 30

    readonly property color fg: "#0b3556"
    readonly property color dim: "#2a6a96"
    readonly property color faint: "#6f93ad"
    readonly property color accent: "#0e6fb3"
    readonly property color shadow: Qt.rgba(1, 1, 1, 0.85)

    readonly property color glassTop: Qt.rgba(1, 1, 1, 0.78)
    readonly property color glassMidTop: Qt.rgba(220 / 255, 244 / 255, 1, 0.55)
    readonly property color glassMidBottom: Qt.rgba(118 / 255, 200 / 255, 246 / 255, 0.42)
    readonly property color glassBottom: Qt.rgba(168 / 255, 228 / 255, 1, 0.58)
    readonly property color highlight: Qt.rgba(1, 1, 1, 0.95)
    readonly property color edge: Qt.rgba(1, 1, 1, 0.85)
    readonly property color separator: Qt.rgba(1, 1, 1, 0.7)
    readonly property color hover: Qt.rgba(1, 1, 1, 0.45)

    readonly property color pill: Qt.rgba(47 / 255, 180 / 255, 240 / 255, 0.55)
    readonly property color pillBorder: Qt.rgba(1, 1, 1, 0.9)
    readonly property int radius: 10

    readonly property color panelTop: Qt.rgba(1, 1, 1, 0.85)
    readonly property color panel: Qt.rgba(214 / 255, 242 / 255, 1, 0.70)
    readonly property color panelBottom: Qt.rgba(160 / 255, 220 / 255, 250 / 255, 0.72)
    readonly property color panelEdge: Qt.rgba(1, 1, 1, 0.9)
    readonly property color track: Qt.rgba(11 / 255, 53 / 255, 86 / 255, 0.18)
    readonly property color selected: Qt.rgba(47 / 255, 180 / 255, 240 / 255, 0.30)
    readonly property int panelRadius: 14

    readonly property int frame: 10
    readonly property int frameRadius: 20
    readonly property color surface: Qt.rgba(200 / 255, 235 / 255, 1, 0.66)
    readonly property color rim: Qt.rgba(1, 1, 1, 0.9)
}
