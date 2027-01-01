pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Cuts the character out of the wallpaper, so the clock can stand behind it.
 * The idea and script come from ii-p3drovfx, see CREDITS.md.
 * Nothing is downloaded until someone asks for it in Settings.
 */
Singleton {
    id: root
    readonly property var options: Config.options.background.depth
    readonly property string folder: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/depth`)
    readonly property var base: ["bash", FileUtils.trimFileProtocol(`${Directories.scriptPath}/depth/depth.sh`), "--root", root.folder]
    readonly property var models: [
        { id: "anime", name: Translation.tr("Anime and drawings") },
        { id: "general-light", name: Translation.tr("Photos") }
    ]

    property bool running: false // Cutting happens only in the main shell
    property var installed: []
    property string downloading: ""
    property real progress: 0
    property string error: ""

    readonly property string wallpaper: FileUtils.trimFileProtocol(Config.options.background.wallpaperPath)
    readonly property bool active: root.running && Config.ready && root.options.enable
    property var cutout: null // { source, png, x, y, width, height, sourceWidth, sourceHeight }

    function load() {
        root.running = true;
    }

    function check() {
        statusProc.running = true;
    }

    function download(id) {
        if (root.downloading !== "") return;
        root.error = "";
        root.progress = 0;
        root.downloading = id;
        downloadProc.exec([...root.base, "download", id]);
    }

    function cancel() {
        downloadProc.running = false;
    }

    function remove(id) {
        if (root.options.model === id) root.options.enable = false;
        removeProc.exec([...root.base, "remove", id]);
    }

    function handle(line) {
        let event;
        try {
            event = JSON.parse(line);
        } catch (error) {
            return;
        }
        if (event.event === "status") root.installed = event.models;
        else if (event.event === "progress") root.progress = event.total > 0 ? event.received / event.total : 0;
        else if (event.event === "error") {
            root.error = event.message;
            console.log("[DepthEffect] " + event.message);
        } else if (event.event === "result" && event.source) {
            root.cutout = event.empty ? null : Object.assign({}, event, { source: cutProc.wanted });
        }
    }

    function cut() {
        if (!root.active || root.wallpaper === "" || cutProc.running) return;
        if (/\.(mp4|webm|mkv|avi|mov|gif)$/i.test(root.wallpaper)) return;
        cutProc.wanted = root.wallpaper;
        cutProc.model = root.options.model;
        cutProc.exec([...root.base, "segment", "--model", cutProc.model, "--image", cutProc.wanted]);
    }

    onActiveChanged: {
        if (root.active) cutTimer.restart();
        else root.cutout = null;
    }
    onWallpaperChanged: cutTimer.restart()
    Connections {
        target: root.options
        function onModelChanged() {
            cutTimer.restart();
        }
    }
    Timer { // Once the new wallpaper and its colors are in place
        id: cutTimer
        interval: 1500
        onTriggered: root.cut()
    }

    Process {
        id: cutProc
        property string wanted: ""
        property string model: ""
        stdout: SplitParser {
            onRead: line => root.handle(line)
        }
        onExited: {
            if (!root.active) root.cutout = null;
            else if (cutProc.wanted !== root.wallpaper || cutProc.model !== root.options.model) cutTimer.restart();
            else pruneProc.exec([...root.base, "prune"]);
        }
    }
    Process {
        id: pruneProc
    }
    Process {
        id: statusProc
        command: [...root.base, "status"]
        stdout: SplitParser {
            onRead: line => root.handle(line)
        }
    }
    Process {
        id: removeProc
        stdout: SplitParser {
            onRead: line => root.handle(line)
        }
    }
    Process {
        id: downloadProc
        stdout: SplitParser {
            onRead: line => root.handle(line)
        }
        onExited: exitCode => {
            const id = root.downloading;
            root.downloading = "";
            if (exitCode === 0) { // The main shell starts cutting when this changes
                root.options.model = id;
                root.options.enable = true;
            } else if (!root.installed.includes(id)) {
                root.remove(id); // Nothing half downloaded stays behind
            }
        }
    }
}
