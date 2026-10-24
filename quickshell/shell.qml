import QtQuick
import Quickshell

ShellRoot {
    id: root
    settings.watchFiles: false
    readonly property bool frameOnly: Quickshell.env("QS_FRAME_ONLY") === "1"

    Variants {
        model: root.frameOnly ? [] : Quickshell.screens
        Bar {}
    }

    Variants {
        model: root.frameOnly ? Quickshell.screens : []
        Frame { paintBar: false }
    }
}
