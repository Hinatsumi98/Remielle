pragma Singleton
pragma ComponentBehavior: Bound

import qs
import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Phones paired with KDE Connect. Only polled while the right sidebar is open.
 */
Singleton {
    id: root

    property bool installed: false
    property bool running: false
    property var devices: [] // { id, name, reachable, battery, charging, notifications }
    readonly property var connectedDevices: root.devices.filter(device => device.reachable)
    readonly property var activeDevice: root.connectedDevices[0] ?? null

    function refresh() {
        statusProc.running = true;
    }

    function batteryText(device) {
        if (!device?.reachable) return Translation.tr("Not reachable");
        if (device.battery < 0) return Translation.tr("Connected");
        return device.charging ? Translation.tr("%1%, charging").arg(device.battery) : `${device.battery}%`;
    }

    function run(device, args) {
        Quickshell.execDetached(["kdeconnect-cli", "--device", device.id, ...args]);
    }

    function ring(device) {
        root.run(device, ["--ring"]);
    }

    function sendClipboard(device) {
        root.run(device, ["--send-clipboard"]);
    }

    function sendFile(device, path) {
        root.run(device, ["--share", path]);
    }

    function sendFiles(device) {
        Quickshell.execDetached(["bash", "-c",
            'kdialog --title "$2" --multiple --separate-output --getopenfilename "$HOME" | while IFS= read -r file; do [ -n "$file" ] && kdeconnect-cli --device "$1" --share "$file"; done',
            "send-files", device.id, Translation.tr("Send to %1").arg(device.name)]);
    }

    function dismiss(device, notification) {
        dismissProc.exec(["busctl", "--user", "--auto-start=no", "call", "org.kde.kdeconnect",
            `/modules/kdeconnect/devices/${device.id}/notifications/${notification.id}`,
            "org.kde.kdeconnect.device.notifications.notification", "dismiss"]);
    }

    function openApp() {
        Quickshell.execDetached(["kdeconnect-app"]);
    }

    Process {
        id: dismissProc
        onExited: root.refresh()
    }

    Process {
        id: statusProc
        running: true
        command: ["bash", FileUtils.trimFileProtocol(`${Directories.scriptPath}/kdeconnect/status.sh`)]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const status = JSON.parse(text);
                    root.installed = status.installed;
                    root.running = status.running;
                    root.devices = status.devices;
                } catch (error) {
                    console.log("[KdeConnect] Could not read status: " + error);
                }
            }
        }
    }

    Timer {
        interval: 10000
        repeat: true
        triggeredOnStart: true
        running: GlobalStates.sidebarRightOpen
        onTriggered: root.refresh()
    }
}
