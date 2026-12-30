import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

Loader {
    id: root
    required property string icon
    property real iconSize: Appearance.font.pixelSize.larger
    property color color: Appearance.colors.colOnSecondaryContainer
    property real fill: 0
    Layout.alignment: Qt.AlignVCenter

    active: root.icon && root.icon.length > 0
    visible: active

    sourceComponent: Item {
        // Some glyphs are narrower than others. Reserve a square so labels line up.
        implicitWidth: Math.max(materialSymbol.implicitWidth, root.iconSize)
        implicitHeight: root.iconSize

        MaterialSymbol {
            id: materialSymbol
            anchors.centerIn: parent

            iconSize: root.iconSize
            color: root.color
            fill: root.fill
            text: root.icon
        }
    }
}
