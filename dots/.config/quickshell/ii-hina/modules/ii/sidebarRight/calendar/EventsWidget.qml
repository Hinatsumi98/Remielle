pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * What's next in the calendars, for the coming month.
 */
Item {
    id: root
    readonly property var upcoming: {
        DateTime.clock.minutes; // Finished events drop out
        const now = Date.now();
        return CalendarEvents.events.filter(event => event.end > now || event.start > now).filter(event => event.start < now + 31 * 86400000).slice(0, 60);
    }

    function dayText(event) {
        const days = Countdowns.daysFromToday(new Date(event.start));
        if (days <= 0) return Translation.tr("Today");
        if (days === 1) return Translation.tr("Tomorrow");
        return Qt.locale().toString(new Date(event.start), "ddd d MMM");
    }

    StyledText {
        anchors.centerIn: parent
        width: parent.width - 30
        visible: root.upcoming.length === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: Appearance.colors.colSubtext
        text: CalendarEvents.loading ? Translation.tr("Loading...") : Translation.tr("Nothing planned for the next month")
    }

    StyledListView {
        anchors.fill: parent
        anchors.margins: 10
        anchors.leftMargin: 0
        clip: true
        spacing: 5
        animateAppearance: false
        model: root.upcoming
        delegate: Rectangle {
            id: eventItem
            required property var modelData
            width: ListView.view.width
            implicitHeight: column.implicitHeight + 16
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer2
            ColumnLayout {
                id: column
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    margins: 10
                }
                spacing: 1
                StyledText {
                    Layout.fillWidth: true
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    color: Appearance.colors.colOnLayer2
                    text: eventItem.modelData.title
                }
                StyledText {
                    Layout.fillWidth: true
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    text: [root.dayText(eventItem.modelData), CalendarEvents.timeText(eventItem.modelData), eventItem.modelData.location].filter(Boolean).join(" • ")
                }
            }
        }
    }
}
