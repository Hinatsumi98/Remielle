pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.ii.background.widgets.pack.lib
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

/**
 * Arrange the desktop's widgets on the screen itself: move, resize, add, remove and change them.
 * The idea comes from ii-p3drovfx's Edit Mode, see CREDITS.md. The changes go through DesktopEdit.
 */
Scope {
    id: root
    property int cameFrom: 0 // The workspace to go back to
    property int wentTo: 0

    function toggle() {
        if (DesktopEdit.active) DesktopEdit.active = false;
        else if (!GlobalStates.screenLocked) DesktopEdit.start(Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name);
    }
    function workspace() {
        return Hyprland.monitors.values.find(monitor => monitor.name === DesktopEdit.screenName)?.activeWorkspace?.id ?? 0;
    }

    // Windows would be in the way, so it goes to an empty workspace and comes back afterwards
    Connections {
        target: DesktopEdit
        function onActiveChanged() {
            if (DesktopEdit.active) {
                GlobalStates.sidebarLeftOpen = GlobalStates.sidebarRightOpen = GlobalStates.overviewOpen = false;
                root.cameFrom = root.workspace();
                root.wentTo = 0;
                if (HyprlandData.windowList.some(win => win.workspace.id === root.cameFrom)) Hyprland.dispatch('hl.dsp.focus({workspace = "emptym"})');
                else root.cameFrom = 0;
            } else if (root.cameFrom > 0 && root.workspace() === root.wentTo) {
                Hyprland.dispatch(`hl.dsp.focus({workspace = ${root.cameFrom}})`);
            }
        }
    }
    Connections {
        target: Hyprland
        enabled: DesktopEdit.active && root.cameFrom > 0 && root.wentTo === 0
        function onFocusedWorkspaceChanged() {
            if (root.workspace() !== root.cameFrom) root.wentTo = root.workspace();
        }
    }
    Connections {
        target: GlobalStates
        function onScreenLockedChanged() {
            if (GlobalStates.screenLocked) DesktopEdit.active = false;
        }
    }

    LazyLoader {
        active: DesktopEdit.active
        component: PanelWindow {
            id: panel
            screen: Quickshell.screens.find(screen => screen.name === DesktopEdit.screenName) ?? Quickshell.screens[0]
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:editMode"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            EditView {
                anchors.fill: parent
                focus: true
            }
        }
    }

    IpcHandler {
        target: "desktopEdit"
        function toggle(): void {
            root.toggle();
        }
        function open(): void {
            if (!DesktopEdit.active) root.toggle();
        }
        function close(): void {
            DesktopEdit.active = false;
        }
    }
    GlobalShortcut {
        name: "desktopEditToggle"
        description: "Arrange the desktop widgets"
        onPressed: root.toggle()
    }
}
