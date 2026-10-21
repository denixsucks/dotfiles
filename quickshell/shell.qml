import QtQuick
import Quickshell

ShellRoot {
    settings.watchFiles: false

    Variants {
        model: Quickshell.screens
        Bar {}
    }
}
