import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    spacing: 6
    uniformCellSizes: true

    Repeater {
        model: Scenes.all
        delegate: RippleButton {
            id: sceneButton
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: 38
            buttonRadius: Appearance.rounding.normal
            toggled: Scenes.active === sceneButton.modelData.id
            colBackground: Appearance.colors.colLayer1
            colBackgroundHover: Appearance.colors.colLayer1Hover
            colRipple: Appearance.colors.colLayer1Active
            onClicked: Scenes.toggle(sceneButton.modelData.id)

            contentItem: Item {
                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    MaterialSymbol {
                        anchors.verticalCenter: parent.verticalCenter
                        text: sceneButton.modelData.icon
                        fill: sceneButton.toggled ? 1 : 0
                        iconSize: Appearance.font.pixelSize.larger
                        color: sceneButton.toggled ? Appearance.m3colors.m3onPrimary : Appearance.colors.colOnLayer1
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: sceneButton.modelData.name
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: sceneButton.toggled ? Appearance.m3colors.m3onPrimary : Appearance.colors.colOnLayer1
                    }
                }
            }
        }
    }
}
