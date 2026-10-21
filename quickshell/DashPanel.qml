import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire

PanelBase {
    id: root
    property var bar
    property string tab: "home"
    readonly property string home: Quickshell.env("HOME")
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    property string uptime: ""
    property bool dnd: false
    property bool awake: false
    property var wallpapers: []
    property string currentWallpaper: ""
    property var themes: []
    property string currentTheme: ""

    implicitWidth: 540
    implicitHeight: column.implicitHeight

    onActiveChanged: if (active) refresh()

    function refresh() {
        info.running = true;
        if (tab === "walls")
            walls.running = true;
        if (tab === "themes")
            themeList.running = true;
    }

    onTabChanged: refresh()

    Connections {
        target: Theme
        function onDataChanged() { if (root.tab === "themes") themeList.running = true; }
    }

    function run(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    function pos(item) {
        const p = item.mapToItem(null, item.width / 2, item.height / 2);
        return Math.round(p.x) + "," + Math.round(Theme.height + 620 - p.y);
    }

    function greeting() {
        const h = new Date().getHours();
        return h < 5 ? "good night" : h < 12 ? "good morning" : h < 18 ? "good afternoon" : "good evening";
    }

    Process {
        id: info
        command: ["sh", "-c", "uptime -p | sed 's/^up //'; makoctl mode; pgrep -x hypridle >/dev/null && echo idle-on || echo idle-off"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                root.uptime = lines[0] || "";
                root.dnd = text.indexOf("do-not-disturb") >= 0;
                root.awake = text.indexOf("idle-off") >= 0;
            }
        }
    }

    Process {
        id: walls
        command: ["sh", "-c", "~/.local/bin/wallpaper; ~/.local/bin/wallpaper --list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").filter(l => l !== "");
                root.currentWallpaper = lines.shift() || "";
                root.wallpapers = lines;
            }
        }
    }

    Process {
        id: themeList
        command: ["sh", "-c", "repo=$(dirname \"$(readlink -f ~/.local/bin/theme)\")/..; basename \"$(readlink -f $repo/themes/current)\"; for d in $repo/themes/*/; do n=$(basename $d); [ \"$n\" = current ] && continue; st=${XDG_STATE_HOME:-$HOME/.local/state}/hypr/wallpaper-$n; w=; [ -f $st ] && w=$(cat $st) && [ -f \"$w\" ] || w=; [ -f $d/theme.json ] && echo \"$n|$w|$(tr -d '\\n' < $d/theme.json)\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                root.currentTheme = lines.shift() || "";
                root.themes = lines.filter(l => l.indexOf("|") > 0).map(l => {
                    const i = l.indexOf("|");
                    const j = l.indexOf("|", i + 1);
                    const saved = l.slice(i + 1, j);
                    const t = JSON.parse(l.slice(j + 1));
                    const a = t.colors.accent, b = t.colors.surface;
                    return { name: l.slice(0, i), wallpaper: saved || t.wallpaper, accent: Qt.rgba(a[0] / 255, a[1] / 255, a[2] / 255, 1), base: Qt.rgba(b[0] / 255, b[1] / 255, b[2] / 255, 1), font: t.font };
                });
            }
        }
    }

    Column {
        id: column
        width: root.implicitWidth
        spacing: 14

        Row {
            spacing: 6
            anchors.horizontalCenter: parent.horizontalCenter
            Repeater {
                model: [{ id: "home", icon: "", text: "home" }, { id: "walls", icon: "", text: "wallpapers" }, { id: "themes", icon: "󰏘", text: "themes" }]
                Rectangle {
                    required property var modelData
                    readonly property bool current: root.tab === modelData.id
                    width: tabLabel.implicitWidth + 28
                    height: 32
                    radius: 16
                    color: current ? Theme.accent : tabArea.containsMouse ? Theme.hover : Theme.track
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Label {
                        id: tabLabel
                        anchors.centerIn: parent
                        text: modelData.icon + "  " + modelData.text
                        color: parent.current ? Theme.onAccent : Theme.fg
                    }
                    MouseArea { id: tabArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.tab = modelData.id }
                }
            }
        }

        Column {
            visible: root.tab === "home"
            width: parent.width
            spacing: 14

            Column {
                spacing: 2
                Label { text: root.greeting() + ", " + Quickshell.env("USER"); font.pixelSize: Theme.fontSize + 8; font.bold: true }
                Label { text: "up " + root.uptime; color: Theme.faint }
            }

            Grid {
                columns: 3
                spacing: 10
                Tile {
                    icon: ""; text: "wi-fi"
                    detail: Networking.wifiEnabled ? (root.bar && root.bar.wifiNet ? root.bar.wifiNet.name : "on") : "off"
                    checked: Networking.wifiEnabled
                    onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                }
                Tile {
                    readonly property bool muted: !root.sink || !root.sink.audio || root.sink.audio.muted
                    icon: muted ? "" : ""; text: "sound"
                    detail: muted ? "muted" : Math.round(root.sink.audio.volume * 100) + "%"
                    checked: !muted
                    onClicked: if (root.sink) root.sink.audio.muted = !root.sink.audio.muted
                }
                Tile {
                    readonly property bool muted: !root.source || !root.source.audio || root.source.audio.muted
                    icon: muted ? "" : ""; text: "mic"
                    detail: muted ? "muted" : "live"
                    checked: !muted
                    onClicked: if (root.source) root.source.audio.muted = !root.source.audio.muted
                }
                Tile {
                    icon: root.dnd ? "" : ""; text: "do not disturb"
                    detail: root.dnd ? "notifications hidden" : "off"
                    checked: root.dnd
                    onClicked: { root.dnd = !root.dnd; root.run("makoctl mode -t do-not-disturb"); }
                }
                Tile {
                    icon: ""; text: "keep awake"
                    detail: root.awake ? "no lock, no sleep" : "off"
                    checked: root.awake
                    onClicked: {
                        root.awake = !root.awake;
                        root.run(root.awake ? "pkill -x hypridle" : "setsid hypridle >/dev/null 2>&1 &");
                    }
                }
                Tile {
                    icon: ""; text: "screenshot"
                    detail: "pick a region"
                    onClicked: {
                        root.bar.closePopout();
                        root.run("sleep 0.4; ~/.local/bin/screenshot region");
                    }
                }
            }

            Row {
                spacing: 10
                PowerButton { icon: ""; text: "lock"; command: "hyprlock" }
                PowerButton { icon: ""; text: "log out"; command: "hyprctl dispatch 'hl.dsp.exit()'" }
                PowerButton { icon: ""; text: "reboot"; command: "systemctl reboot" }
                PowerButton { icon: ""; text: "shut down"; command: "systemctl poweroff" }
            }
        }

        Flickable {
            visible: root.tab === "walls"
            width: parent.width
            height: 372
            contentHeight: wallGrid.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Grid {
                id: wallGrid
                columns: 4
                spacing: 8
                Repeater {
                    model: root.tab === "walls" ? root.wallpapers : []
                    Item {
                        id: thumb
                        required property string modelData
                        readonly property bool current: modelData === root.currentWallpaper
                        width: 129
                        height: 73
                        Rectangle {
                            anchors.fill: parent
                            radius: 10
                            color: Theme.track
                            border.width: thumb.current ? 2 : 0
                            border.color: Theme.accent
                        }
                        ClipImage {
                            anchors { fill: parent; margins: thumb.current ? 3 : 0 }
                            source: "file://" + thumb.modelData
                            radius: thumb.current ? 8 : 10
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: 10
                            color: "transparent"
                            border.width: thumbArea.containsMouse && !thumb.current ? 2 : 0
                            border.color: Theme.rim
                        }
                        Label {
                            visible: thumb.current
                            anchors { right: parent.right; bottom: parent.bottom; margins: 6 }
                            text: ""
                            color: "#ffffff"
                        }
                        MouseArea {
                            id: thumbArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.currentWallpaper = thumb.modelData;
                                Quickshell.execDetached(["env", "WALLPAPER_POS=" + root.pos(thumb), root.home + "/.local/bin/wallpaper", thumb.modelData]);
                                const t = root.themes.map(x => x.name === root.currentTheme ? Object.assign({}, x, { wallpaper: thumb.modelData }) : x);
                                root.themes = t;
                            }
                        }
                    }
                }
            }
        }

        Flickable {
            visible: root.tab === "themes"
            width: parent.width
            height: Math.min(themeGrid.implicitHeight, 372)
            contentHeight: themeGrid.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Grid {
                id: themeGrid
                columns: 4
                spacing: 10
                Repeater {
                    model: root.tab === "themes" ? root.themes : []
                    Rectangle {
                        id: card
                        required property var modelData
                        readonly property bool current: modelData.name === root.currentTheme
                        width: 127
                        height: 112
                        radius: 14
                        color: cardArea.containsMouse ? Theme.hover : Theme.track
                        border.width: current ? 2 : 0
                        border.color: Theme.accent

                        ClipImage {
                            x: 8; y: 8
                            width: parent.width - 16
                            height: 66
                            radius: 9
                            source: "file://" + card.modelData.wallpaper
                        }
                        Row {
                            x: 10
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 10
                            spacing: 6
                            Rectangle { width: 12; height: 12; radius: 6; color: card.modelData.accent; anchors.verticalCenter: parent.verticalCenter }
                            Label { text: card.modelData.name; font.bold: true; font.family: card.modelData.font; font.pixelSize: Theme.fontSize - 1; width: 84; elide: Text.ElideRight }
                        }
                        Label {
                            visible: card.current
                            anchors { right: parent.right; bottom: parent.bottom; margins: 10 }
                            text: ""
                            color: Theme.accent
                        }
                        MouseArea {
                            id: cardArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (card.current)
                                    return;
                                root.currentTheme = card.modelData.name;
                                Quickshell.execDetached([root.home + "/.local/bin/theme", card.modelData.name, root.pos(card)]);
                            }
                        }
                    }
                }
            }
        }
    }
}
