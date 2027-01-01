pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "calendar"
    readonly property date today: DateTime.clock.date
    readonly property string todayKey: CalendarEvents.dayKey(root.today)
    readonly property var days: { // From the Monday before the 1st
        root.todayKey;
        const first = new Date(root.today.getFullYear(), root.today.getMonth(), 1);
        const offset = (first.getDay() + 6) % 7;
        const length = new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate();
        return Array.from({ length: Math.ceil((offset + length) / 7) * 7 }, (_, i) => new Date(first.getFullYear(), first.getMonth(), 1 - offset + i));
    }
    readonly property var next: CalendarEvents.events.filter(event => event.end > root.today.getTime()).sort((a, b) => a.start - b.start).slice(0, 3)
    implicitWidth: 292
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 8
        WidgetText {
            font.pixelSize: Appearance.font.pixelSize.large
            text: Qt.locale().toString(root.today, "MMMM yyyy")
        }
        Grid {
            columns: 7
            Repeater {
                model: 7
                delegate: WidgetText {
                    required property int index
                    width: 37
                    height: 24
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat).slice(0, 2)
                }
            }
            Repeater {
                model: root.days
                delegate: Item {
                    id: day
                    required property date modelData
                    readonly property bool isToday: CalendarEvents.dayKey(day.modelData) === root.todayKey
                    width: 37
                    height: 32
                    Rectangle {
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        visible: day.isToday
                        color: Appearance.colors.colPrimary
                    }
                    WidgetText {
                        anchors.centerIn: parent
                        opacity: day.modelData.getMonth() === root.today.getMonth() ? 1 : 0.4
                        color: day.isToday ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0
                        text: day.modelData.getDate()
                    }
                    Rectangle {
                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            bottom: parent.bottom
                            bottomMargin: 3
                        }
                        width: 4
                        height: 4
                        radius: 2
                        visible: CalendarEvents.on(day.modelData).length > 0
                        color: day.isToday ? Appearance.colors.colOnPrimary : Appearance.colors.colPrimary
                    }
                }
            }
        }
        Repeater {
            model: root.next
            delegate: RowLayout {
                id: event
                required property var modelData
                Layout.fillWidth: true
                spacing: 8
                WidgetText {
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colPrimary
                    text: Qt.locale().toString(new Date(event.modelData.start), "d MMM")
                }
                WidgetText {
                    Layout.fillWidth: true
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    text: event.modelData.title
                }
            }
        }
    }
}
