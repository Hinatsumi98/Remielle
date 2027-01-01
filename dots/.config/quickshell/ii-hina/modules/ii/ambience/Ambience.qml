pragma ComponentBehavior: Bound
import qs
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

/**
 * Drifting petals and the like, above the wallpaper and below windows.
 */
Scope {
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: panel
            required property var modelData
            readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:ambience"
            WlrLayershell.layer: WlrLayer.Bottom
            mask: Region {} // Clicks go through

            AmbienceField {
                anchors.fill: parent
                style: Config.options.background.ambience.style
                amount: Config.options.background.ambience.amount
                running: !GlobalStates.screenLocked && !(panel.monitor?.activeWorkspace?.hasFullscreen ?? false)
            }
        }
    }
}
