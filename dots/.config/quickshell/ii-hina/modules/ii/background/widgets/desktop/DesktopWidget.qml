import QtQuick
import QtQuick.Window
import qs.modules.common
import qs.modules.ii.background.widgets

/**
 * A desktop widget on a glass card.
 */
AbstractBackgroundWidget {
    id: root
    default property alias content: inner.data
    property alias card: background
    property int padding: 16
    screenWidth: Screen.width
    screenHeight: Screen.height
    scaledScreenWidth: Screen.width
    scaledScreenHeight: Screen.height
    wallpaperScale: 1

    Rectangle {
        id: background
        anchors.fill: parent
        radius: Appearance.rounding.large
        color: Appearance.glass.panel
        border.width: 1
        border.color: Appearance.glass.border
    }
    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
