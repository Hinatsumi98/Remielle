import QtQuick
import qs.modules.common

/**
 * The little of ii-p3drovfx's tile base that its Neural tiles need on the desktop.
 */
Item {
    id: root
    property var buttonData: null
    readonly property bool editMode: false
    readonly property bool isUnused: false
    readonly property var panel: null
    readonly property int pageIndex: 0
    readonly property real cellSpacing: 12
    readonly property bool shownOnScreen: root.visible
    property string tooltipText: ""
    property color surfaceColor: "transparent"
    property real surfaceRadius: Math.min(root.width / 2, root.height / 2, Appearance.rounding.large)
    property bool clipContent: false
    readonly property alias surface: surface
    default property alias content: surface.data

    Rectangle {
        id: surface
        anchors.fill: parent
        radius: root.surfaceRadius
        color: root.surfaceColor
        clip: root.clipContent
    }
}
