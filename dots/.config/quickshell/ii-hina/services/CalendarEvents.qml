pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick
import "../modules/common/functions/quickEvent.js" as QuickEvent

/**
 * Events from calendar files and links, and reminders for them.
 * Links can be private, so they're never logged or passed as arguments.
 */
Singleton {
    id: root

    property bool active: false // Turned on by whoever needs events
    property bool reminders: false // Only the main shell sends them
    readonly property var sources: Config.options.calendar.sources
    readonly property string sourceKey: JSON.stringify(root.sources) // The list itself changes whenever settings are saved
    readonly property string ownCalendar: root.ownPath + ".ics"
    signal reminded(event: var)
    property var results: ({}) // Source -> { events, error }
    readonly property string ownPath: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/events`)
    property var ownEvents: [] // Added in the sidebar: { uid, title, start, allDay, repeat }
    property bool ownReady: false
    readonly property var events: [].concat(...[...root.sources, root.ownCalendar].map(source => root.results[source]?.events ?? []), Holidays.events)
        .sort((a, b) => a.start - b.start)
    readonly property var byDay: {
        const days = {};
        for (const event of root.events) {
            const day = new Date(event.start);
            day.setHours(0, 0, 0, 0);
            // An event ending at midnight doesn't touch the next day
            for (let i = 0; i < 60 && (i === 0 || day.getTime() < event.end); i++) {
                const key = root.dayKey(day);
                if (!days[key]) days[key] = [];
                days[key].push(event);
                day.setDate(day.getDate() + 1);
            }
        }
        return days;
    }
    readonly property bool loading: fetchProc.running
    property real lastCheck: 0

    function load() {
        root.reminders = true;
        Holidays.active = true;
        root.active = true;
    }

    function dayKey(date) {
        return `${date.getFullYear()}-${date.getMonth()}-${date.getDate()}`;
    }

    function on(date) {
        return root.byDay[root.dayKey(date)] ?? [];
    }

    function timeText(event) {
        return event.allDay ? Translation.tr("All day")
            : Qt.locale().toString(new Date(event.start), Config.options.time.format);
    }

    // Links show only their site, since the rest can be a secret
    function sourceName(source) {
        const match = /^[a-z]+:\/\/([^\/]+)/i.exec(source);
        return match && !source.startsWith("file:") ? match[1].replace(/^.*@/, "") : FileUtils.fileNameForPath(source);
    }

    function add(source) {
        source = source.trim();
        if (!source || root.sources.includes(source)) return;
        Config.options.calendar.sources = [...root.sources, source];
    }

    function remove(source) {
        Config.options.calendar.sources = root.sources.filter(item => item !== source);
    }

    // ---- Events added in the sidebar ----

    function preview(text) {
        return QuickEvent.parse(text, new Date());
    }

    function addOwn(text) {
        const event = root.preview(text);
        if (!event || !root.ownReady) return false;
        root.saveOwn([...root.ownEvents, {
            uid: `own-${Date.now()}-${Math.floor(Math.random() * 1e6)}`,
            title: event.title, start: event.start.getTime(), allDay: event.allDay, repeat: event.repeat,
        }]);
        return true;
    }

    function isOwn(event) {
        return root.ownEvents.some(own => own.uid === event.uid);
    }

    function removeOwn(event) {
        root.saveOwn(root.ownEvents.filter(own => own.uid !== event.uid));
    }

    function saveOwn(events) {
        root.ownEvents = events;
        ownFile.setText(JSON.stringify(events, null, 1));
        root.writeCalendar();
    }

    // The same events as a calendar file, which other apps can open too
    function writeCalendar() {
        const escape = text => String(text).replace(/([\\;,])/g, "\\$1").replace(/\r?\n/g, "\\n");
        const lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//ii-hina//EN"];
        for (const event of root.ownEvents) {
            const start = new Date(event.start);
            const end = new Date(event.start + 3600000);
            lines.push("BEGIN:VEVENT", `UID:${event.uid}`, `SUMMARY:${escape(event.title)}`,
                event.allDay ? `DTSTART;VALUE=DATE:${Qt.formatDate(start, "yyyyMMdd")}` : `DTSTART:${Qt.formatDateTime(start, "yyyyMMddTHHmmss")}`);
            if (!event.allDay) lines.push(`DTEND:${Qt.formatDateTime(end, "yyyyMMddTHHmmss")}`);
            if (["daily", "weekly", "monthly", "yearly"].includes(event.repeat)) lines.push(`RRULE:FREQ=${event.repeat.toUpperCase()}`);
            lines.push("END:VEVENT");
        }
        lines.push("END:VCALENDAR", "");
        ownCalendarFile.setText(lines.join("\r\n"));
    }

    function reloadOwn() {
        root.ownReady = false;
        ownFile.reload();
    }

    FileView {
        id: ownFile
        path: root.ownPath + ".json"
        printErrors: false // It isn't there until something is saved
        onLoaded: {
            if (root.ownReady) return;
            try {
                const events = JSON.parse(ownFile.text());
                if (!Array.isArray(events)) throw new Error("not a list");
                root.ownEvents = events;
                root.ownReady = true;
                root.writeCalendar();
            } catch (error) {
                console.log("[CalendarEvents] Could not read events.json, new events can't be added: " + error);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.ownReady = true;
        }
    }

    FileView {
        id: ownCalendarFile
        path: root.ownCalendar
        printErrors: false
        onSaved: Qt.callLater(root.refresh)
    }
    onOwnReadyChanged: Qt.callLater(root.refresh)

    function refresh() {
        if (!root.active || !Config.ready || !root.ownReady) return;
        if (root.sources.length === 0 && root.ownEvents.length === 0) {
            root.results = {};
            return;
        }
        if (fetchProc.running) {
            fetchProc.again = true;
            return;
        }
        fetchProc.asked = [...root.sources, ...(root.ownEvents.length > 0 ? [root.ownCalendar] : [])];
        fetchProc.stdinEnabled = true;
        fetchProc.running = true;
    }

    onActiveChanged: Qt.callLater(root.refresh)
    onSourceKeyChanged: Qt.callLater(root.refresh)

    Process {
        id: fetchProc
        property var asked: []
        property bool again: false
        command: ["python3", FileUtils.trimFileProtocol(`${Directories.scriptPath}/calendar/events.py`)]
        onStarted: {
            fetchProc.write(JSON.stringify(fetchProc.asked) + "\n");
            fetchProc.stdinEnabled = false;
        }
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const output = JSON.parse(text);
                    const next = {};
                    fetchProc.asked.forEach((source, index) => {
                        const result = output[index];
                        // Keep the known events while a site can't be reached
                        next[source] = { events: result.events ?? root.results[source]?.events ?? [], error: result.error ?? "" };
                    });
                    root.results = next;
                } catch (error) {
                    console.log("[CalendarEvents] The calendar script gave no usable output");
                }
            }
        }
        onExited: {
            if (!fetchProc.again) return;
            fetchProc.again = false;
            Qt.callLater(root.refresh);
        }
    }

    Timer {
        interval: 30 * 60000
        repeat: true
        running: root.active && root.events.length + root.sources.length > 0
        onTriggered: root.refresh()
    }

    Timer {
        interval: 20000
        repeat: true
        running: root.reminders && root.events.length > 0 && Config.options.calendar.reminder >= 0
        onTriggered: {
            const now = Date.now();
            const before = Config.options.calendar.reminder * 60000;
            // After sleeping, still remind about what hasn't started more than 5 minutes ago
            const since = Math.max(root.lastCheck, now - before - 300000);
            for (const event of root.events) {
                if (event.allDay || event.start - before > now || event.start - before <= since || event.start < now - 300000) continue;
                Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "office-calendar", "--", event.title,
                    StringUtils.escapeHtml([root.timeText(event), event.location].filter(Boolean).join(" • "))]);
                root.reminded(event);
            }
            root.lastCheck = now;
        }
        onRunningChanged: if (running) root.lastCheck = Date.now()
    }
}
