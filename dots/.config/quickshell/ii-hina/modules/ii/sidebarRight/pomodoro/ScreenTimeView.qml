pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

ColumnLayout {
    id: root
    spacing: 8

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        visible: Config.options.screenTime.enable
        font.pixelSize: Appearance.font.pixelSize.larger
        color: Appearance.colors.colOnLayer1
        text: FocusStats.duration(Math.floor(ScreenTime.todaySeconds / 60))
    }
    StyledText {
        Layout.fillWidth: true
        Layout.fillHeight: ScreenTime.today.length === 0
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.Wrap
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
        text: !Config.options.screenTime.enable ? Translation.tr("Counts how long you use each app.\nIt stays on this computer and is kept for 30 days.")
            : ScreenTime.today.length === 0 ? Translation.tr("Nothing counted yet today") : Translation.tr("Today")
    }
    RippleButtonWithIcon {
        Layout.alignment: Qt.AlignHCenter
        Layout.bottomMargin: 20
        visible: !Config.options.screenTime.enable
        materialIcon: "hourglass_top"
        mainText: Translation.tr("Turn on screen time")
        onClicked: Config.options.screenTime.enable = true
    }
    StyledListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: Config.options.screenTime.enable && ScreenTime.today.length > 0
        clip: true
        spacing: 6
        model: ScreenTime.today.slice(0, 12)
        delegate: RowLayout {
            id: app
            required property var modelData
            width: ListView.view.width
            spacing: 8
            IconImage {
                implicitSize: 24
                source: Quickshell.iconPath(AppSearch.guessIcon(app.modelData.id), "image-missing")
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3
                RowLayout {
                    Layout.fillWidth: true
                    StyledText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer1
                        text: DesktopEntries.heuristicLookup(app.modelData.id)?.name ?? app.modelData.id
                    }
                    StyledText {
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colSubtext
                        text: FocusStats.duration(Math.floor(app.modelData.seconds / 60))
                    }
                }
                Rectangle {
                    Layout.preferredWidth: Math.max(4, parent.width * app.modelData.seconds / ScreenTime.today[0].seconds)
                    implicitHeight: 4
                    radius: 2
                    color: Appearance.colors.colPrimary
                }
            }
        }
    }
}
