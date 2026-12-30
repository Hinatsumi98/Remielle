import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

RippleButton {
    id: buttonWithIconRoot
    property string nerdIcon
    property string materialIcon
    property bool materialIconFill: true
    property string mainText: "Button text"
    property Component mainContentComponent: Component {
        StyledText {
            visible: text !== ""
            text: buttonWithIconRoot.mainText
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer0
        }
    }
    implicitHeight: 36
    horizontalPadding: 12
    buttonRadius: Appearance.rounding.full
    colBackground: Appearance.glass.settingsTile
    colBackgroundHover: Appearance.glass.settingsTileHover
    colRipple: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.18)
    colBorder: Appearance.glass.settingsBorderSoft
    colBorderHover: Appearance.glass.settingsBorder
    colBorderWidth: 1
    backgroundGradient: Gradient {
        GradientStop {
            position: 0.0
            color: ColorUtils.mix(buttonWithIconRoot.hovered ? buttonWithIconRoot.colBackgroundHover : buttonWithIconRoot.colBackground, Appearance.m3colors.m3onSurface, 0.96)
        }
        GradientStop {
            position: 1.0
            color: buttonWithIconRoot.hovered ? buttonWithIconRoot.colBackgroundHover : buttonWithIconRoot.colBackground
        }
    }

    contentItem: RowLayout {
        spacing: 8
        Item {
            Layout.fillWidth: false
            implicitWidth: Math.max(materialIconLoader.implicitWidth, nerdIconLoader.implicitWidth)
            Loader {
                id: materialIconLoader
                anchors.centerIn: parent
                active: !nerdIcon
                sourceComponent: MaterialSymbol {
                    text: buttonWithIconRoot.materialIcon
                    iconSize: Appearance.font.pixelSize.larger
                    color: Appearance.colors.colOnLayer0
                    fill: buttonWithIconRoot.materialIconFill ? 1 : 0
                }
            }
            Loader {
                id: nerdIconLoader
                anchors.centerIn: parent
                active: nerdIcon
                sourceComponent: StyledText {
                    text: buttonWithIconRoot.nerdIcon
                    font.pixelSize: Appearance.font.pixelSize.larger
                    font.family: Appearance.font.family.iconNerd
                    color: Appearance.colors.colOnLayer0
                }
            }
        }
        Loader {
            Layout.fillWidth: true
            sourceComponent: buttonWithIconRoot.mainContentComponent
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
