pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root
    configEntryName: "countdown"
    readonly property var items: Countdowns.upcoming.slice(0, 4)
    implicitWidth: 270
    implicitHeight: column.implicitHeight + 28

    Rectangle {
        anchors.fill: parent
        visible: root.items.length > 0
        radius: Appearance.rounding.large
        color: Appearance.glass.panel
        border.width: 1
        border.color: Appearance.glass.border

        ColumnLayout {
            id: column
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
                margins: 16
            }
            spacing: 6
            Repeater {
                model: root.items
                delegate: RowLayout {
                    id: row
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    StyledText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        color: Appearance.colors.colOnLayer0
                        font.pixelSize: row.index === 0 ? Appearance.font.pixelSize.large : Appearance.font.pixelSize.small
                        text: row.modelData.name
                    }
                    StyledText {
                        color: Appearance.colors.colPrimary
                        font.pixelSize: row.index === 0 ? Appearance.font.pixelSize.large : Appearance.font.pixelSize.small
                        text: Countdowns.label(row.modelData.days)
                    }
                }
            }
        }
    }
}
