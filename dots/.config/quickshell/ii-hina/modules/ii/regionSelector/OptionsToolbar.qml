pragma ComponentBehavior: Bound
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

// Options toolbar
Toolbar {
    id: root

    // Use a synchronizer on these
    property var action
    property var selectionMode
    // Signals
    signal dismiss()

    ToolbarTabBar {
        id: tabBar
        tabButtonList: [
            {"icon": "activity_zone", "name": Translation.tr("Rect")},
            {"icon": "gesture", "name": Translation.tr("Circle")}
        ]
        // Synced by hand: binding currentIndex while also writing selectionMode is a loop,
        // and the bar resets its index while its tabs are being created
        property bool ready: false
        function syncFromMode() {
            tabBar.setCurrentIndex(root.selectionMode === RegionSelection.SelectionMode.Circle ? 1 : 0);
        }
        Component.onCompleted: {
            syncFromMode();
            ready = true;
        }
        Connections {
            target: root
            function onSelectionModeChanged() {
                if (tabBar.ready) tabBar.syncFromMode();
            }
        }
        onCurrentIndexChanged: {
            if (!ready) return;
            root.selectionMode = currentIndex === 0 ? RegionSelection.SelectionMode.RectCorners : RegionSelection.SelectionMode.Circle;
        }
    }
}
