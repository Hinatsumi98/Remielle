import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick

/**
 * The next event within a day, for the lock screen.
 */
Rectangle {
    id: root
    readonly property var next: {
        DateTime.clock.minutes;
        const now = Date.now();
        return CalendarEvents.events.find(event => event.end > now && event.start < now + 86400000 && (!event.allDay || event.start > now - 86400000)) ?? null;
    }
    visible: root.next !== null
    implicitWidth: Math.min(480, row.implicitWidth + 32)
    implicitHeight: 40
    radius: height / 2
    color: Appearance.glass.panelStrong
    border.width: 1
    border.color: Appearance.glass.border
    clip: true

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        MaterialSymbol {
            anchors.verticalCenter: parent.verticalCenter
            text: "event_note"
            iconSize: Appearance.font.pixelSize.larger
            color: Appearance.colors.colPrimary
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 420)
            elide: Text.ElideRight
            textFormat: Text.PlainText
            color: Appearance.colors.colOnLayer0
            text: {
                if (!root.next) return "";
                const today = new Date(DateTime.clock.date).setHours(0, 0, 0, 0) === new Date(Math.max(root.next.start, Date.now())).setHours(0, 0, 0, 0);
                return `${today ? "" : Translation.tr("Tomorrow") + " "}${CalendarEvents.timeText(root.next)}  ${root.next.title}`;
            }
        }
    }
}
