pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Public holidays as all-day events, from date.nager.at. Off until a country is set.
 * The idea comes from ii-p3drovfx, see CREDITS.md.
 */
Singleton {
    id: root
    property bool active: false // Only the main shell asks for them
    readonly property string country: {
        const code = Config.options.calendar.holidayCountry.trim().toUpperCase();
        return /^[A-Z]{2}$/.test(code) ? code : "";
    }
    property var cache: ({}) // "GB-2027" -> [{ date, name }]
    property bool ready: false
    readonly property int year: DateTime.clock.date.getFullYear()
    readonly property var events: root.country === "" ? [] : [root.year, root.year + 1]
        .reduce((all, year) => all.concat(root.cache[`${root.country}-${year}`] ?? []), [])
        .map(day => {
            const [year, month, date] = day.date.split("-").map(Number);
            return {
                uid: `holiday-${day.date}-${day.name}`, title: day.name, location: "", allDay: true,
                start: new Date(year, month - 1, date).getTime(), end: new Date(year, month - 1, date + 1).getTime()
            };
        })

    function fetch() {
        if (!root.active || !root.ready || root.country === "" || proc.running) return;
        const year = [root.year, root.year + 1].find(year => root.cache[`${root.country}-${year}`] === undefined);
        if (year === undefined) return;
        proc.key = `${root.country}-${year}`;
        proc.exec(["curl", "-sSfL", "--max-time", "20", `https://date.nager.at/api/v3/PublicHolidays/${year}/${root.country}`]);
    }

    onActiveChanged: fetchTimer.restart()
    onReadyChanged: fetchTimer.restart()
    onCountryChanged: fetchTimer.restart()
    onYearChanged: fetchTimer.restart()
    Timer {
        id: fetchTimer
        interval: 1500
        onTriggered: root.fetch()
    }
    Timer { // When there was no internet
        interval: 30 * 60000
        repeat: true
        running: root.active && root.country !== ""
        onTriggered: root.fetch()
    }

    Process {
        id: proc
        property string key: ""
        stdout: StdioCollector {
            id: output
        }
        onExited: exitCode => {
            if (exitCode !== 0) return console.log("[Holidays] Could not get " + proc.key);
            try {
                const days = JSON.parse(output.text).filter(day => day.global !== false && /^\d{4}-\d{2}-\d{2}$/.test(day.date))
                    .map(day => ({ date: day.date, name: String(day.localName || day.name) }));
                root.cache = Object.assign({}, root.cache, { [proc.key]: days });
                file.setText(JSON.stringify(root.cache));
                fetchTimer.restart(); // The other year
            } catch (error) {
                console.log("[Holidays] Unusable answer for " + proc.key);
            }
        }
    }

    FileView {
        id: file
        path: root.active ? FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/holidays.json`) : ""
        printErrors: false
        onLoaded: {
            if (root.ready) return;
            try {
                root.cache = JSON.parse(file.text());
            } catch (error) {} // Only a cache
            root.ready = true;
        }
        onLoadFailed: root.ready = true
    }
}
