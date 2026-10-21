import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.Pipewire

PanelWindow {
    id: bar
    required property var modelData
    readonly property var monitor: Hyprland.monitorFor(modelData)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var wifi: {
        const devices = Networking.devices.values;
        for (let i = 0; i < devices.length; i++) {
            const d = devices[i];
            if (d.connected && d.networks) {
                const nets = d.networks.values;
                for (let j = 0; j < nets.length; j++)
                    if (nets[j].connected)
                        return nets[j].name;
            }
        }
        return "";
    }

    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: Theme.height
    color: "transparent"
    WlrLayershell.namespace: "quickshell-bar"

    function run(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    function accent(text) {
        return "<font color=\"" + Theme.accent + "\">" + text + "</font>";
    }

    function closePopout() {
        popout.current = "";
    }

    PwObjectTracker { objects: [bar.sink] }

    Popout { id: popout; bar: bar }

    DesktopClock { screen: bar.screen }

    property bool audioReady: false
    Timer { interval: 2000; running: true; onTriggered: bar.audioReady = true }
    Timer { id: osdTimer; interval: 1500; onTriggered: if (popout.current === "osd") popout.current = "" }

    function volumeOsd() {
        if (!audioReady || !monitor || !monitor.focused)
            return;
        if (popout.current !== "" && popout.current !== "osd")
            return;
        popout.show("osd", center);
        osdTimer.restart();
    }

    Connections {
        target: bar.sink ? bar.sink.audio : null
        function onVolumeChanged() { bar.volumeOsd(); }
        function onMutedChanged() { bar.volumeOsd(); }
    }

    Frame { screen: bar.screen }

    IpcHandler {
        target: "bar-" + bar.modelData.name
        function toggle(name: string): void {
            const items = { sound: soundModule, wifi: wifiModule, media: mediaPill, perf: cpuModule };
            popout.toggle(name, items[name] || center);
        }
    }


    Row {
        id: left
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        spacing: 6

        Tags { monitor: bar.monitor }

        Title {
            monitor: bar.monitor
            width: Math.max(0, Math.min(implicitWidth, (mediaPill.visible ? mediaPill.x : center.x) - left.x - x - 24))
            height: Theme.height
        }
    }

    Module {
        id: center
        anchors.centerIn: parent
        Label {
            SystemClock { id: clock; precision: SystemClock.Minutes }
            text: Qt.formatDateTime(clock.date, "ddd dd MMM HH:mm")
        }
        onClicked: popout.toggle("calendar", center)
    }

    MediaPill {
        id: mediaPill
        anchors { right: center.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
        onClicked: event => {
            if (event.button === Qt.MiddleButton && Media.player)
                Media.player.togglePlaying();
            else
                popout.toggle("media", mediaPill);
        }
        onScrolled: wheel => { if (Media.player) wheel.angleDelta.y > 0 ? Media.player.previous() : Media.player.next(); }
    }

    Row {
        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }

        Module {
            id: cpuModule
            Label { text: bar.accent("cpu") + " " + Stats.cpu + "% " + Stats.cputemp + "°" }
            onClicked: popout.toggle("perf", cpuModule)
        }
        Module {
            separator: true
            Label { text: bar.accent("gpu") + " " + Stats.gpu + "% " + Stats.gputemp + "°" }
            onClicked: popout.toggle("perf", cpuModule)
        }
        Module {
            separator: true
            Label { text: bar.accent("ram") + " " + Stats.ram + "%" }
            onClicked: popout.toggle("perf", cpuModule)
        }
        Module {
            separator: true
            Label { text: bar.accent("↓") + Stats.speed(Stats.down) + " " + bar.accent("↑") + Stats.speed(Stats.up) }
        }
        Module {
            id: wifiModule
            separator: true
            Label {
                text: bar.wifi !== "" ? " " + bar.wifi : " off"
                textFormat: Text.PlainText
                color: bar.wifi !== "" ? Theme.accent : Theme.faint
            }
            onClicked: popout.toggle("wifi", wifiModule)
        }
        Module {
            id: soundModule
            separator: true
            readonly property bool muted: !bar.sink || !bar.sink.audio || bar.sink.audio.muted
            readonly property int volume: bar.sink && bar.sink.audio ? Math.round(bar.sink.audio.volume * 100) : 0
            Label {
                text: parent.parent.muted ? " muted" : " " + parent.parent.volume + "%"
                color: parent.parent.muted ? Theme.faint : Theme.accent
            }
            onClicked: event => {
                if (event.button === Qt.RightButton)
                    bar.run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle");
                else
                    popout.toggle("sound", soundModule);
            }
            onScrolled: wheel => bar.run(wheel.angleDelta.y > 0 ? "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+" : "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
        }
        Module {
            Label { text: Keyboard.layout; color: Theme.dim }
            onClicked: bar.run("hyprctl switchxkblayout all next")
        }
        Tray {
            window: bar
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
