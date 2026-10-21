import QtQuick
import Quickshell.Hyprland

Label {
    required property var monitor
    readonly property var workspace: monitor ? monitor.activeWorkspace : null
    readonly property var toplevel: {
        const active = Hyprland.activeToplevel;
        if (active && workspace && active.workspace === workspace)
            return active;
        if (!workspace)
            return null;
        const list = workspace.toplevels.values;
        return list.length > 0 ? list[0] : null;
    }

    text: toplevel ? toplevel.title : ""
    textFormat: Text.PlainText
    elide: Text.ElideRight
    color: Theme.fg
}
