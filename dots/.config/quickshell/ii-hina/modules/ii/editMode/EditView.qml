pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack.lib

/**
 * What covers the desktop while arranging it: frames, guides, the toolbar and the panel.
 */
FocusScope {
    id: root
    property bool drawer: true
    property string page: "widgets"
    property real lineX: -1
    property real lineY: -1
    property var carriedInfo: null
    readonly property var one: DesktopEdit.chosen.length === 1 ? DesktopEdit.chosen[0] : null

    // A free spot, going through the screen in steps
    function spot() {
        const boxes = DesktopEdit.here.map(item => DesktopEdit.box(item));
        const right = root.width - (root.drawer ? panel.width + 40 : 20) - 260;
        for (let y = 70; y < root.height - 300; y += 40)
            for (let x = 40; x < right; x += 40)
                if (!boxes.some(box => x < box.x + box.w + 20 && x + 260 > box.x - 20 && y < box.y + box.h + 20 && y + 260 > box.y - 20)) return Qt.point(x, y);
        return Qt.point(60 + Math.random() * Math.max(0, right - 60), 80 + Math.random() * Math.max(0, root.height - 400));
    }
    function add(info, at) {
        if (!info.own) DesktopEdit.add(info.id, at.x, at.y);
        else if (DesktopEdit.ownConfig(info.id).enable) DesktopEdit.turnOwn(info.id, false);
        else DesktopEdit.turnOwn(info.id, true, at.x, at.y);
    }
    function options() {
        root.page = "options";
        root.drawer = true;
    }

    Keys.onPressed: event => {
        const ctrl = event.modifiers & Qt.ControlModifier, far = event.modifiers & Qt.ShiftModifier ? 10 : 1;
        const moves = { [Qt.Key_Left]: [-far, 0], [Qt.Key_Right]: [far, 0], [Qt.Key_Up]: [0, -far], [Qt.Key_Down]: [0, far] };
        event.accepted = true;
        if (event.key === Qt.Key_Escape) {
            if (DesktopEdit.selected.length > 0) DesktopEdit.selected = [];
            else DesktopEdit.active = false;
        } else if (moves[event.key]) DesktopEdit.nudge(...moves[event.key]);
        else if (event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) DesktopEdit.remove(DesktopEdit.selected);
        else if (ctrl && event.key === Qt.Key_Z) event.modifiers & Qt.ShiftModifier ? DesktopEdit.redo() : DesktopEdit.undo();
        else if (ctrl && event.key === Qt.Key_Y) DesktopEdit.redo();
        else if (ctrl && event.key === Qt.Key_D) DesktopEdit.duplicate();
        else if (ctrl && event.key === Qt.Key_A) DesktopEdit.selected = DesktopEdit.here.map(item => item.editKey);
        else event.accepted = false;
    }

    // Select with a box, or nothing with a click
    MouseArea {
        id: ground
        property point from
        property bool boxing: false
        readonly property real startX: Math.min(ground.from.x, ground.mouseX)
        readonly property real startY: Math.min(ground.from.y, ground.mouseY)
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: mouse => {
            root.forceActiveFocus();
            ground.from = Qt.point(mouse.x, mouse.y);
            ground.boxing = mouse.button === Qt.LeftButton;
            if (!(mouse.modifiers & Qt.ShiftModifier)) DesktopEdit.selected = [];
            if (mouse.button === Qt.RightButton) {
                root.page = "widgets";
                root.drawer = true;
            }
        }
        onReleased: {
            if (ground.boxing && band.width > 6 && band.height > 6) {
                const inside = DesktopEdit.here.filter(item => {
                    const box = DesktopEdit.box(item);
                    return box.x < band.x + band.width && box.x + box.w > band.x && box.y < band.y + band.height && box.y + box.h > band.y;
                }).map(item => item.editKey);
                DesktopEdit.selected = [...DesktopEdit.selected, ...inside.filter(key => !DesktopEdit.selected.includes(key))];
            }
            ground.boxing = false;
        }
        onCanceled: ground.boxing = false
    }

    Repeater {
        model: ScriptModel {
            values: DesktopEdit.here
        }
        delegate: EditFrame {
            required property var modelData
            widget: modelData
            view: root
            onOptionsWanted: root.options()
            onGuides: (x, y) => {
                root.lineX = x;
                root.lineY = y;
            }
        }
    }

    Rectangle {
        id: band
        visible: ground.boxing && ground.pressed
        x: ground.startX
        y: ground.startY
        width: Math.abs(ground.mouseX - ground.from.x)
        height: Math.abs(ground.mouseY - ground.from.y)
        radius: 4
        color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.15)
        border.width: 1
        border.color: Appearance.colors.colPrimary
    }
    Rectangle {
        visible: root.lineX >= 0
        x: root.lineX
        width: 1
        height: root.height
        color: Appearance.colors.colTertiary
    }
    Rectangle {
        visible: root.lineY >= 0
        y: root.lineY
        width: root.width
        height: 1
        color: Appearance.colors.colTertiary
    }

    // ---- The toolbar ----
    Toolbar {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: root.drawer ? -(panel.width + 20) / 2 : 0
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24 + (Config.options.bar.bottom && !Config.options.bar.vertical ? Appearance.sizes.barHeight : 0)
        Behavior on anchors.horizontalCenterOffset {
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
        }

        EditButton {
            text: "add"
            about: Translation.tr("Add widgets")
            toggled: root.drawer && root.page === "widgets"
            onClicked: {
                root.drawer = !(root.drawer && root.page === "widgets");
                root.page = "widgets";
            }
        }
        EditButton {
            text: "palette"
            about: Translation.tr("How they look")
            toggled: root.drawer && root.page === "look"
            onClicked: {
                root.drawer = !(root.drawer && root.page === "look");
                root.page = "look";
            }
        }
        EditButton {
            text: "grid_on"
            about: Translation.tr("Line them up on a grid")
            toggled: Config.options.background.widgetsSnap
            onClicked: Config.options.background.widgetsSnap = !Config.options.background.widgetsSnap
        }
        EditButton {
            text: "undo"
            about: Translation.tr("Undo (Ctrl+Z)")
            enabled: DesktopEdit.past.length > 0
            onClicked: DesktopEdit.undo()
        }
        EditButton {
            text: "redo"
            about: Translation.tr("Redo (Ctrl+Y)")
            enabled: DesktopEdit.future.length > 0
            onClicked: DesktopEdit.redo()
        }

        RowLayout {
            visible: DesktopEdit.chosen.length > 0
            spacing: 4
            Rectangle {
                implicitWidth: 1
                implicitHeight: 24
                color: Appearance.glass.border
            }
            EditButton {
                visible: root.one !== null
                text: "tune"
                about: Translation.tr("Options")
                toggled: root.drawer && root.page === "options"
                onClicked: root.options()
            }
            EditButton {
                visible: root.one !== null
                text: "remove"
                about: Translation.tr("Smaller")
                onClicked: DesktopEdit.resize(root.one, Math.round(root.one.zoom * 100) - 10)
            }
            StyledText {
                visible: root.one !== null
                Layout.preferredWidth: 46
                horizontalAlignment: Text.AlignHCenter
                text: `${Math.round((root.one?.zoom ?? 1) * 100)}%`
                color: Appearance.colors.colOnLayer0
            }
            EditButton {
                visible: root.one !== null
                text: "add"
                about: Translation.tr("Bigger")
                onClicked: DesktopEdit.resize(root.one, Math.round(root.one.zoom * 100) + 10)
            }
            Repeater {
                model: [
                    ["left", "align_horizontal_left", Translation.tr("Left")], ["center", "align_horizontal_center", Translation.tr("Middle, sideways")],
                    ["right", "align_horizontal_right", Translation.tr("Right")], ["top", "align_vertical_top", Translation.tr("Top")],
                    ["middle", "align_vertical_center", Translation.tr("Middle, up and down")], ["bottom", "align_vertical_bottom", Translation.tr("Bottom")]
                ]
                delegate: EditButton {
                    required property var modelData
                    text: modelData[1]
                    about: modelData[2]
                    onClicked: DesktopEdit.align(modelData[0], root.width, root.height)
                }
            }
            EditButton {
                visible: DesktopEdit.chosen.length > 2
                text: "horizontal_distribute"
                about: Translation.tr("The same space between them")
                onClicked: DesktopEdit.spread()
            }
            EditButton {
                visible: DesktopEdit.chosen.some(item => !DesktopEdit.isOwn(item.editKey))
                text: "content_copy"
                about: Translation.tr("One more of it (Ctrl+D)")
                onClicked: DesktopEdit.duplicate()
            }
            EditButton {
                text: "delete"
                about: Translation.tr("Remove (Delete)")
                onClicked: DesktopEdit.remove(DesktopEdit.selected)
            }
        }

        Rectangle {
            implicitWidth: 1
            implicitHeight: 24
            color: Appearance.glass.border
        }
        ToolbarButton {
            implicitWidth: done.implicitWidth + 32
            colBackground: Appearance.colors.colPrimary
            colBackgroundHover: Appearance.colors.colPrimaryHover
            colRipple: Appearance.colors.colPrimaryActive
            onClicked: DesktopEdit.active = false
            contentItem: StyledText {
                id: done
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: Translation.tr("Done")
                color: Appearance.colors.colOnPrimary
            }
        }
    }

    // ---- The panel ----
    Loader {
        id: panel
        width: Math.min(420, root.width * 0.4)
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
            margins: 20
            bottomMargin: 20 + (Config.options.bar.bottom && !Config.options.bar.vertical ? Appearance.sizes.barHeight : 0)
            topMargin: 20 + (!Config.options.bar.bottom && !Config.options.bar.vertical ? Appearance.sizes.barHeight : 0)
            rightMargin: root.drawer ? 20 : -panel.width - 20
        }
        Behavior on anchors.rightMargin {
            animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
        }
        active: root.drawer || panel.x < root.width
        sourceComponent: EditDrawer {
            view: root
            page: root.page
            onPageChanged: root.page = page
            onClose: root.drawer = false
            onPicked: info => root.add(info, root.spot())
            onCarried: (info, x, y) => {
                root.carriedInfo = info;
                carried.x = x - carried.width / 2;
                carried.y = y - carried.height / 2;
            }
            onDropCanceled: root.carriedInfo = null
            onDropped: (info, x, y) => {
                root.carriedInfo = null;
                if (x < panel.x) root.add(info, Qt.point(Math.max(0, x - 120), Math.max(0, y - 60)));
            }
        }
    }

    Rectangle { // What's being dragged out of the list
        id: carried
        visible: root.carriedInfo !== null
        implicitWidth: row.implicitWidth + 28
        implicitHeight: 48
        radius: 24
        color: Appearance.colors.colPrimary
        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 8
            MaterialSymbol {
                text: root.carriedInfo?.icon ?? ""
                iconSize: 22
                color: Appearance.colors.colOnPrimary
            }
            StyledText {
                text: root.carriedInfo?.name ?? ""
                color: Appearance.colors.colOnPrimary
            }
        }
    }
}
