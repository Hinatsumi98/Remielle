pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Synced lyrics from several sites. scripts/lyrics/fetch_lyrics.py asks all of
 * them and puts the one whose timing the others agree with first.
 * Off by default, because it sends the title and artist of the track to those sites.
 */
Singleton {
    id: root

    readonly property list<var> allSources: [
        { id: "lrclib", name: "LRCLIB", site: "lrclib.net" },
        { id: "netease", name: "NetEase", site: "music.163.com" },
        { id: "qq", name: "QQ Music", site: "y.qq.com" }
    ]
    readonly property bool enabled: Config.options.media.lyrics.enable
    readonly property var sources: Config.options.media.lyrics.sources
    // Track key -> { state: "loading" | "ready" | "none" | "error", results: [{ source, lines }], selected, offset }
    property var tracks: ({})

    function toggle() {
        Config.options.media.lyrics.enable = !Config.options.media.lyrics.enable;
    }

    function setSourceEnabled(id, enabled) {
        if (root.sources.includes(id) === enabled) return;
        Config.options.media.lyrics.sources = root.allSources.map(source => source.id)
            .filter(source => source === id ? enabled : root.sources.includes(source));
    }

    onSourcesChanged: root.tracks = ({}) // Look everything up again

    function sourceName(id) {
        return root.allSources.find(source => source.id === id)?.name ?? id;
    }

    function trackKey(title, artist, length) {
        return JSON.stringify([title, artist, Math.round(length)]);
    }

    function update(key, changes) {
        const next = Object.assign({}, root.tracks);
        next[key] = Object.assign({ state: "none", results: [], selected: 0, offset: 0 }, next[key], changes);
        root.tracks = next;
    }

    function nextSource(key) {
        const track = root.tracks[key];
        if (!track || track.results.length < 2) return;
        root.update(key, { selected: (track.selected + 1) % track.results.length, offset: 0 });
    }

    function shift(key, seconds) {
        const track = root.tracks[key];
        if (track) root.update(key, { offset: Math.round((track.offset + seconds) * 10) / 10 });
    }

    // Last entry that has started, or -1 before the first one
    function indexAt(entries, position) {
        let index = -1;
        while (index + 1 < entries.length && entries[index + 1].time <= position) index++;
        return index;
    }

    function fetch(title, artist, length) {
        if (!root.enabled || !title || !artist || root.sources.length === 0) return;
        const key = root.trackKey(title, artist, length);
        const known = root.tracks[key]?.state;
        if (known && known !== "error") return;
        root.update(key, { state: "loading" });
        fetchComponent.createObject(root, {
            key: key,
            command: ["python3", FileUtils.trimFileProtocol(`${Directories.scriptPath}/lyrics/fetch_lyrics.py`),
                title, artist, String(length), ...root.sources],
        }).running = true;
    }

    Component {
        id: fetchComponent
        Process {
            id: fetchProc
            property string key
            stdout: StdioCollector {
                id: output
            }
            onExited: (exitCode, exitStatus) => {
                try {
                    const answer = JSON.parse(output.text);
                    root.update(fetchProc.key, { state: answer.state, results: answer.results, selected: 0 });
                } catch (error) {
                    console.log("[Lyrics] Lookup failed: " + error);
                    root.update(fetchProc.key, { state: "error" });
                }
                fetchProc.destroy();
            }
        }
    }
}
