import qs.modules.common
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls.Material
import QtQuick.Controls

/**
 * Material 3 styled TextArea (ii-hina Moonlight glass style)
 */
TextArea {
    id: root
    Material.theme: Material.System
    Material.accent: Appearance.m3colors.m3primary
    Material.primary: Appearance.m3colors.m3primary
    Material.background: Appearance.glass.settingsInset
    Material.foreground: Appearance.m3colors.m3onSurface
    Material.containerStyle: Material.Filled
    renderType: Text.QtRendering

    selectedTextColor: Appearance.m3colors.m3onSecondaryContainer
    selectionColor: Appearance.colors.colSecondaryContainer
    placeholderTextColor: Appearance.m3colors.m3outline
    color: Appearance.colors.colOnLayer0
    padding: 12

    background: Rectangle {
        implicitHeight: 54
        radius: Appearance.rounding.normal - 1
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: ColorUtils.mix(Appearance.glass.settingsInset, Appearance.m3colors.m3onSurface, 0.96)
            }
            GradientStop {
                position: 1.0
                color: Appearance.glass.settingsInset
            }
        }
        border.width: root.focus ? 1.5 : 1
        border.color: root.focus
            ? Appearance.colors.colPrimary
            : root.hovered
                ? Appearance.glass.settingsBorder
                : Appearance.glass.settingsBorderSoft

        Behavior on border.color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }

    font {
        family: Appearance.font.family.main
        pixelSize: Appearance?.font.pixelSize.small ?? 15
        hintingPreference: Font.PreferFullHinting
        variableAxes: Appearance.font.variableAxes.main
    }
    wrapMode: TextEdit.Wrap
}
