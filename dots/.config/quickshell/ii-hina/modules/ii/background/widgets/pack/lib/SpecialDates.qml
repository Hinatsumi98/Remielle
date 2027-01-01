pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.modules.common

/**
 * The countdowns from Settings. A yearly one whose name says birthday counts as a birthday.
 */
Singleton {
    id: root
    readonly property var birthday: /\b(birthday|bday)\b|🎂/i
    function upcoming(today) {
        const day = new Date(today.getFullYear(), today.getMonth(), today.getDate());
        const items = PackBridge.sample
            ? [["Birthday Mika", 6, true], [Translation.tr("Holiday"), 19, false], ["Birthday Ren", 41, true], [Translation.tr("Concert"), 63, false]]
                .map(([name, days, yearly]) => ({ name: name, days: days, yearly: yearly }))
            : Config.options.countdowns.items.map(item => ({ name: item.name, days: Countdowns.daysUntil(item), yearly: item.yearly, from: item.date }));
        return items.filter(item => item.days >= 0).sort((a, b) => a.days - b.days).map((item, i) => {
            const date = new Date(day.getFullYear(), day.getMonth(), day.getDate() + item.days);
            const isBirthday = item.yearly && root.birthday.test(item.name);
            const name = isBirthday ? item.name.replace(root.birthday, "").replace(/['’]s\s*$/, "").replace(/^[\s:,-]+|[\s:,-]+$/g, "") : item.name;
            const born = item.from ? Countdowns.parse(item.from)?.getFullYear() ?? 0 : 0;
            return {
                entry: { id: `${i}-${item.name}`, title: name || item.name, kind: isBirthday ? "birthday" : "countdown" },
                date: date, days: item.days, years: item.yearly && born > 1900 && date.getFullYear() > born ? date.getFullYear() - born : -1
            };
        });
    }
    function contactOf(entry) {
        return null;
    }
    function label(entry, years) {
        return entry.title;
    }
}
