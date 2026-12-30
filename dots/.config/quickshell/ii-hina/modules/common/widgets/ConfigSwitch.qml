import qs.modules.common.widgets
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

RippleButton {
    id: root
    property string buttonIcon
    property alias iconSize: iconWidget.iconSize

    Layout.fillWidth: true
    implicitHeight: Math.max(46, contentItem.implicitHeight + 20)
    implicitWidth: contentItem.implicitWidth + 24
    leftPadding: 12
    rightPadding: 10
    topPadding: 8
    bottomPadding: 8
    buttonRadius: Appearance.rounding.normal - 1
    toggled: checked

    backgroundGradient: Gradient {
        GradientStop {
            position: 0.0
            color: root.checked
                ? ColorUtils.mix(root.hovered ? Appearance.glass.settingsTileSelectedHover : Appearance.glass.settingsTileSelected, Appearance.m3colors.m3onSurface, 0.96)
                : ColorUtils.mix(root.hovered ? Appearance.glass.settingsTileHover : Appearance.glass.settingsTile, Appearance.m3colors.m3onSurface, 0.96)
        }
        GradientStop {
            position: 0.56
            color: root.checked
                ? (root.hovered ? Appearance.glass.settingsTileSelectedHover : Appearance.glass.settingsTileSelected)
                : (root.hovered ? Appearance.glass.settingsTileHover : Appearance.glass.settingsTile)
        }
        GradientStop {
            position: 1.0
            color: root.checked
                ? ColorUtils.applyAlpha(root.hovered ? Appearance.glass.settingsTileSelectedHover : Appearance.glass.settingsTileSelected, 0.86)
                : ColorUtils.applyAlpha(root.hovered ? Appearance.glass.settingsTileHover : Appearance.glass.settingsTile, 0.86)
        }
    }
    colBorder: root.checked ? Appearance.glass.settingsBorderStrong : Appearance.glass.settingsBorderSoft
    colBorderHover: root.checked ? Appearance.colors.colPrimary : Appearance.glass.settingsBorder
    colBorderWidth: 1
    colRipple: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.18)
    colRippleToggled: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.24)

    onClicked: checked = !checked

    contentItem: RowLayout {
        spacing: 10

        OptionalMaterialSymbol {
            id: iconWidget
            icon: root.buttonIcon
            opacity: root.enabled ? 1 : 0.4
            iconSize: Appearance.font.pixelSize.larger
            color: root.checked ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
            fill: root.checked ? 1 : 0
        }

        StyledText {
            id: labelWidget
            Layout.fillWidth: true
            text: root.text
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: root.checked ? Font.Medium : Font.Normal
            color: root.checked ? Appearance.colors.colOnLayer0 : Appearance.colors.colOnLayer1
            elide: Text.ElideRight
            opacity: root.enabled ? 1 : 0.4
        }

        StyledSwitch {
            id: switchWidget
            down: root.down
            Layout.fillWidth: false
            checked: root.checked
            onClicked: root.clicked()
        }
    }
}
