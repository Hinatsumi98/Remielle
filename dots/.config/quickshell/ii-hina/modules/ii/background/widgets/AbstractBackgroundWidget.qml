import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets.widgetCanvas
import qs.modules.ii.background.widgets.pack.lib

AbstractWidget {
    id: root

    required property string configEntryName
    required property int screenWidth
    required property int screenHeight
    required property int scaledScreenWidth
    required property int scaledScreenHeight
    required property real wallpaperScale
    property bool visibleWhenLocked: false
    property var configEntry: Config.options.background.widgets[configEntryName]
    property string placementStrategy: configEntry.placementStrategy
    readonly property real zoom: root.liveZoom || (configEntry.zoom ?? 100) / 100
    property real targetX: placeX(configEntry.x)
    property real targetY: placeY(configEntry.y)
    property real placedX: targetX
    property real placedY: targetY
    x: placedX
    y: placedY

    // What arranging the desktop needs, see pack/lib/DesktopEdit.qml
    readonly property string editKey: `own:${root.configEntryName}`
    readonly property string editName: DesktopEdit.own.find(widget => widget.id === root.configEntryName)?.name ?? ""
    readonly property string editScreen: root.QsWindow.window?.screen?.name ?? ""
    property real liveZoom: 0
    Component.onCompleted: DesktopEdit.register(root)
    Component.onDestruction: DesktopEdit.unregister(root)
    function followConfig() {
        root.liveZoom = 0;
        if (root.placementStrategy !== "free") return root.refreshPlacementIfNeeded();
        root.targetX = Qt.binding(() => root.placeX(root.configEntry.x));
        root.targetY = Qt.binding(() => root.placeY(root.configEntry.y));
        root.x = Qt.binding(() => root.placedX);
        root.y = Qt.binding(() => root.placedY);
    }
    function placeX(x) {
        return Math.max(0, Math.min(x, root.scaledScreenWidth - root.width * root.zoom));
    }
    function placeY(y) {
        return Math.max(0, Math.min(y, root.scaledScreenHeight - root.height * root.zoom));
    }
    visible: opacity > 0
    opacity: (GlobalStates.screenLocked && !visibleWhenLocked) ? 0 : 1
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }
    transformOrigin: configEntry.zoom === undefined ? Item.Center : Item.TopLeft
    scale: zoom * ((draggable && containsPress) ? 1.05 : 1)
    Behavior on scale {
        animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
    }

    draggable: placementStrategy === "free" && !Config.options.background.widgetsLocked
    onReleased: {
        if (!root.draggable) return;
        const step = Config.options.background.widgetsSnap ? 20 : 1;
        configEntry.x = Math.round(root.x / step) * step;
        configEntry.y = Math.round(root.y / step) * step;
        root.followConfig();
    }

    property bool needsColText: false
    property color colText: Appearance.colors.colOnLayer0

    property bool wallpaperIsVideo: Config.options.background.wallpaperPath.endsWith(".mp4") || Config.options.background.wallpaperPath.endsWith(".webm") || Config.options.background.wallpaperPath.endsWith(".mkv") || Config.options.background.wallpaperPath.endsWith(".avi") || Config.options.background.wallpaperPath.endsWith(".mov")
    property string wallpaperPath: wallpaperIsVideo ? Config.options.background.thumbnailPath : Config.options.background.wallpaperPath
    
    onWallpaperPathChanged: refreshPlacementIfNeeded()
    onPlacementStrategyChanged: refreshPlacementIfNeeded()
    Connections {
        target: Config
        function onReadyChanged() { refreshPlacementIfNeeded() }
    }
    function refreshPlacementIfNeeded() {
        if (!Config.ready) return;
        if (root.placementStrategy === "free" && !root.needsColText) return;
        leastBusyRegionProc.wallpaperPath = root.wallpaperPath;
        leastBusyRegionProc.running = false;
        leastBusyRegionProc.running = true;
    }
    Process {
        id: leastBusyRegionProc
        property string wallpaperPath: root.wallpaperPath
        // TODO: make these less arbitrary
        property int contentWidth: 300
        property int contentHeight: 300
        property int horizontalPadding: 200
        property int verticalPadding: 200
        command: [Quickshell.shellPath("scripts/images/least-busy-region-venv.sh") // Comments to force the formatter to break lines
            , "--screen-width", Math.round(root.scaledScreenWidth) //
            , "--screen-height", Math.round(root.scaledScreenHeight) //
            , "--width", contentWidth //
            , "--height", contentHeight //
            , "--horizontal-padding", horizontalPadding //
            , "--vertical-padding", verticalPadding //
            , wallpaperPath //
            , ...(root.placementStrategy === "mostBusy" ? ["--busiest"] : [])
            // "--visual-output",
        ]
        stdout: StdioCollector {
            id: leastBusyRegionOutputCollector
            onStreamFinished: {
                const output = leastBusyRegionOutputCollector.text;
                // console.log("[Background] Least busy region output:", output)
                if (output.length === 0) return;
                const parsedContent = JSON.parse(output);
                if (root.placementStrategy === "free") return;
                root.targetX = parsedContent.center_x * root.wallpaperScale - root.width / 2;
                root.targetY  = parsedContent.center_y * root.wallpaperScale - root.height / 2;
            }
        }
    }
}

