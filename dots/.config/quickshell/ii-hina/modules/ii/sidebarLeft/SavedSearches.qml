pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

/**
 * One-click chips for searches saved with SaveSearchButton.
 * The service has to provide applySearchState(state).
 */
Flow {
    id: root
    required property var service
    readonly property var searches: ArtLibrary.savedSearches.filter(item => item.provider === root.service.providerName)

    visible: root.searches.length > 0
    spacing: 6

    Repeater {
        model: root.searches
        delegate: RippleButton {
            id: chip
            required property var modelData
            implicitWidth: Math.min(chipRow.implicitWidth + 16, root.width)
            implicitHeight: 26
            padding: 0
            leftPadding: 8
            rightPadding: 8
            buttonRadius: Appearance.rounding.full
            colBackground: Appearance.colors.colLayer2
            colBackgroundHover: Appearance.colors.colLayer2Hover
            colRipple: Appearance.colors.colLayer2Active
            onClicked: root.service.applySearchState(chip.modelData.state)

            contentItem: RowLayout {
                id: chipRow
                spacing: 4

                MaterialSymbol {
                    text: "bookmark"
                    fill: 1
                    iconSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colPrimary
                }
                StyledText {
                    Layout.fillWidth: true
                    text: chip.modelData.name
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.smallest
                    color: Appearance.colors.colOnLayer2
                }
                MaterialSymbol {
                    text: "close"
                    iconSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ArtLibrary.removeSearch(chip.modelData)
                    }
                }
            }
        }
    }
}
