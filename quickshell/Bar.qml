import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray

PanelWindow {
    id: bar
    required property var modelData
    readonly property var monitor: Hyprland.monitorFor(modelData)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var wifiNet: {
        const devices = Networking.devices.values;
        for (let i = 0; i < devices.length; i++) {
            const d = devices[i];
            if (d.connected && d.networks) {
                const nets = d.networks.values;
                for (let j = 0; j < nets.length; j++)
                    if (nets[j].connected)
                        return nets[j];
            }
        }
        return null;
    }

    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: Theme.height
    color: "transparent"
    WlrLayershell.namespace: "quickshell-bar"

    function run(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    function openTrayMenu(menu, item) {
        if (popout.current === "tray" && popout.panels.tray.menu === menu) {
            popout.current = "";
            return;
        }
        popout.panels.tray.menu = menu;
        popout.panels.tray.stack = [];
        popout.show("tray", item);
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
        function tray(index: int): void {
            const item = SystemTray.items.values[index];
            if (item && item.hasMenu)
                bar.openTrayMenu(item.menu, trayRow);
        }
        function dash(tab: string): void {
            popout.panels.dash.tab = tab;
            if (popout.current !== "dash")
                popout.toggle("dash", dashButton);
        }
        function toggle(name: string): void {
            const items = { sound: soundModule, wifi: wifiModule, media: mediaPill, perf: cpuModule, dash: dashButton };
            popout.toggle(name, items[name] || center);
        }
    }


    Row {
        id: left
        anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter }
        spacing: 4

        Module {
            id: dashButton
            Label {
                text: "󰄛"
                color: Theme.accent
                font.pixelSize: Theme.fontSize + 5
                y: dashButton.hovered ? -2 : 0
                rotation: dashButton.hovered ? -10 : 0
                Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
            }
            onClicked: popout.toggle("dash", dashButton)
        }

        Tags { monitor: bar.monitor }

        MediaPill {
            id: mediaPill
            onClicked: event => {
                if (event.button === Qt.MiddleButton && Media.player)
                    Media.player.togglePlaying();
                else
                    popout.toggle("media", mediaPill);
            }
            onScrolled: wheel => { if (Media.player) wheel.angleDelta.y > 0 ? Media.player.previous() : Media.player.next(); }
        }
    }

    Module {
        id: center
        anchors.centerIn: parent
        Label {
            SystemClock { id: clock; precision: SystemClock.Minutes }
            text: "<b>" + Qt.formatDateTime(clock.date, "HH:mm") + "</b>  <font color=\"" + Theme.dim + "\">" + Qt.formatDateTime(clock.date, "ddd d").toLowerCase() + "</font>"
        }
        onClicked: popout.toggle("calendar", center)
    }

    Row {
        anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
        spacing: 2

        Tray {
            id: trayRow
            window: bar
            anchors.verticalCenter: parent.verticalCenter
        }
        Module {
            id: cpuModule
            MiniRing {
                anchors.verticalCenter: parent.verticalCenter
                outer: Stats.cpu / 100
                inner: Stats.gpu / 100
            }
            onClicked: popout.toggle("perf", cpuModule)
        }
        Module {
            id: wifiModule
            Label {
                readonly property var net: bar.wifiNet
                readonly property real strength: net ? (net.signalStrength > 1 ? net.signalStrength / 100 : net.signalStrength) : 0
                readonly property var icons: ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"]
                text: net ? icons[Math.max(0, Math.min(4, Math.round(strength * 4)))] : "󰤮"
                color: net ? Theme.fg : Theme.faint
                font.pixelSize: Theme.fontSize + 2
            }
            onClicked: popout.toggle("wifi", wifiModule)
        }
        Module {
            id: soundModule
            readonly property bool muted: !bar.sink || !bar.sink.audio || bar.sink.audio.muted
            readonly property real volume: bar.sink && bar.sink.audio ? bar.sink.audio.volume : 0
            Label {
                text: soundModule.muted ? "" : soundModule.volume < 0.34 ? "" : soundModule.volume < 0.67 ? "" : ""
                color: soundModule.muted ? Theme.faint : Theme.fg
                font.pixelSize: Theme.fontSize + 2
            }
            Label {
                text: Math.round(soundModule.volume * 100)
                color: soundModule.muted ? Theme.faint : Theme.dim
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
            Label { text: Keyboard.layout; color: Theme.accent }
            onClicked: bar.run("hyprctl switchxkblayout all next")
        }
    }
}
