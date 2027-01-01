import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "text"
    card.visible: root.configEntry.card
    implicitWidth: Math.min(520, metrics.implicitWidth + 2) + 32
    implicitHeight: label.implicitHeight + 32

    WidgetText { // Only for its width without wrapping
        id: metrics
        visible: false
        font: label.font
        text: label.text
    }
    WidgetText {
        id: label
        width: parent.width
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        font.family: Appearance.font.family.title
        font.pixelSize: 30
        style: root.configEntry.card ? Text.Normal : Text.Outline
        styleColor: Appearance.m3colors.m3background
        color: root.configEntry.card ? Appearance.colors.colOnLayer0 : Appearance.colors.colPrimary
        text: root.configEntry.text
    }
}
