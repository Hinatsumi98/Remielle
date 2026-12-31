pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property var device
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        MaterialSymbol {
            iconSize: Appearance.font.pixelSize.larger
            text: root.device.reachable ? "smartphone" : "phonelink_off"
            color: Appearance.colors.colOnSurfaceVariant
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: root.device.name
                color: Appearance.colors.colOnSurfaceVariant
            }
            StyledText {
                font.pixelSize: Appearance.font.pixelSize.smaller
                text: KdeConnect.batteryText(root.device)
                color: Appearance.colors.colSubtext
            }
        }
    }

    Flow {
        Layout.fillWidth: true
        visible: root.device.reachable
        spacing: 6

        DialogButton {
            buttonText: Translation.tr("Send files")
            onClicked: {
                KdeConnect.sendFiles(root.device);
                GlobalStates.sidebarRightOpen = false; // The file picker opens behind it otherwise
            }
        }
        DialogButton {
            buttonText: Translation.tr("Send clipboard")
            onClicked: KdeConnect.sendClipboard(root.device)
        }
        DialogButton {
            buttonText: Translation.tr("Ring")
            onClicked: KdeConnect.ring(root.device)
        }
    }

    Repeater {
        model: root.device.notifications
        delegate: Rectangle {
            id: note
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: noteRow.implicitHeight + 16
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer2

            RowLayout {
                id: noteRow
                anchors {
                    fill: parent
                    margins: 8
                }
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    StyledText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colSubtext
                        text: [note.modelData.app, note.modelData.title].filter(Boolean).join(" • ")
                    }
                    StyledText {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        elide: Text.ElideRight
                        maximumLineCount: 3
                        wrapMode: Text.Wrap
                        textFormat: Text.PlainText
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer2
                        text: note.modelData.text ?? ""
                    }
                }
                RippleButton {
                    visible: note.modelData.dismissable ?? false
                    implicitWidth: 28
                    implicitHeight: 28
                    buttonRadius: Appearance.rounding.full
                    onClicked: KdeConnect.dismiss(root.device, note.modelData)
                    contentItem: MaterialSymbol {
                        horizontalAlignment: Text.AlignHCenter
                        text: "close"
                        iconSize: Appearance.font.pixelSize.normal
                        color: Appearance.colors.colOnLayer2
                    }
                }
            }
        }
    }
}
