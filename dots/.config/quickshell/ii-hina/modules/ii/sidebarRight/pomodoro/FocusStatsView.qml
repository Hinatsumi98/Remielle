pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    readonly property int highest: Math.max(1, ...FocusStats.week.map(day => day.minutes))

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        anchors.topMargin: 0
        spacing: 8

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            font.pixelSize: Appearance.font.pixelSize.larger
            color: Appearance.colors.colOnLayer1
            text: FocusStats.duration(FocusStats.today.minutes)
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
            text: Translation.tr("Today: %1 sessions • Last 7 days: %2").arg(FocusStats.today.sessions).arg(FocusStats.duration(FocusStats.weekMinutes))
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            Repeater {
                model: FocusStats.week
                delegate: ColumnLayout {
                    id: day
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Rectangle {
                            anchors {
                                bottom: parent.bottom
                                horizontalCenter: parent.horizontalCenter
                            }
                            width: Math.min(24, parent.width)
                            height: Math.max(4, parent.height * day.modelData.minutes / root.highest)
                            radius: Appearance.rounding.verysmall
                            color: day.index === 6 ? Appearance.colors.colPrimary : Appearance.colors.colSecondaryContainer
                        }
                        MouseArea {
                            id: barMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            StyledToolTip {
                                extraVisibleCondition: false
                                alternativeVisibleCondition: barMouse.containsMouse
                                text: Translation.tr("%1: %2 sessions, %3").arg(Qt.locale().toString(day.modelData.date, "ddd d MMM")).arg(day.modelData.sessions).arg(FocusStats.duration(day.modelData.minutes))
                            }
                        }
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: day.index === 6 ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                        text: Qt.locale().toString(day.modelData.date, "ddd").slice(0, 2)
                    }
                }
            }
        }
    }
}
