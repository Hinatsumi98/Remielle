pragma Singleton
pragma ComponentBehavior: Bound

import qs
import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

/**
 * Changes the wallpaper on a timer, from a folder or from favorites.
 */
Singleton {
    id: root

    readonly property var options: Config.options.background.rotation
    readonly property bool enabled: Config.ready && Persistent.ready && root.options.enable
    readonly property string folder: root.options.folder.length > 0
        ? FileUtils.trimFileProtocol(root.options.folder).replace(/^~(?=\/|$)/, FileUtils.trimFileProtocol(Directories.home))
        : Directories.wallpaperDownloads
    readonly property bool paused: GlobalStates.screenLocked || Scenes.holdsWallpaper || DayNight.holdsWallpaper || (root.options.pauseWhenFullscreen
        && Hyprland.workspaces.values.some(ws => ws.active && ws.toplevels.values.some(window => window.wayland?.fullscreen)))

    function load() {}

    function restartInterval() {
        Persistent.states.wallpaper.lastRotation = Date.now();
    }

    function next() {
        root.restartInterval();
        if (root.options.source === "favorites") {
            const usable = ArtLibrary.favorites.filter(item => ArtLibrary.ratingAllowed(item)
                && !["mp4", "webm", "gif", "zip", "swf"].includes(String(item.file_ext ?? "").toLowerCase()));
            const current = ArtLibrary.creditKey(Config.options.background.wallpaperPath);
            const index = root.pick(usable.map(item => ArtLibrary.creditKey(ArtLibrary.fileName(ArtLibrary.imageUrl(item)))), current);
            if (index >= 0) ArtLibrary.save(usable[index], { apply: true, quiet: true });
        } else {
            listProc.running = true;
        }
    }

    // Index of the next entry, or -1 if there's nothing to change to
    function pick(names, current) {
        const currentIndex = names.indexOf(current);
        if (names.length === 0 || (names.length === 1 && currentIndex === 0)) return -1;
        if (!root.options.shuffle) return (currentIndex + 1) % names.length;
        const others = names.map((_, index) => index).filter(index => index !== currentIndex);
        return others[Math.floor(Math.random() * others.length)];
    }

    // Turning it on starts a full wait, but restarting the shell continues the old one
    onEnabledChanged: {
        if (!root.enabled) Persistent.states.wallpaper.lastRotation = 0;
        else if (Persistent.states.wallpaper.lastRotation === 0) root.restartInterval();
    }

    Connections { // Picking a wallpaper by hand restarts the wait
        target: Config.options.background
        enabled: root.enabled
        function onWallpaperPathChanged() {
            root.restartInterval();
        }
    }

    Timer {
        interval: 15000
        repeat: true
        running: root.enabled && !root.paused
        onTriggered: {
            if (Date.now() - Persistent.states.wallpaper.lastRotation >= root.options.interval * 60000) root.next();
        }
    }

    Process {
        id: listProc
        command: ["find", "-L", root.folder, "-maxdepth", "1", "-type", "f", "-regextype", "posix-extended", "-iregex", ".*\\.(jpe?g|png|webp|avif|bmp)"]
        stdout: StdioCollector {
            onStreamFinished: {
                const files = text.split("\n").filter(Boolean).sort();
                const index = root.pick(files, FileUtils.trimFileProtocol(Config.options.background.wallpaperPath));
                if (index >= 0) Quickshell.execDetached(["bash", Directories.wallpaperSwitchScriptPath, "--no-upscale-prompt", "--image", files[index]]);
            }
        }
    }

    IpcHandler {
        target: "wallpaperRotation"

        function next(): void {
            root.next();
        }
    }
}
