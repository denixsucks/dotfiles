pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root
    readonly property var players: Mpris.players.values
    readonly property var player: {
        let fallback = null;
        for (let i = 0; i < players.length; i++) {
            const p = players[i];
            if (p.isPlaying)
                return p;
            if (!fallback && p.trackTitle)
                fallback = p;
        }
        return fallback;
    }
    readonly property bool playing: player !== null && player.isPlaying

    function time(seconds) {
        if (!isFinite(seconds) || seconds < 0)
            return "0:00";
        const s = Math.floor(seconds % 60);
        return Math.floor(seconds / 60) + ":" + (s < 10 ? "0" : "") + s;
    }
}
