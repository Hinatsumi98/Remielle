import QtQuick
import qs.modules.common
import qs.modules.common.widgets

RippleButton {
    id: root
    property string symbol
    property string hint: ""
    implicitWidth: 32
    implicitHeight: 32
    buttonRadius: Appearance.rounding.full
    opacity: enabled ? 1 : 0.4
    contentItem: MaterialSymbol {
        renderType: Text.QtRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.symbol
        iconSize: Appearance.font.pixelSize.larger
        color: Appearance.colors.colPrimary
    }
    StyledToolTip {
        extraVisibleCondition: root.hint !== ""
        text: root.hint
    }
}
