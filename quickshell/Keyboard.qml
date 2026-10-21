pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    property string layout: "us"

    function short(name) {
        if (name.indexOf("Turkish") === 0)
            return "tr";
        if (name.indexOf("English") === 0)
            return "us";
        return name.slice(0, 2).toLowerCase();
    }

    Process {
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const kbs = JSON.parse(text).keyboards;
                    const main = kbs.find(k => k.main) || kbs[0];
                    layout = short(main.active_keymap);
                } catch (e) {}
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout") {
                const parts = event.data.split(",");
                layout = short(parts[parts.length - 1]);
            }
        }
    }
}
