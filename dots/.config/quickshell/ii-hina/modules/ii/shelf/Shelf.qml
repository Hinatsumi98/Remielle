pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: root

    Loader {
        id: loader
        active: false
        sourceComponent: PanelWindow {
            anchors.bottom: true
            margins.bottom: 40
            exclusiveZone: 0
            implicitWidth: 440
            implicitHeight: 250
            color: "transparent"
            WlrLayershell.namespace: "quickshell:shelf"
            WlrLayershell.layer: WlrLayer.Overlay

            ShelfContent {
                anchors.fill: parent
                onClose: loader.active = false
            }
        }
    }

    IpcHandler {
        target: "shelf"
        function toggle(): void {
            loader.active = !loader.active;
        }
    }

    GlobalShortcut {
        name: "shelfToggle"
        description: "Toggles the file shelf"
        onPressed: loader.active = !loader.active
    }
}
