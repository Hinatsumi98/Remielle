pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.modules.common
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "screentime"
    readonly property var apps: ScreenTime.today.slice(0, 4)
    implicitWidth: 270
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            WidgetText {
                Layout.fillWidth: true
                font.pixelSize: Appearance.font.pixelSize.large
                text: Translation.tr("Today")
            }
            WidgetText {
                font.pixelSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colPrimary
                text: FocusStats.duration(Math.round(ScreenTime.todaySeconds / 60))
            }
        }
        Repeater {
            model: root.apps
            delegate: RowLayout {
                id: row
                required property var modelData
                Layout.fillWidth: true
                spacing: 10
                IconImage {
                    implicitSize: 24
                    source: Quickshell.iconPath(AppSearch.guessIcon(row.modelData.id), "image-missing")
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 6
                    radius: 3
                    color: Appearance.colors.colSecondaryContainer
                    Rectangle {
                        width: parent.width * row.modelData.seconds / root.apps[0].seconds
                        height: parent.height
                        radius: 3
                        color: Appearance.colors.colPrimary
                    }
                }
                WidgetText {
                    Layout.preferredWidth: 70
                    horizontalAlignment: Text.AlignRight
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    text: FocusStats.duration(Math.round(row.modelData.seconds / 60))
                }
            }
        }
        WidgetText {
            Layout.fillWidth: true
            visible: text !== ""
            wrapMode: Text.Wrap
            color: Appearance.colors.colSubtext
            text: !Config.options.screenTime.enable ? Translation.tr("Turn on \"Count time per app\" in Settings → Interface") : root.apps.length === 0 ? Translation.tr("Nothing counted yet") : ""
        }
    }
}
