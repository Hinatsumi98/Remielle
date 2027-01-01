pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    // property string cliphistBinary: FileUtils.trimFileProtocol(`${Directories.home}/.cargo/bin/stash`)
    property string cliphistBinary: "cliphist"
    property real pasteDelay: 0.05
    property string pressPasteCommand: "ydotool key -d 1 29:1 47:1 47:0 29:0"
    property bool sloppySearch: Config.options?.search.sloppy ?? false
    property real scoreThreshold: 0.2
    property list<string> entries: []
    readonly property var preparedEntries: entries.map(a => ({
        name: Fuzzy.prepare(`${a.replace(/^\s*\S+\s+/, "")}`),
        entry: a
    }))
    function fuzzyQuery(search: string): var {
        if (search.trim() === "") {
            return entries;
        }
        if (root.sloppySearch) {
            const results = entries.slice(0, 100).map(str => ({
                entry: str,
                score: Levendist.computeTextMatchScore(str.toLowerCase(), search.toLowerCase())
            })).filter(item => item.score > root.scoreThreshold)
                .sort((a, b) => b.score - a.score)
            return results
                .map(item => item.entry)
        }

        return Fuzzy.go(search, preparedEntries, {
            all: true,
            key: "name"
        }).map(r => {
            return r.obj.entry
        });
    }

    function entryIsImage(entry) {
        return !!(/^\d+\t\[\[.*binary data.*\d+x\d+.*\]\]$/.test(entry))
    }

    // ---- Pins ----
    // Kept outside of cliphist, so they survive wiping it

    property var pins: [] // { hash, entry, name, image }, newest first
    property bool pinsReady: false
    readonly property string pinDir: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/clipboard-pins`)

    function pinPath(pin) {
        return `${root.pinDir}/${pin.hash}`;
    }

    function isPinned(entry) {
        const name = StringUtils.cleanCliphistEntry(entry);
        return root.pins.some(pin => pin.image ? pin.entry === entry : pin.name === name);
    }

    function pinnedImagePath(entry) {
        const pin = root.pins.find(pin => pin.image && pin.entry === entry);
        return pin ? root.pinPath(pin) : "";
    }

    function queryPins(search) {
        const words = search.toLowerCase().split(/\s+/).filter(Boolean);
        return root.pins.filter(pin => words.every(word => pin.name.toLowerCase().includes(word)));
    }

    function pin(entry) {
        if (!root.pinsReady || root.isPinned(entry) || pinProc.running) return;
        pinProc.entry = entry;
        pinProc.running = true;
    }

    function unpin(pin) {
        root.pins = root.pins.filter(item => item.hash !== pin.hash);
        root.savePins();
        Quickshell.execDetached(["rm", "-f", "--", root.pinPath(pin)]);
    }

    function copyPin(pin) {
        Quickshell.execDetached(["bash", "-c", 'wl-copy < "$1"', "copy-pin", root.pinPath(pin)]);
    }

    function savePins() {
        pinsView.setText(JSON.stringify(root.pins, null, 2));
    }

    Process {
        id: pinProc
        property string entry: ""
        command: ["bash", "-c", `set -euo pipefail; umask 077; mkdir -p "$1"; tmp="$(mktemp "$1/.new.XXXXXX")"; trap 'rm -f "$tmp"' EXIT
            printf '%s' "$2" | "$3" decode > "$tmp"; [ -s "$tmp" ]
            hash="$(md5sum < "$tmp" | cut -d ' ' -f 1)"; mv -f "$tmp" "$1/$hash"; echo "$hash"`,
            "pin", root.pinDir, pinProc.entry, root.cliphistBinary]
        stdout: StdioCollector {
            id: pinOutput
        }
        onExited: (exitCode, exitStatus) => {
            const hash = pinOutput.text.trim();
            if (exitCode !== 0 || hash.length === 0) {
                console.error("[Cliphist] Failed to pin an entry");
                return;
            }
            root.pins = [{
                hash: hash,
                entry: pinProc.entry,
                name: StringUtils.cleanCliphistEntry(pinProc.entry),
                image: root.entryIsImage(pinProc.entry)
            }, ...root.pins.filter(pin => pin.hash !== hash)];
            root.savePins();
        }
    }

    FileView {
        id: pinsView
        path: `${root.pinDir}/pins.json`
        printErrors: false // It isn't there until something is saved
        onLoaded: {
            if (root.pinsReady) return;
            try {
                root.pins = JSON.parse(pinsView.text());
                root.pinsReady = true;
            } catch (error) { // Left alone, so a damaged file isn't replaced
                console.error("[Cliphist] Could not read pinned entries:", error);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.pinsReady = true;
        }
    }

    function refresh() {
        readProc.buffer = []
        readProc.running = true
    }

    function copy(entry) {
        if (root.cliphistBinary.includes("cliphist")) // Classic cliphist
            Quickshell.execDetached(["bash", "-c", `printf '${StringUtils.shellSingleQuoteEscape(entry)}' | ${root.cliphistBinary} decode | wl-copy`]);
        else { // Stash
            const entryNumber = entry.split("\t")[0];
            Quickshell.execDetached(["bash", "-c", `${root.cliphistBinary} decode ${entryNumber} | wl-copy`]);
        }
    }

    function paste(entry) {
        if (root.cliphistBinary.includes("cliphist")) // Classic cliphist
            Quickshell.execDetached(["bash", "-c", `printf '${StringUtils.shellSingleQuoteEscape(entry)}' | ${root.cliphistBinary} decode | wl-copy && wl-paste`]);
        else { // Stash
            const entryNumber = entry.split("\t")[0];
            Quickshell.execDetached(["bash", "-c", `${root.cliphistBinary} decode ${entryNumber} | wl-copy; ${root.pressPasteCommand}`]);
        }
    }

    function superpaste(count, isImage = false) {
        // Find entries
        const targetEntries = entries.filter(entry => {
            if (!isImage) return true;
            return entryIsImage(entry);
        }).slice(0, count)
        const pasteCommands = [...targetEntries].reverse().map(entry => `printf '${StringUtils.shellSingleQuoteEscape(entry)}' | ${root.cliphistBinary} decode | wl-copy && sleep ${root.pasteDelay} && ${root.pressPasteCommand}`)
        // Act
        Quickshell.execDetached(["bash", "-c", pasteCommands.join(` && sleep ${root.pasteDelay} && `)]);
    }

    Process {
        id: deleteProc
        property string entry: ""
        command: ["bash", "-c", `echo '${StringUtils.shellSingleQuoteEscape(deleteProc.entry)}' | ${root.cliphistBinary} delete`]
        function deleteEntry(entry) {
            deleteProc.entry = entry;
            deleteProc.running = true;
            deleteProc.entry = "";
        }
        onExited: (exitCode, exitStatus) => {
            root.refresh();
        }
    }

    function deleteEntry(entry) {
        deleteProc.deleteEntry(entry);
    }

    Process {
        id: wipeProc
        command: [root.cliphistBinary, "wipe"]
        onExited: (exitCode, exitStatus) => {
            root.refresh();
        }
    }

    function wipe() {
        wipeProc.running = true;
    }

    Connections {
        target: Quickshell
        function onClipboardTextChanged() {
            delayedUpdateTimer.restart()
        }
    }

    Timer {
        id: delayedUpdateTimer
        interval: Config.options.hacks.arbitraryRaceConditionDelay
        repeat: false
        onTriggered: {
            root.refresh()
        }
    }

    Process {
        id: readProc
        property list<string> buffer: []

        command: [root.cliphistBinary, "list"]

        stdout: SplitParser {
            onRead: (line) => {
                readProc.buffer.push(line)
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                root.entries = readProc.buffer
            } else {
                console.error("[Cliphist] Failed to refresh with code", exitCode, "and status", exitStatus)
            }
        }
    }

    IpcHandler {
        target: "cliphistService"

        function update(): void {
            root.refresh()
        }
    }
}
