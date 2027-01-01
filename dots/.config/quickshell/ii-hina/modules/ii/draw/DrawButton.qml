import qs.modules.common
import qs.modules.common.widgets
import QtQuick

RippleButton {
    id: root
    property string symbol
    property string hint
    implicitWidth: 38
    implicitHeight: 38
    buttonRadius: Appearance.rounding.full
    opacity: enabled ? 1 : 0.4
    contentItem: MaterialSymbol {
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.symbol
        iconSize: Appearance.font.pixelSize.huge
        color: root.toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0
    }
    StyledToolTip {
        text: root.hint
    }
}
