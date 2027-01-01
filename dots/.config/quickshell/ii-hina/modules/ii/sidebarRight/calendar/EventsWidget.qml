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

    MaterialTextField {
        id: field
        readonly property var event: CalendarEvents.preview(field.text)
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 10
            leftMargin: 0
        }
        placeholderText: Translation.tr("Add: Dentist Friday 3pm")
        onAccepted: if (CalendarEvents.addOwn(field.text)) field.text = ""
    }
    StyledText {
        id: hint
        anchors {
            top: field.bottom
            left: field.left
            right: field.right
            topMargin: 4
        }
        visible: field.text.trim().length > 0
        elide: Text.ElideRight
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: field.event ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
        text: {
            if (!field.event) return Translation.tr("Add a day or time, like tomorrow or 15:30");
            const repeat = { daily: Translation.tr("every day"), weekly: Translation.tr("every week"), monthly: Translation.tr("every month"), yearly: Translation.tr("every year") }[field.event.repeat];
            return [Qt.locale().toString(field.event.start, field.event.allDay ? "ddd d MMM yyyy" : "ddd d MMM, " + Config.options.time.format), repeat, Translation.tr("Enter to add")].filter(Boolean).join(" • ");
        }
    }

    StyledText {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 30
        width: parent.width - 30
        visible: root.upcoming.length === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: Appearance.colors.colSubtext
        text: CalendarEvents.loading ? Translation.tr("Loading...") : Translation.tr("Nothing planned for the next month")
    }

    StyledListView {
        anchors {
            top: field.bottom
            bottom: parent.bottom
            left: field.left
            right: field.right
            topMargin: hint.visible ? hint.implicitHeight + 12 : 8
            bottomMargin: 10
        }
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
            RippleButton {
                id: removeButton
                visible: CalendarEvents.isOwn(eventItem.modelData)
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    rightMargin: 6
                }
                implicitWidth: 30
                implicitHeight: 30
                buttonRadius: Appearance.rounding.full
                colBackground: "transparent"
                onClicked: CalendarEvents.removeOwn(eventItem.modelData)
                contentItem: MaterialSymbol {
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "delete"
                    iconSize: Appearance.font.pixelSize.larger
                    color: Appearance.colors.colSubtext
                }
                StyledToolTip {
                    text: Translation.tr("Delete (every date, if it repeats)")
                }
            }
            ColumnLayout {
                id: column
                anchors {
                    left: parent.left
                    right: removeButton.visible ? removeButton.left : parent.right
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
