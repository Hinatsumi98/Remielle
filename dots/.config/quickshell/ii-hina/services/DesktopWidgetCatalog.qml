pragma Singleton

import qs.services
import QtQuick
import Quickshell

/**
 * Every desktop widget that's switched on in Settings → Widgets.
 * "file" is set for those in background/widgets/desktop; Background.qml places the others itself.
 */
Singleton {
    readonly property var all: [
        { id: "note", icon: "sticky_note_2", name: Translation.tr("Note"), file: "NoteWidget" },
        { id: "todo", icon: "checklist", name: Translation.tr("To-do"), file: "TodoWidget" },
        { id: "calendar", icon: "calendar_month", name: Translation.tr("Calendar"), file: "CalendarWidget" },
        { id: "timer", icon: "timer", name: Translation.tr("Timer"), file: "TimerWidget" },
        { id: "countdown", icon: "event_upcoming", name: Translation.tr("Countdowns") },
        { id: "wordclock", icon: "match_case", name: Translation.tr("Clock in words"), file: "WordClockWidget" },
        { id: "ringclock", icon: "adjust", name: Translation.tr("Ring clock"), file: "RingClockWidget" },
        { id: "worldclock", icon: "public", name: Translation.tr("World clock"), file: "WorldClockWidget" },
        { id: "photo", icon: "image", name: Translation.tr("Picture"), file: "PhotoWidget" },
        { id: "text", icon: "title", name: Translation.tr("Your own text"), file: "TextWidget" },
        { id: "record", icon: "album", name: Translation.tr("Record player") },
        { id: "visualizer", icon: "graphic_eq", name: Translation.tr("Music bars"), file: "VisualizerWidget" },
        { id: "lyrics", icon: "lyrics", name: Translation.tr("Lyrics") },
        { id: "resources", icon: "memory", name: Translation.tr("PC usage"), file: "ResourcesWidget" },
        { id: "batteries", icon: "battery_horiz_075", name: Translation.tr("Batteries"), file: "BatteriesWidget" },
        { id: "screentime", icon: "hourglass", name: Translation.tr("Screen time"), file: "ScreenTimeWidget" },
        { id: "companion", icon: "cruelty_free", name: Translation.tr("Companion") }
    ]
    readonly property var placed: all.filter(widget => widget.file !== undefined)
}
