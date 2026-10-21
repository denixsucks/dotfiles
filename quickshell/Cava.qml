pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property int bars: 12
    property var values: Array(bars).fill(0)
    readonly property string config: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/qs-cava.conf"

    FileView {
        path: root.config
        blockWrites: false
        Component.onCompleted: setText("[general]\nbars = " + root.bars + "\nframerate = 30\nsleep_timer = 1\n[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\nascii_max_range = 100\nbar_delimiter = 59\nframe_delimiter = 10\n")
    }

    Process {
        running: Media.playing
        command: ["cava", "-p", root.config]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.split(";").filter(v => v !== "").map(v => parseInt(v) / 100);
                if (parts.length === root.bars)
                    root.values = parts;
            }
        }
        onRunningChanged: if (!running) root.values = Array(root.bars).fill(0)
    }
}
