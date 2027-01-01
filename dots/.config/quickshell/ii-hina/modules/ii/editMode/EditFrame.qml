import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack.lib

/**
 * The frame around one widget: drag it to move, drag its corner to resize.
 */
Item {
    id: root
    required property var widget
    required property Item view
    readonly property string key: root.widget?.editKey ?? ""
    readonly property bool selected: DesktopEdit.selected.includes(root.key)
    property bool resizing: false
    readonly property alias moving: mover.moving
    signal optionsWanted
    signal guides(real lineX, real lineY)

    x: root.widget?.targetX ?? 0
    y: root.widget?.targetY ?? 0
    width: (root.widget?.width ?? 0) * (root.widget?.zoom ?? 1)
    height: (root.widget?.height ?? 0) * (root.widget?.zoom ?? 1)
    visible: root.width > 0
    z: root.selected ? 1 : 0

    Rectangle {
        anchors.fill: parent
        anchors.margins: -4
        radius: Appearance.rounding.normal
        color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, root.selected ? 0.1 : mover.containsMouse ? 0.06 : 0)
        border.width: root.selected ? 2 : 1
        border.color: root.selected ? Appearance.colors.colPrimary : ColorUtils.applyAlpha(Appearance.colors.colPrimary, mover.containsMouse ? 0.9 : 0.45)
    }

    MouseArea {
        id: mover
        property bool moving: false
        property bool wasSelected: false
        property point from
        property var starts: []
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: mover.moving ? Qt.ClosedHandCursor : Qt.OpenHandCursor

        onPressed: mouse => {
            root.view.forceActiveFocus();
            mover.wasSelected = root.selected;
            const many = mouse.modifiers & Qt.ShiftModifier;
            if (!root.selected) DesktopEdit.selected = many ? [...DesktopEdit.selected, root.key] : [root.key];
            if (mouse.button === Qt.RightButton) {
                DesktopEdit.selected = [root.key];
                root.optionsWanted();
                return;
            }
            mover.from = mover.mapToItem(root.view, mouse.x, mouse.y);
            mover.starts = DesktopEdit.chosen.map(item => ({ item: item, x: item.targetX, y: item.targetY, w: item.width * item.zoom, h: item.height * item.zoom }));
        }
        onPositionChanged: mouse => {
            if (!(mouse.buttons & Qt.LeftButton) || mover.starts.length === 0) return;
            const at = mover.mapToItem(root.view, mouse.x, mouse.y);
            let dx = at.x - mover.from.x, dy = at.y - mover.from.y;
            if (!mover.moving) {
                if (Math.hypot(dx, dy) < 5) return;
                mover.moving = true;
            }
            const own = mover.starts.find(start => start.item === root.widget);
            if (!own) return;
            if (!(mouse.modifiers & Qt.ControlModifier)) {
                const snapped = DesktopEdit.snap(own.x + dx, own.y + dy, own.w, own.h, mover.starts.map(start => start.item.editKey), root.view.width, root.view.height);
                dx = snapped.x - own.x;
                dy = snapped.y - own.y;
                root.guides(snapped.lineX, snapped.lineY);
            } else root.guides(-1, -1);
            // Together, so that none of them leaves the screen
            dx = Math.max(-Math.min(...mover.starts.map(start => start.x)), Math.min(dx, root.view.width - Math.max(...mover.starts.map(start => start.x + start.w))));
            dy = Math.max(-Math.min(...mover.starts.map(start => start.y)), Math.min(dy, root.view.height - Math.max(...mover.starts.map(start => start.y + start.h))));
            for (const start of mover.starts) {
                start.item.animateXPos = start.item.animateYPos = false;
                start.item.targetX = start.x + dx;
                start.item.targetY = start.y + dy;
            }
        }
        onReleased: mouse => {
            root.guides(-1, -1);
            if (mover.moving) DesktopEdit.place(mover.starts.map(start => ({ key: start.item.editKey, x: start.item.targetX, y: start.item.targetY })));
            else if (mouse.button === Qt.LeftButton) {
                if (mouse.modifiers & Qt.ShiftModifier) {
                    if (mover.wasSelected) DesktopEdit.selected = DesktopEdit.selected.filter(key => key !== root.key);
                } else DesktopEdit.selected = [root.key];
            }
            mover.end();
        }
        onCanceled: {
            root.guides(-1, -1);
            DesktopEdit.follow();
            mover.end();
        }
        onDoubleClicked: root.optionsWanted()
        function end() {
            for (const start of mover.starts) if (start.item) start.item.animateXPos = start.item.animateYPos = true;
            mover.starts = [];
            mover.moving = false;
        }
    }

    Rectangle { // Resize
        id: grip
        visible: root.selected && DesktopEdit.selected.length === 1
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: root.width / 2 + 2
        anchors.verticalCenterOffset: root.height / 2 + 2
        implicitWidth: 22
        implicitHeight: 22
        radius: 11
        color: Appearance.colors.colPrimary
        border.width: 2
        border.color: Appearance.m3colors.m3surface
        MaterialSymbol {
            anchors.centerIn: parent
            rotation: 90
            text: "open_in_full"
            iconSize: 13
            color: Appearance.colors.colOnPrimary
        }
        MouseArea {
            id: sizer
            property real zoom: 1
            property real reach: 1
            anchors.fill: parent
            anchors.margins: -8
            cursorShape: Qt.SizeFDiagCursor
            preventStealing: true
            function distance(mouse) {
                const at = sizer.mapToItem(root.view, mouse.x, mouse.y);
                return Math.max(10, Math.hypot(at.x - root.x, at.y - root.y));
            }
            onPressed: mouse => {
                sizer.zoom = root.widget.zoom;
                sizer.reach = sizer.distance(mouse);
                root.resizing = true;
            }
            onPositionChanged: mouse => {
                const step = mouse.modifiers & Qt.ShiftModifier ? 100 : 20; // 1% or 5%
                const fits = Math.min((root.view.width - root.x) / root.widget.width, (root.view.height - root.y) / root.widget.height);
                const zoom = Math.round(sizer.zoom * sizer.distance(mouse) / sizer.reach * step) / step;
                root.widget.liveZoom = Math.max(0.5, Math.min(3, fits, zoom));
            }
            onReleased: {
                root.resizing = false;
                DesktopEdit.place([{ key: root.key, x: root.x, y: root.y, zoom: root.widget.zoom * 100 }]);
            }
            onCanceled: {
                root.resizing = false;
                DesktopEdit.follow();
            }
        }
    }

    Rectangle { // Name, or the size while resizing
        visible: mover.containsMouse || root.selected
        anchors.left: parent.left
        y: root.y > 34 ? -height - 8 : parent.height + 8
        implicitWidth: label.implicitWidth + 16
        implicitHeight: label.implicitHeight + 8
        radius: height / 2
        color: Appearance.colors.colPrimary
        StyledText {
            id: label
            anchors.centerIn: parent
            color: Appearance.colors.colOnPrimary
            font.pixelSize: Appearance.font.pixelSize.smaller
            text: root.resizing ? `${Math.round(root.widget.zoom * 100)}%` : root.widget?.editName ?? ""
        }
    }
}
