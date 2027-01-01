import QtQuick
import qs.modules.common
import qs.modules.common.widgets
// Every folder is named here, so that the files loaded by path find each other
import qs.modules.ii.background.widgets.pack.DateWidget
import qs.modules.ii.background.widgets.pack.bluetooth
import qs.modules.ii.background.widgets.pack.clock
import qs.modules.ii.background.widgets.pack.clock.concentric
import qs.modules.ii.background.widgets.pack.clock.minuteMarks
import qs.modules.ii.background.widgets.pack.lib
import qs.modules.ii.background.widgets.pack.media
import qs.modules.ii.background.widgets.pack.people
import qs.modules.ii.background.widgets.pack.phone
import qs.modules.ii.background.widgets.pack.photo
import qs.modules.ii.background.widgets.pack.productivity
import qs.modules.ii.background.widgets.pack.system
import qs.modules.ii.background.widgets.pack.utility
import qs.modules.ii.background.widgets.pack.weather
import qs.modules.ii.background.widgets.pack.wellbeing

/**
 * Loads one widget of the pack by its id.
 */
Loader {
    id: root
    required property string widgetId
    property bool preview: false
    property bool paused: false
    readonly property var info: PackCatalog.byId[PackConfig.kind(root.widgetId)] ?? null

    onInfoChanged: root.refresh()
    Component.onCompleted: root.refresh()
    function refresh() {
        if (!root.info) return root.source = "";
        const properties = {
            widgetId: root.widgetId,
            isPreview: root.preview,
            paused: Qt.binding(() => root.paused)
        };
        if (root.info.style) properties.styleOverride = root.info.style;
        root.setSource(Qt.resolvedUrl(root.info.file), properties);
    }
}
