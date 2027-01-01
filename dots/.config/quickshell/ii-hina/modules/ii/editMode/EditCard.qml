pragma ComponentBehavior: Bound
import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack
import qs.modules.ii.background.widgets.pack.lib

/**
 * One widget in the list: click to add it, or drag it out onto the desktop.
 */
Rectangle {
    id: root
    required property var info // { id, name, icon, own? }
    required property Item view
    readonly property int count: root.info.own ? (DesktopEdit.ownConfig(root.info.id).enable ? 1 : 0) : PackConfig.kinds.filter(kind => kind === root.info.id).length
    signal picked
    signal carried(real x, real y)
    signal dropped(real x, real y)
    signal dropCanceled

    radius: Appearance.rounding.normal
    color: mouse.containsMouse ? Appearance.glass.settingsTileHover : Appearance.glass.settingsTile
    border.width: root.count > 0 ? 2 : 1
    border.color: root.count > 0 ? Appearance.colors.colPrimary : Appearance.glass.settingsBorderSoft

    Item {
        id: stage
        anchors {
            fill: parent
            margins: 10
            bottomMargin: 34
        }
        clip: true
        Loader {
            id: preview
            readonly property real wide: preview.item?.item?.width || 1
            readonly property real tall: preview.item?.item?.height || 1
            active: !root.info.own
            scale: Math.min(1, stage.width / preview.wide, stage.height / preview.tall)
            transformOrigin: Item.TopLeft
            x: (stage.width - preview.wide * preview.scale) / 2
            y: (stage.height - preview.tall * preview.scale) / 2
            sourceComponent: PackDelegate {
                asynchronous: true
                preview: true
                widgetId: root.info.id
            }
        }
        MaterialSymbol {
            visible: root.info.own === true || preview.item?.status !== Loader.Ready
            anchors.centerIn: parent
            text: root.info.icon
            iconSize: 44
            color: Appearance.colors.colPrimary
        }
    }
    StyledText {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 10
        }
        horizontalAlignment: Text.AlignHCenter
        text: root.count > 1 ? `${root.info.name} ×${root.count}` : root.info.name
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colOnLayer1
        elide: Text.ElideRight
    }

    MouseArea { // On top, so that the preview itself doesn't react
        id: mouse
        property point from
        property bool carrying: false
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: mouse.carrying
        cursorShape: mouse.carrying ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        onPressed: event => mouse.from = Qt.point(event.x, event.y)
        onPositionChanged: event => {
            if (!mouse.pressed) return;
            const dx = event.x - mouse.from.x;
            if (!mouse.carrying && dx < -12 && -dx > Math.abs(event.y - mouse.from.y)) mouse.carrying = true; // Up and down scrolls
            if (!mouse.carrying) return;
            const at = mouse.mapToItem(root.view, event.x, event.y);
            root.carried(at.x, at.y);
        }
        onReleased: event => {
            if (!mouse.carrying) return root.picked();
            mouse.carrying = false;
            const at = mouse.mapToItem(root.view, event.x, event.y);
            root.dropped(at.x, at.y);
        }
        onCanceled: {
            mouse.carrying = false;
            root.dropCanceled();
        }
    }
}
