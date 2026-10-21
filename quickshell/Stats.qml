pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property int cpu: 0
    property int cputemp: 0
    property int gpu: 0
    property int gputemp: 0
    property int ram: 0
    property real down: 0
    property real up: 0

    function speed(bytes) {
        if (bytes >= 1048576)
            return (bytes / 1048576).toFixed(1) + "MB/s";
        if (bytes >= 1024)
            return (bytes / 1024).toFixed(1) + "kB/s";
        return Math.round(bytes) + "B/s";
    }

    Process {
        id: proc
        command: [Quickshell.shellDir + "/stats.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const s = JSON.parse(text);
                    cpu = s.cpu; cputemp = s.cputemp; gpu = s.gpu; gputemp = s.gputemp;
                    ram = s.ram; down = s.down; up = s.up;
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
