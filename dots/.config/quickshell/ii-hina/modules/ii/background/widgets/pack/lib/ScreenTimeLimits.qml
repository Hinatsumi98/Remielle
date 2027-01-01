pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.modules.common

/** Daily limits per app from Settings, and what's left of them. */
Singleton {
    id: root
    readonly property int revision: ScreenTime.todaySeconds
    readonly property var limits: PackBridge.sample
        ? [{ name: Translation.tr("Browser"), keys: ["firefox"], minutes: 120 }, { name: Translation.tr("Chat"), keys: ["discord"], minutes: 45 }]
        : Config.options.screenTime.limits.map(limit => ({ name: "", keys: [limit.app], minutes: limit.minutes }))
    function watch(on) {}
    function appliesToday(rule) {
        return true;
    }
    function todayApps() {
        if (PackBridge.sample) return [["firefox", 5400], ["kitty", 3900], ["discord", 1900], ["steam", 1300]].map(([key, seconds]) => ({ key: key, seconds: seconds }));
        return ScreenTime.today.map(app => ({ key: app.id, seconds: app.seconds }));
    }
    function budgetFor(rule) {
        return rule.minutes * 60;
    }
    function usedFor(rule) {
        return root.todayApps().find(app => app.key === rule.keys[0])?.seconds ?? 0;
    }
    function stateFor(rule) {
        const left = root.budgetFor(rule) - root.usedFor(rule);
        return left <= 0 ? "reached" : left <= 300 ? "warn" : "ok";
    }
    function formatSeconds(seconds) {
        return root.formatMinutes(Math.round(Math.max(0, seconds) / 60));
    }
    function formatMinutes(minutes) {
        return FocusStats.duration(Math.round(minutes));
    }
}
