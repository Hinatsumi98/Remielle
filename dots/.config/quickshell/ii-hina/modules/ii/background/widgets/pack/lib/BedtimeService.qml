pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.modules.common

/** Bedtime from the reminders in Settings, and how late the last nights were. */
Singleton {
    id: root
    readonly property bool enabled: PackBridge.sample || Config.options.wellbeing.bedtime
    readonly property int minutes: Math.max(0, Scenes.minutes(Config.options.wellbeing.bedtimeAt))
    readonly property var nights: ScreenTime.hours

    function nightKey(date) {
        const day = new Date(date);
        if (day.getHours() < 5) day.setDate(day.getDate() - 1);
        return FocusStats.key(day);
    }
    function targetFor(key) {
        const [year, month, day] = key.split("-").map(Number);
        const late = root.minutes < 5 * 60 ? 1 : 0; // After midnight is still that evening
        return new Date(year, month - 1, day + late, 0, root.minutes);
    }
    function phaseAt(date) {
        const late = (date.getTime() - root.targetFor(root.nightKey(date)).getTime()) / 60000;
        return late >= 0 ? "bedtime" : late >= -45 ? "windDown" : "none";
    }
    // The last hour with the screen in use, for each of the last nights
    function history(count) {
        return Array.from({ length: count }, (_, i) => {
            const day = new Date();
            day.setDate(day.getDate() - (count - i));
            const key = FocusStats.key(day);
            const target = root.targetFor(key);
            let last = 0;
            if (PackBridge.sample) last = target.getTime() + [-40, 25, -15, 70, 10, -55, 35][i % 7] * 60000;
            else {
                for (let hour = 18; hour < 29; hour++) {
                    const at = new Date(day.getFullYear(), day.getMonth(), day.getDate(), hour);
                    const seconds = ScreenTime.hours[FocusStats.key(at)]?.[at.getHours()] ?? 0;
                    if (seconds > 0) last = at.getTime() + seconds * 1000;
                }
            }
            return { night: key, date: day, target: target, lastActive: last, lateSeconds: last ? (last - target.getTime()) / 1000 : 0, estimated: false, source: last ? "pc" : "" };
        });
    }
}
