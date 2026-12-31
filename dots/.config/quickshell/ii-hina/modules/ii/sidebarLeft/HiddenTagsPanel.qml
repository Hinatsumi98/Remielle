pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

/**
 * Tags whose images are never shown. Filtering happens after the results load,
 * so these don't count towards Danbooru's search tag limit.
 */
Rectangle {
    id: root
    implicitHeight: column.implicitHeight + 16
    radius: Appearance.rounding.small
    color: Appearance.colors.colLayer1

    ColumnLayout {
        id: column
        anchors {
            fill: parent
            margins: 8
        }
        spacing: 6

        StyledText {
            Layout.fillWidth: true
            text: Translation.tr("Hidden tags")
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnLayer1
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: input.implicitHeight + 10

            Rectangle {
                anchors.fill: parent
                radius: Appearance.rounding.small
                color: Appearance.colors.colLayer2
            }
            StyledText {
                anchors.fill: input
                visible: input.text.length === 0
                verticalAlignment: Text.AlignVCenter
                text: Translation.tr("Tag to hide, then Enter")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
            StyledTextInput {
                id: input
                anchors {
                    fill: parent
                    leftMargin: 8
                    rightMargin: 8
                }
                clip: true
                verticalAlignment: TextInput.AlignVCenter
                color: Appearance.colors.colOnLayer2
                font.pixelSize: Appearance.font.pixelSize.smaller
                onAccepted: {
                    ArtLibrary.hideTags(input.text);
                    input.text = "";
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            visible: ArtLibrary.hiddenTags.length > 0
            spacing: 6

            Repeater {
                model: ArtLibrary.hiddenTags
                delegate: RippleButton {
                    id: chip
                    required property string modelData
                    implicitWidth: chipRow.implicitWidth + 16
                    implicitHeight: 24
                    padding: 0
                    leftPadding: 8
                    rightPadding: 8
                    buttonRadius: Appearance.rounding.full
                    colBackground: Appearance.colors.colSecondaryContainer
                    colBackgroundHover: Appearance.colors.colSecondaryContainerHover
                    colRipple: Appearance.colors.colSecondaryContainerActive
                    onClicked: ArtLibrary.unhideTag(chip.modelData)

                    contentItem: RowLayout {
                        id: chipRow
                        spacing: 4
                        StyledText {
                            text: chip.modelData
                            font.pixelSize: Appearance.font.pixelSize.smallest
                            color: Appearance.colors.colOnSecondaryContainer
                        }
                        MaterialSymbol {
                            text: "close"
                            iconSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnSecondaryContainer
                        }
                    }
                }
            }
        }
    }
}
