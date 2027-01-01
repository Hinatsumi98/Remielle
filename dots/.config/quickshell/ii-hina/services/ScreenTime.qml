pragma Singleton
pragma ComponentBehavior: Bound

import qs
import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

/**
 * Time spent in each app per day. Off by default, and stays on this computer.
 * The idea comes from qscrow and end4-enhanced, see CREDITS.md.
 */
Singleton {
    id: root
    property bool running: false // Only in the main shell
    property bool ready: false
    property var days: ({}) // "yyyy-MM-dd" -> { window class: seconds }
    readonly property bool counting: root.running && root.ready && Config.ready && Config.options.screenTime.enable
    readonly property var today: {
        DateTime.clock.date.getDate();
        const apps = root.days[FocusStats.key(new Date())] ?? {};
        return Object.keys(apps).map(id => ({ id: id, seconds: apps[id] })).sort((a, b) => b.seconds - a.seconds);
    }
    readonly property int todaySeconds: root.today.reduce((sum, app) => sum + app.seconds, 0)

    function load() {
        root.running = true;
    }

    function clear() {
        root.days = {};
        file.setText("{}");
    }

    function add(id, seconds) {
        const key = FocusStats.key(new Date());
        const next = Object.assign({}, root.days);
        next[key] = Object.assign({}, next[key]);
        next[key][id] = (next[key][id] ?? 0) + seconds;
        for (const old of Object.keys(next).sort().slice(0, -30)) delete next[old];
        root.days = next;
    }

    Timer {
        property int ticks: 0
        interval: 15000
        repeat: true
        running: root.counting
        onTriggered: {
            const app = ToplevelManager.activeToplevel;
            if (!app?.activated || !app.appId || GlobalStates.screenLocked || idle.isIdle) return;
            root.add(app.appId, 15);
            if (++ticks % 4 === 0) file.setText(JSON.stringify(root.days)); // Once a minute
        }
    }

    IdleMonitor {
        id: idle
        enabled: root.counting
        timeout: 180
        respectInhibitors: true // Watching a video still counts
    }

    FileView {
        id: file
        path: root.running ? FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/screen-time.json`) : ""
        onLoaded: {
            if (root.ready) return;
            try {
                root.days = JSON.parse(file.text());
                root.ready = true;
            } catch (error) {
                console.log("[ScreenTime] Could not read screen-time.json, so nothing is counted: " + error);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.ready = true;
        }
    }
}
