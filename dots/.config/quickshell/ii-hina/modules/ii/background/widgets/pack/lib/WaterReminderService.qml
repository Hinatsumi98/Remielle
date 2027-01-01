pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.functions

/**
 * Glasses of water per day, kept for two weeks in ~/.local/state/ii-hina/water.json.
 */
Singleton {
    id: root
    readonly property int dailyGoal: PackConfig.widgets.water_reminder?.dailyGoal || 8
    property var history: PackBridge.sample ? root.samples() : ({})
    readonly property string today: FocusStats.key(DateTime.clock.date)
    readonly property int glassesDrunk: root.history[root.today] ?? 0

    function samples() {
        const days = {};
        [5, 8, 6, 7, 8, 4, 5].forEach((glasses, i) => days[root.key(6 - i)] = glasses);
        return days;
    }
    function key(daysAgo) {
        const day = new Date();
        day.setDate(day.getDate() - daysAgo);
        return FocusStats.key(day);
    }
    function ensureToday() {}
    function addGlass() {
        root.drink(1);
    }
    function drink(change) {
        if (PackBridge.sample) return;
        const next = {};
        for (let i = 13; i >= 0; i--) if (root.history[root.key(i)]) next[root.key(i)] = root.history[root.key(i)];
        next[root.today] = Math.max(0, Math.min(99, root.glassesDrunk + change));
        root.history = next;
        file.setText(JSON.stringify(next));
    }
    // The last seven days, oldest first
    function week() {
        return [6, 5, 4, 3, 2, 1, 0].map(daysAgo => {
            const day = new Date();
            day.setDate(day.getDate() - daysAgo);
            return { date: day, glasses: root.history[FocusStats.key(day)] ?? 0 };
        });
    }

    FileView {
        id: file
        path: PackBridge.sample ? "" : FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/water.json`)
        onLoaded: {
            try {
                root.history = JSON.parse(file.text());
            } catch (error) {
                console.log("[Widgets] Could not read water.json: " + error);
            }
        }
    }
}
