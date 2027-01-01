import QtQuick
import qs.modules.common
import qs.modules.common.widgets

StyledText {
    renderType: Text.QtRendering // Stays sharp when the widget is made bigger
    textFormat: Text.PlainText
    color: Appearance.colors.colOnLayer0
    elide: Text.ElideRight
}
