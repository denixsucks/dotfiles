import QtQuick
import Quickshell
import Quickshell.Networking

PanelBase {
    id: root
    property var bar
    property string asking: ""
    property string failed: ""
    readonly property var device: {
        const list = Networking.devices.values;
        for (let i = 0; i < list.length; i++)
            if (list[i].type === DeviceType.Wifi)
                return list[i];
        return null;
    }
    readonly property var networks: {
        if (!device)
            return [];
        return device.networks.values.slice().sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength));
    }

    implicitWidth: 340
    implicitHeight: column.implicitHeight

    onActiveChanged: {
        if (device)
            device.scannerEnabled = active;
        if (!active) {
            asking = "";
            failed = "";
        }
    }

    function strength(net) {
        const s = net.signalStrength > 1 ? net.signalStrength / 100 : net.signalStrength;
        const icons = [0xf092f, 0xf091f, 0xf0922, 0xf0925, 0xf0928];
        return String.fromCodePoint(icons[Math.max(0, Math.min(4, Math.round(s * 4)))]);
    }

    function secured(net) {
        return net.security !== WifiSecurityType.Open;
    }

    Column {
        id: column
        width: root.implicitWidth
        spacing: 10

        Heading {
            width: parent.width
            text: "Wi-Fi"
            detail: Networking.wifiEnabled ? (root.networks.length + " networks") : "off"
            RoundButton {
                size: 28
                icon: ""
                checked: Networking.wifiEnabled
                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }

        Flickable {
            width: parent.width
            height: Math.min(list.implicitHeight, 320)
            contentHeight: list.implicitHeight
            clip: true
            visible: Networking.wifiEnabled
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: list
                width: parent.width
                spacing: 2

                Repeater {
                    model: root.networks

                    Column {
                        id: entry
                        required property var modelData
                        width: list.width
                        spacing: 4

                        Connections {
                            target: entry.modelData
                            function onConnectionFailed(reason) {
                                root.failed = entry.modelData.name;
                                root.asking = entry.modelData.name;
                            }
                            function onConnectedChanged() {
                                if (entry.modelData.connected && root.asking === entry.modelData.name) {
                                    root.asking = "";
                                    root.failed = "";
                                }
                            }
                        }

                        Choice {
                            width: parent.width
                            icon: root.strength(entry.modelData)
                            text: entry.modelData.name
                            selected: entry.modelData.connected
                            detail: entry.modelData.stateChanging ? "connecting…" : entry.modelData.connected ? "connected" : root.secured(entry.modelData) ? "" : ""
                            onClicked: {
                                const net = entry.modelData;
                                if (net.connected)
                                    return;
                                if (net.known || !root.secured(net))
                                    net.connect();
                                else
                                    root.asking = root.asking === net.name ? "" : net.name;
                            }
                            RoundButton {
                                visible: entry.modelData.connected
                                size: 22
                                icon: ""
                                onClicked: entry.modelData.disconnect()
                            }
                        }

                        Row {
                            visible: root.asking === entry.modelData.name
                            spacing: 8
                            x: 10

                            Rectangle {
                                width: 230
                                height: 30
                                radius: 8
                                color: Theme.track
                                border.width: 1
                                border.color: root.failed === entry.modelData.name ? "#ff5f6d" : Theme.pillBorder

                                TextInput {
                                    id: psk
                                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                                    verticalAlignment: TextInput.AlignVCenter
                                    echoMode: TextInput.Password
                                    color: Theme.fg
                                    font.family: Theme.font
                                    font.pixelSize: Theme.fontSize
                                    focus: parent.parent.visible
                                    onVisibleChanged: if (visible) { text = ""; forceActiveFocus(); }
                                    onAccepted: if (text.length > 0) entry.modelData.connectWithPsk(text)
                                    Keys.onEscapePressed: root.asking = ""
                                }
                                Label {
                                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                                    visible: psk.text.length === 0
                                    text: root.failed === entry.modelData.name ? "wrong password, try again" : "password"
                                    color: Theme.faint
                                }
                            }
                            RoundButton {
                                size: 30
                                icon: ""
                                checked: true
                                onClicked: if (psk.text.length > 0) entry.modelData.connectWithPsk(psk.text)
                            }
                        }
                    }
                }
            }
        }

        Footer { width: parent.width; text: "Network settings"; command: "kcmshell6 kcm_networkmanagement"; bar: root.bar }
    }
}
