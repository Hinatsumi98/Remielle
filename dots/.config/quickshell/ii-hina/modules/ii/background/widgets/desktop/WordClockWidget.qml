import QtQuick
import qs.services
import qs.modules.common
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

/**
 * The time written out. From ii-p3drovfx's word clock (GPL-3.0), see CREDITS.md.
 */
DesktopWidget {
    id: root
    configEntryName: "wordclock"
    readonly property int hour: DateTime.clock.hours % 12 || 12
    readonly property int minute: DateTime.clock.minutes
    readonly property var words: {
        const names = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen",
            "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty", "thirty", "forty", "fifty"];
        if (root.minute === 0) return [names[root.hour], "o'clock"];
        if (root.minute < 10) return [names[root.hour], "oh", names[root.minute]];
        if (root.minute < 20) return [names[root.hour], names[root.minute]];
        return [names[root.hour], names[18 + Math.floor(root.minute / 10)], ...(root.minute % 10 > 0 ? [names[root.minute % 10]] : [])];
    }
    implicitWidth: 240
    implicitHeight: 200

    Column {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 6
        Repeater {
            model: root.words
            delegate: WidgetText {
                required property string modelData
                required property int index
                font.pixelSize: 42
                font.family: Appearance.font.family.title
                lineHeight: 0.9
                color: index === 0 ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer0
                text: modelData
            }
        }
    }
}
