pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

/**
 * Alt+Tab. Hold Alt, press Tab to move, let go to switch.
 * The idea comes from ii-p3drovfx, see CREDITS.md.
 */
Scope {
    id: root
    property var windows: [] // Most recently used first
    property int index: 0
    property bool open: false
    property string chosen: "" // Gets the focus once the switcher is gone

    function step(direction) {
        if (!root.open) {
            root.windows = HyprlandData.windowList.filter(window => window.mapped !== false && window.class !== "")
                .sort((a, b) => a.focusHistoryID - b.focusHistoryID);
            if (root.windows.length === 0) return;
            root.index = 0;
            root.open = true;
        }
        root.index = (root.index + direction + root.windows.length) % root.windows.length;
    }

    function commit() {
        if (!root.open) return;
        root.open = false;
        root.chosen = root.windows[root.index]?.address ?? "";
        fallback.restart();
    }

    // Hyprland gives no window the focus while the switcher still has the keyboard
    function focusChosen() {
        const address = root.chosen;
        root.chosen = "";
        fallback.stop();
        if (address === "" || !HyprlandData.addresses.includes(address)) return;
        Hyprland.dispatch(`hl.dsp.focus({window = "address:${address}"})`);
        Hyprland.dispatch(`hl.dsp.window.bring_to_top({window = "address:${address}"})`);
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "closelayer" && event.data === "quickshell:windowSwitcher") root.focusChosen();
        }
    }
    Timer { // Let go before the switcher was even visible
        id: fallback
        interval: 250
        onTriggered: root.focusChosen()
    }

    LazyLoader {
        active: root.open
        PanelWindow {
            id: panel
            screen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "quickshell:windowSwitcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            MouseArea {
                anchors.fill: parent
                onClicked: root.open = false
            }
            SwitcherView {
                anchors.centerIn: parent
                maxWidth: panel.width - 120
                maxHeight: panel.height - 120
                windows: root.windows
                index: root.index
                focus: true
                onMoved: direction => root.step(direction)
                onPicked: index => {
                    root.index = index;
                    root.commit();
                }
                onAccepted: root.commit()
                onCancelled: root.open = false
            }
        }
    }

    GlobalShortcut {
        name: "windowSwitcherNext"
        description: "Window switcher: next window"
        onPressed: root.step(1)
    }
    GlobalShortcut {
        name: "windowSwitcherPrevious"
        description: "Window switcher: previous window"
        onPressed: root.step(-1)
    }
    GlobalShortcut {
        name: "windowSwitcherCommit"
        description: "Window switcher: switch (Alt let go)"
        onPressed: root.commit()
    }
}
