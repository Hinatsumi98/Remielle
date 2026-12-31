pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import Quickshell
import QtQuick

/**
 * Synced lyrics from lrclib.net. Off by default, because looking lyrics up
 * sends the title and artist of the track to that site.
 */
Singleton {
    id: root

    readonly property bool enabled: Config.options.media.lyrics.enable
    // Track key -> { state: "loading" | "ready" | "none" | "error", lines: [{ time, text }] }
    property var results: ({})

    function toggle() {
        Config.options.media.lyrics.enable = !Config.options.media.lyrics.enable;
    }

    function trackKey(title, artist, length) {
        return JSON.stringify([title, artist, Math.round(length)]);
    }

    function setResult(key, state, lines) {
        const next = Object.assign({}, root.results);
        next[key] = { state: state, lines: lines ?? [] };
        root.results = next;
    }

    // "[mm:ss.xx]text", with any number of time tags in front
    function parse(lrc) {
        const lines = [];
        for (const raw of String(lrc ?? "").split("\n")) {
            const tags = raw.match(/^\s*((?:\[\d+:\d+(?:[.:]\d+)?\]\s*)+)(.*)$/);
            if (!tags) continue;
            const pattern = /\[(\d+):(\d+)(?:[.:](\d+))?\]/g; // QML has no matchAll()
            let tag;
            while ((tag = pattern.exec(tags[1])) !== null) {
                lines.push({ time: Number(tag[1]) * 60 + Number(`${tag[2]}.${tag[3] ?? 0}`), text: tags[2].trim() });
            }
        }
        return lines.sort((a, b) => a.time - b.time);
    }

    // Last line that has started, or -1 before the first one
    function lineAt(lines, position) {
        let index = -1;
        while (index + 1 < lines.length && lines[index + 1].time <= position) index++;
        return index;
    }

    function get(path, params, callback) {
        const query = Object.keys(params).map(name => `${name}=${encodeURIComponent(params[name])}`).join("&");
        const xhr = new XMLHttpRequest();
        xhr.open("GET", `https://lrclib.net/api/${path}?${query}`);
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            let data = null;
            try {
                data = JSON.parse(xhr.responseText);
            } catch (error) {}
            callback(xhr.status, data);
        };
        xhr.setRequestHeader("User-Agent", "ii-hina");
        xhr.send();
    }

    function fetch(title, artist, length) {
        if (!root.enabled || !title || !artist) return;
        const key = root.trackKey(title, artist, length);
        const known = root.results[key]?.state;
        if (known && known !== "error") return;
        root.setResult(key, "loading");

        // Players name tracks loosely, so match on title and artist, then on length
        root.get("search", { track_name: title, artist_name: artist }, (status, data) => {
            if (status !== 200 || !Array.isArray(data)) {
                root.setResult(key, "error");
                return;
            }
            const best = data.filter(item => item.syncedLyrics && (!(length > 0) || Math.abs(item.duration - length) <= 4))
                .sort((a, b) => Math.abs(a.duration - length) - Math.abs(b.duration - length))[0];
            const lines = root.parse(best?.syncedLyrics);
            root.setResult(key, lines.length > 0 ? "ready" : "none", lines);
        });
    }
}
