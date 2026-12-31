import qs.modules.common
import qs.modules.common.widgets
import QtQuick

RippleButton {
    id: root
    required property string iconName
    property string tooltip: ""

    implicitWidth: 30
    implicitHeight: 30
    buttonRadius: Appearance.rounding.full
    colBackground: Appearance.colors.colLayer2
    colBackgroundHover: Appearance.colors.colLayer2Hover
    colRipple: Appearance.colors.colLayer2Active
    colBackgroundToggled: Appearance.colors.colSecondaryContainer
    colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
    colRippleToggled: Appearance.colors.colSecondaryContainerActive

    contentItem: MaterialSymbol {
        horizontalAlignment: Text.AlignHCenter
        iconSize: Appearance.font.pixelSize.normal
        color: root.toggled ? Appearance.colors.colOnSecondaryContainer
            : root.enabled ? Appearance.colors.colOnLayer2 : Appearance.colors.colOnLayer2Disabled
        text: root.iconName
    }

    StyledToolTip {
        extraVisibleCondition: root.tooltip.length > 0
        text: root.tooltip
    }
}
