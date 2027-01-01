pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

/**
 * Draw on top of everything. The idea comes from ii-p3drovfx's Live Draw, see CREDITS.md.
 */
Scope {
    id: root

    Loader {
        id: loader
        active: false
        sourceComponent: PanelWindow {
            id: panel
            property bool drawing: true // Off = the drawing stays and clicks reach the apps
            screen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:draw"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: panel.drawing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region {
                item: panel.drawing ? content : content.toolbar
            }

            DrawView {
                id: content
                anchors.fill: parent
                focus: true
                drawing: panel.drawing
                onDrawingToggled: panel.drawing = !panel.drawing
                onClose: loader.active = false
                onSave: saveTimer.restart()
            }
            Timer { // Once the toolbar is hidden
                id: saveTimer
                interval: 250
                onTriggered: saveProc.running = true
            }
            Process {
                id: saveProc
                command: ["bash", "-c", `
                    dir="$(xdg-user-dir PICTURES)/Screenshots"; mkdir -p "$dir"; file="$dir/Drawing_$(date +%Y-%m-%d_%H.%M.%S).png"
                    grim -o "$1" "$file" && wl-copy --type image/png < "$file" && notify-send -a Shell -i "$file" -- "$2" "$file"
                `, "bash", panel.screen.name, Translation.tr("Drawing saved and copied")]
                onExited: content.saving = false
            }
        }
    }

    IpcHandler {
        target: "draw"
        function toggle(): void {
            loader.active = !loader.active;
        }
    }
    GlobalShortcut {
        name: "drawToggle"
        description: "Draw on the screen"
        onPressed: loader.active = !loader.active
    }
}
