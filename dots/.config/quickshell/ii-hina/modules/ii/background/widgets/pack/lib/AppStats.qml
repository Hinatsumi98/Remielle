pragma Singleton

import QtQuick
import Quickshell
import qs.services

/** ii-hina's screen time in the shape the pack's widgets expect. */
Singleton {
    id: root
    readonly property var history: PackBridge.sample ? null : ScreenTime.days
    readonly property string todayDate: FocusStats.key(DateTime.clock.date)
    function ensureDates(dates) {}
    function recentDates(count) {
        return Array.from({ length: count }, (_, i) => {
            const day = new Date();
            day.setDate(day.getDate() - (count - 1 - i));
            return FocusStats.key(day);
        });
    }
    // Seconds for each hour of that day
    function deviceHours(date, field) {
        if (PackBridge.sample) return Array.from({ length: 24 }, (_, hour) => hour < 9 || hour > 22 ? 0 : 600 + hour * 397 % 2600);
        return ScreenTime.hours[date] ?? Array(24).fill(0);
    }
    function displayName(id) {
        return DesktopEntries.heuristicLookup(id)?.name || id;
    }
    function iconFor(id) {
        return AppSearch.guessIcon(id);
    }
}
