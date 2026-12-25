import qs.services
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: root

    readonly property string applyScriptPath: FileUtils.trimFileProtocol(`${Directories.config}/theme-switcher/apply-theme.sh`)

    Loader {
        id: themeSelectorLoader
        active: false

        sourceComponent: PanelWindow {
            id: panelWindow
            visible: themeSelectorLoader.active

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:themeSelector"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            color: "transparent"

            mask: Region {
                item: content
            }

            Component.onCompleted: {
                GlobalFocusGrab.addDismissable(panelWindow);
            }
            Component.onDestruction: {
                GlobalFocusGrab.removeDismissable(panelWindow);
            }
            Connections {
                target: GlobalFocusGrab
                function onDismissed() {
                    themeSelectorLoader.active = false;
                }
            }

            ThemeSelectorContent {
                id: content
                anchors.fill: parent

                onCloseRequested: {
                    themeSelectorLoader.active = false;
                }
                onApplyRequested: (themeId, wallpaperId) => {
                    themeSelectorLoader.active = false;
                    Quickshell.execDetached([
                        "setsid", "bash", "-c",
                        "sleep 0.12; exec bash \"$1\" \"$2\" \"$3\"",
                        "_", root.applyScriptPath, themeId, wallpaperId
                    ]);
                }
            }
        }
    }

    IpcHandler {
        target: "themeSelector"

        function toggle(): void {
            themeSelectorLoader.active = !themeSelectorLoader.active;
        }

        function open(): void {
            themeSelectorLoader.active = true;
        }

        function close(): void {
            themeSelectorLoader.active = false;
        }
    }

    GlobalShortcut {
        name: "themeSelectorToggle"
        description: "Toggle theme selector"

        onPressed: {
            themeSelectorLoader.active = !themeSelectorLoader.active;
        }
    }
}
