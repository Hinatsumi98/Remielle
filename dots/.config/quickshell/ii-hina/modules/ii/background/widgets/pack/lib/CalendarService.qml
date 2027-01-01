pragma Singleton

import QtQuick
import Quickshell
import qs.services

/**
 * ii-hina's calendar in the shape the pack's widgets expect.
 */
Singleton {
    id: root
    Component.onCompleted: if (!PackBridge.sample) CalendarEvents.active = true
    readonly property bool eventsAvailable: true
    readonly property var events: {
        if (!PackBridge.sample) return CalendarEvents.events.map(event => root.convert(event));
        const now = PackBridge.now;
        const at = (day, hour) => new Date(now.getFullYear(), now.getMonth(), now.getDate() + day, hour).getTime();
        return [
            [0, now.getHours() + 1, Translation.tr("Lunch with a friend")], [1, 10, Translation.tr("Dentist")],
            [2, 18, Translation.tr("Movie night")], [4, 9, Translation.tr("Train home")]
        ].map(([day, hour, title], i) => root.convert({ uid: `sample${i}`, title: title, location: "", allDay: false, start: at(day, hour), end: at(day, hour + 1) }));
    }
    readonly property var byDay: {
        const days = {};
        for (const event of root.events) {
            const day = new Date(event.startDate);
            day.setHours(0, 0, 0, 0);
            for (let i = 0; i < 60 && (i === 0 || day < event.endDate); i++) {
                const key = root.dayKey(day);
                (days[key] = days[key] ?? []).push(event);
                day.setDate(day.getDate() + 1);
            }
        }
        return days;
    }

    function convert(event) {
        return {
            uid: event.uid, content: event.title, summary: event.title, title: event.title, location: event.location ?? "",
            allDay: event.allDay, startDate: new Date(event.start), endDate: new Date(event.end), color: ""
        };
    }
    function dayKey(date) {
        return Qt.formatDate(date, "yyyy-MM-dd");
    }
    function isAllDayEvent(event) {
        return event?.allDay === true;
    }
    function eventsForDay(date) {
        return root.byDay[root.dayKey(date)] ?? [];
    }
}
