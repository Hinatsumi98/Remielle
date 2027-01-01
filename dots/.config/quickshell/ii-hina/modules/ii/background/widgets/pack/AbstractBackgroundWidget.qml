import QtQuick
import QtQuick.Window
import Quickshell
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets.widgetCanvas
import qs.modules.ii.background.widgets.pack.lib

/**
 * What every widget of the pack is built on: its place, size and when it's shown.
 * The widgets come from ii-p3drovfx, whose own base does much more; this keeps the names they use.
 */
AbstractWidget {
    id: root
    property string configEntryName: ""
    property string widgetId: root.configEntryName
    property bool isPreview: false
    property string styleOverride: ""

    // What arranging the desktop needs, see lib/DesktopEdit.qml
    readonly property string editKey: `pack:${root.widgetId}`
    readonly property string editName: PackCatalog.byId[PackConfig.kind(root.widgetId)]?.name ?? ""
    readonly property string editScreen: root.QsWindow.window?.screen?.name ?? ""
    property real liveZoom: 0
    Component.onCompleted: if (!root.isPreview) DesktopEdit.register(root)
    Component.onDestruction: if (!root.isPreview) DesktopEdit.unregister(root)
    function followConfig() {
        root.liveZoom = 0;
        root.targetX = Qt.binding(() => root.placeX(root.configEntry.x));
        root.targetY = Qt.binding(() => root.placeY(root.configEntry.y));
        root.x = Qt.binding(() => root.targetX);
        root.y = Qt.binding(() => root.targetY);
    }
    function placeX(x) {
        return root.isPreview ? 0 : Math.max(0, Math.min(x, root.screenWidth - root.width * root.zoom));
    }
    function placeY(y) {
        return root.isPreview ? 0 : Math.max(0, Math.min(y, root.screenHeight - root.height * root.zoom));
    }

    property var widgetInstance: root.isPreview ? null : ({ id: root.widgetId, widgetId: root.widgetId })
    readonly property string monitorName: ""
    readonly property var configEntry: PackConfig.place(root.widgetId)
    readonly property bool editModeActive: DesktopEdit.active && !root.isPreview
    readonly property bool interactionLocked: Config.options.background.widgetsLocked

    // Nothing moves while it can't be seen
    property bool paused: false
    readonly property bool live: !root.paused && root.visible && root.opacity > 0

    readonly property string lockBehavior: PackConfig.onLockScreen(root.widgetId) ? "keep" : "hide"
    property bool visibleWhenLocked: root.lockBehavior === "keep"
    readonly property bool lockLookHere: GlobalStates.screenLocked
    readonly property bool lockLayoutActive: root.lockLookHere
    readonly property bool forceCenter: false
    readonly property real lockOpacity: root.lockLookHere && !root.visibleWhenLocked ? 0 : 1

    // Given by theirs; the pack places everything in screen pixels
    property int screenWidth: Screen.width
    property int screenHeight: Screen.height
    property int scaledScreenWidth: Screen.width
    property int scaledScreenHeight: Screen.height
    property real wallpaperScale: 1
    property bool wallpaperSafetyTriggered: false
    property string placementStrategy: "free"
    property bool needsColText: false
    property real resizeMaxScale: 2.5

    readonly property real zoom: root.isPreview ? 1 : root.liveZoom || root.configEntry.scale
    readonly property real renderScale: Math.max(1, Math.min(3, root.zoom))
    readonly property bool _resizeActive: false
    readonly property bool selected: false
    property bool isDragging: false

    property color dominantColor: Appearance.colors.colPrimary
    readonly property bool darkBehind: Appearance.m3colors.darkmode
    property color colText: PackColorUtils.colorWithLightness(Appearance.colors.colPrimary, root.darkBehind ? 0.85 : 0.15)
    property color colTextSecondary: PackColorUtils.colorWithLightness(Appearance.colors.colSecondary, root.darkBehind ? 0.85 : 0.15)
    property color colTextTertiary: PackColorUtils.colorWithLightness(Appearance.colors.colTertiary, root.darkBehind ? 0.85 : 0.15)
    readonly property string wallpaperPath: {
        const path = Config.options.background.wallpaperPath;
        return /\.(mp4|webm|mkv|avi|mov)$/.test(path) ? Config.options.background.thumbnailPath : path;
    }
    readonly property string instanceImagePath: root.isPreview ? "" : root.configEntry.image ?? PackConfig.widgets[root.configEntryName]?.imagePath ?? ""

    property real targetX: root.placeX(root.configEntry.x)
    property real targetY: root.placeY(root.configEntry.y)
    x: root.targetX
    y: root.targetY
    visible: root.opacity > 0
    opacity: root.lockOpacity
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(root)
    }
    transformOrigin: Item.TopLeft
    scale: root.zoom

    draggable: !root.isPreview && !root.interactionLocked
    hoverEnabled: true
    drag.threshold: 6
    onPositionChanged: if (root.drag.active) root.isDragging = true
    onReleased: {
        if (!root.isDragging) return;
        root.isDragging = false;
        const step = Config.options.background.widgetsSnap ? 20 : 1;
        PackConfig.move(root.widgetId, Math.round(root.x / step) * step, Math.round(root.y / step) * step);
        root.followConfig();
    }
    onCanceled: {
        root.isDragging = false;
        root.followConfig();
    }
}
