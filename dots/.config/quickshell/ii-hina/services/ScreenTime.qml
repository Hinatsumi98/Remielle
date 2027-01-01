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
    property var hours: ({}) // "yyyy-MM-dd" -> seconds for each hour
    property var warned: ({}) // App -> the day its limit was said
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
        root.hours = {};
        file.setText("{}");
        hoursFile.setText("{}");
    }

    function add(id, seconds) {
        const key = FocusStats.key(new Date());
        const next = Object.assign({}, root.days);
        next[key] = Object.assign({}, next[key]);
        next[key][id] = (next[key][id] ?? 0) + seconds;
        for (const old of Object.keys(next).sort().slice(0, -30)) delete next[old];
        root.days = next;
        const hours = Object.assign({}, root.hours);
        hours[key] = Array.from(hours[key] ?? Array(24).fill(0));
        hours[key][new Date().getHours()] += seconds;
        for (const old of Object.keys(hours).sort().slice(0, -30)) delete hours[old];
        root.hours = hours;
        root.checkLimit(id, next[key][id], key);
    }

    // Says it once a day when an app has used up its time
    function checkLimit(id, seconds, day) {
        const limit = Config.options.screenTime.limits.find(limit => limit.app === id);
        if (!limit || seconds < limit.minutes * 60 || root.warned[id] === day) return;
        root.warned[id] = day;
        const name = DesktopEntries.heuristicLookup(id)?.name || id;
        Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "appointment-soon", "--",
            Translation.tr("%1: %2 used today").arg(name).arg(FocusStats.duration(Math.round(seconds / 60))), Translation.tr("That's the limit you set.")]);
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
            if (++ticks % 4 === 0) { // Once a minute
                file.setText(JSON.stringify(root.days));
                hoursFile.setText(JSON.stringify(root.hours));
            }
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
        printErrors: false // It isn't there until something is saved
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

    FileView {
        id: hoursFile
        path: root.running ? FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/screen-time-hours.json`) : ""
        printErrors: false // It isn't there until something is saved
        onLoaded: {
            try {
                root.hours = JSON.parse(hoursFile.text());
            } catch (error) {
                console.log("[ScreenTime] Could not read screen-time-hours.json: " + error);
            }
        }
    }
}
