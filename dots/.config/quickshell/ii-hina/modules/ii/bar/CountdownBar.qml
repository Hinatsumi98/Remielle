import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * The next countdown.
 */
MouseArea {
    id: root
    readonly property var next: Countdowns.upcoming[0] ?? null
    implicitWidth: row.implicitWidth
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: true
    acceptedButtons: Qt.NoButton

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4
        MaterialSymbol {
            text: "event"
            iconSize: Appearance.font.pixelSize.large
            color: Appearance.colors.colOnLayer1
        }
        StyledText {
            Layout.maximumWidth: 130
            elide: Text.ElideRight
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer1
            text: root.next?.name ?? ""
        }
        StyledText {
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colPrimary
            text: root.next ? Countdowns.label(root.next.days) : ""
        }
    }

    StyledToolTip {
        extraVisibleCondition: false
        alternativeVisibleCondition: root.containsMouse
        text: Countdowns.upcoming.slice(0, 6).map(item => `${item.name}: ${Countdowns.label(item.days)}`).join("\n")
    }
}
