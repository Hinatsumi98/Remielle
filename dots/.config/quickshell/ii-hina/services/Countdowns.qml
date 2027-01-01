pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.services
import Quickshell
import QtQuick

/**
 * Days until the dates in Config.options.countdowns.items: { name, date: "yyyy-mm-dd", yearly }
 */
Singleton {
    id: root

    readonly property int day: DateTime.clock.date.getDate() // So everything below changes at midnight
    readonly property var upcoming: {
        root.day;
        return Config.options.countdowns.items
            .map(item => ({ name: item.name, days: root.daysUntil(item) }))
            .filter(item => item.days >= 0)
            .sort((a, b) => a.days - b.days);
    }

    function parse(text) {
        const match = /^(\d{4})-(\d{1,2})-(\d{1,2})$/.exec(String(text ?? "").trim());
        if (!match) return null;
        const date = new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]));
        return date.getMonth() === Number(match[2]) - 1 ? date : null; // No 31st of February
    }

    // -1 when it's over
    function daysUntil(item) {
        const date = root.parse(item.date);
        if (!date) return -1;
        const today = root.today();
        if (item.yearly && date < today) {
            date.setFullYear(today.getFullYear());
            if (date < today) date.setFullYear(today.getFullYear() + 1);
        }
        return Math.max(-1, root.daysFromToday(date));
    }

    function today() {
        const now = new Date();
        return new Date(now.getFullYear(), now.getMonth(), now.getDate());
    }

    function daysFromToday(date) {
        const day = new Date(date.getFullYear(), date.getMonth(), date.getDate());
        return Math.round((day - root.today()) / 86400000); // Rounded, because of daylight saving time
    }

    function label(days) {
        if (days === 0) return Translation.tr("Today");
        if (days === 1) return Translation.tr("Tomorrow");
        return Translation.tr("%1 days").arg(days);
    }

    function add(name, date, yearly) {
        if (!name.trim() || !root.parse(date)) return false;
        Config.options.countdowns.items = [...Config.options.countdowns.items, { name: name.trim(), date: date.trim(), yearly: yearly }];
        return true;
    }

    function remove(index) {
        Config.options.countdowns.items = Config.options.countdowns.items.filter((_, i) => i !== index);
    }
}
