import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

/**
 * Help, connection status, and feedback for the /api search-bar command.
 */
Rectangle {
    id: root

    readonly property bool connected: ApiKeys.danbooruConnected
    readonly property string accountText: root.connected
        ? Translation.tr("Danbooru: %1").arg(ApiKeys.danbooruLogin)
        : Translation.tr("Danbooru not connected")
    readonly property string tooltipText: root.connected
        ? Translation.tr("Connected. Type /api clear to disconnect.")
        : Translation.tr("Type /api in the search bar to connect a Danbooru account.")

    implicitHeight: contentColumn.implicitHeight + 10
    radius: Appearance.rounding.small
    color: Appearance.colors.colLayer1

    ColumnLayout {
        id: contentColumn
        anchors {
            fill: parent
            margins: 5
        }
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            ApiInputBoxIndicator {
                icon: root.connected ? "key" : "key_off"
                text: root.accountText
                tooltipText: root.tooltipText
            }

            Item { Layout.fillWidth: true }

            MaterialLoadingIndicator {
                visible: ApiKeys.busy
                loading: visible
                implicitSize: 18
                Layout.alignment: Qt.AlignVCenter
            }
        }

        StyledText {
            Layout.fillWidth: true
            text: ApiKeys.usage()
            wrapMode: Text.WordWrap
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colOnLayer1Inactive
        }

        StyledText {
            Layout.fillWidth: true
            visible: ApiKeys.message.length > 0
            text: ApiKeys.message
            wrapMode: Text.WordWrap
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: ApiKeys.messageOk ? Appearance.colors.colPrimary : Appearance.colors.colError
        }
    }
}
