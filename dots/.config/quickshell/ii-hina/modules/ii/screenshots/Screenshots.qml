pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

/**
 * Recent saved screenshots: copy, edit, pin on top, or send to the phone.
 */
Scope {
    id: root

    function toggle() {
        loader.active = !loader.active;
    }

    Loader {
        id: loader
        active: false
        sourceComponent: PanelWindow {
            id: panel
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusiveZone: 0
            color: "transparent"
            WlrLayershell.namespace: "quickshell:screenshots"
            mask: Region {
                item: content
            }

            function hide() {
                loader.active = false;
            }
            Component.onCompleted: GlobalFocusGrab.addDismissable(panel)
            Component.onDestruction: GlobalFocusGrab.removeDismissable(panel)
            Connections {
                target: GlobalFocusGrab
                function onDismissed() {
                    panel.hide();
                }
            }

            StyledRectangularShadow {
                target: content
            }
            ScreenshotGrid {
                id: content
                anchors.centerIn: parent
                width: Math.min(980, panel.width - 80)
                height: Math.min(680, panel.height - 120)
                onClose: panel.hide()
            }
        }
    }

    IpcHandler {
        target: "screenshots"

        function toggle(): void {
            root.toggle();
        }
        function close(): void {
            loader.active = false;
        }
    }

    GlobalShortcut {
        name: "screenshotsToggle"
        description: "Toggles the screenshot history"
        onPressed: root.toggle()
    }
}
