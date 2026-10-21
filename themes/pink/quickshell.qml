pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string font: "Terminess Nerd Font Propo"
    readonly property int fontSize: 14
    readonly property int height: 28

    readonly property color fg: "#f2f2f2"
    readonly property color dim: "#b5b5b5"
    readonly property color faint: "#8a8a8a"
    readonly property color accent: "#e93a9a"
    readonly property color shadow: Qt.rgba(0, 0, 0, 0.6)

    readonly property color glassTop: Qt.rgba(1, 1, 1, 0.22)
    readonly property color glassMidTop: Qt.rgba(1, 1, 1, 0.08)
    readonly property color glassMidBottom: Qt.rgba(20 / 255, 20 / 255, 22 / 255, 0.35)
    readonly property color glassBottom: Qt.rgba(20 / 255, 20 / 255, 22 / 255, 0.45)
    readonly property color highlight: Qt.rgba(1, 1, 1, 0.35)
    readonly property color edge: Qt.rgba(1, 1, 1, 0.25)
    readonly property color separator: Qt.rgba(1, 1, 1, 0.22)
    readonly property color hover: Qt.rgba(1, 1, 1, 0.10)

    readonly property color pill: Qt.rgba(233 / 255, 58 / 255, 154 / 255, 0.22)
    readonly property color pillBorder: Qt.rgba(233 / 255, 58 / 255, 154 / 255, 0.65)
    readonly property int radius: 5

    readonly property color panelTop: Qt.rgba(1, 1, 1, 0.12)
    readonly property color panel: Qt.rgba(20 / 255, 20 / 255, 22 / 255, 0.55)
    readonly property color panelBottom: Qt.rgba(20 / 255, 20 / 255, 22 / 255, 0.68)
    readonly property color panelEdge: Qt.rgba(233 / 255, 58 / 255, 154 / 255, 0.55)
    readonly property color track: Qt.rgba(1, 1, 1, 0.14)
    readonly property color selected: Qt.rgba(233 / 255, 58 / 255, 154 / 255, 0.18)
    readonly property int panelRadius: 10

    readonly property int frame: 10
    readonly property int frameRadius: 16
    readonly property color surface: Qt.rgba(18 / 255, 18 / 255, 22 / 255, 0.62)
    readonly property color rim: Qt.rgba(1, 1, 1, 0.16)
}
