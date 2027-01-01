pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Finished Pomodoro focus sessions per day. Stays on this computer.
 */
Singleton {
    id: root
    property var days: ({}) // "yyyy-MM-dd" -> { sessions, minutes }
    property bool ready: false
    readonly property var week: {
        DateTime.clock.date.getDate(); // A new day moves the week
        const now = new Date();
        return [6, 5, 4, 3, 2, 1, 0].map(ago => {
            const date = new Date(now.getFullYear(), now.getMonth(), now.getDate() - ago);
            return Object.assign({ date: date, sessions: 0, minutes: 0 }, root.days[root.key(date)]);
        });
    }
    readonly property var today: root.week[6]
    readonly property int weekMinutes: root.week.reduce((sum, day) => sum + day.minutes, 0)

    function key(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }

    function duration(minutes) {
        const hours = Math.floor(minutes / 60);
        if (hours > 0 && minutes % 60 === 0) return Translation.tr("%1 h").arg(hours);
        return hours > 0 ? Translation.tr("%1 h %2 min").arg(hours).arg(minutes % 60) : Translation.tr("%1 min").arg(minutes);
    }

    function add(minutes) {
        if (!root.ready) return;
        const next = Object.assign({}, root.days);
        const key = root.key(new Date());
        next[key] = { sessions: (next[key]?.sessions ?? 0) + 1, minutes: (next[key]?.minutes ?? 0) + Math.round(minutes) };
        for (const old of Object.keys(next).sort().slice(0, -400)) delete next[old];
        root.days = next;
        file.setText(JSON.stringify(next, null, 1));
    }

    function reload() {
        root.ready = false;
        file.reload();
    }

    FileView {
        id: file
        path: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/focus.json`)
        printErrors: false // It isn't there until something is saved
        onLoaded: {
            if (root.ready) return;
            try {
                root.days = JSON.parse(file.text());
                root.ready = true;
            } catch (error) {
                console.log("[FocusStats] Could not read focus.json, new sessions won't be saved: " + error);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.ready = true;
        }
    }
}
