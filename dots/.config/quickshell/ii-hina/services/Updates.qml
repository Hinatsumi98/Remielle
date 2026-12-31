pragma Singleton

import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell
import Quickshell.Io

/*
 * System updates service. Currently only supports Arch.
 */
Singleton {
    id: root

    property bool available: false
    property alias checking: checkUpdatesProc.running
    property alias installing: installProc.running
    property int count: 0
    property string message: ""
    property bool pendingInstall: false
    property bool pendingNoUpdateMessage: false

    readonly property bool updateAdvised: available && count > Config.options.updates.adviseUpdateThreshold
    readonly property bool updateStronglyAdvised: available && count > Config.options.updates.stronglyAdviseUpdateThreshold

    function load() {}
    function refresh() {
        if (!available || checkUpdatesProc.running) return;
        print("[Updates] Checking for system updates")
        checkUpdatesProc.running = true;
    }
    function checkAndUpdate(manual = false) {
        if (!available || installProc.running) return;
        if (manual) root.pendingNoUpdateMessage = true;
        root.pendingInstall = true;
        if (checkUpdatesProc.running) return;
        print("[Updates] Checking for system updates before updating")
        checkUpdatesProc.running = true;
    }
    function showMessage(text) {
        root.message = text;
        messageTimer.restart();
    }

    Timer {
        id: messageTimer
        interval: 4000
        repeat: false
        onTriggered: root.message = ""
    }

    Timer {
        // Only check here. Installing prompts for a password, so it must be started by the user.
        interval: 15 * 60 * 1000
        repeat: true
        running: Config.ready && Config.options.updates.enableCheck
        onTriggered: {
            print("[Updates] Periodic update check due")
            root.refresh();
        }
    }

    Process {
        id: checkAvailabilityProc
        running: Config.ready && Config.options.updates.enableCheck
        command: ["which", "checkupdates"]
        onExited: (exitCode, exitStatus) => {
            root.available = (exitCode === 0);
            root.refresh();
        }
    }

    Process {
        id: checkUpdatesProc
        command: ["bash", "-c", "checkupdates | wc -l"]
        stdout: StdioCollector {
            id: checkOutput
            onStreamFinished: {
                root.count = parseInt(text.trim()) || 0;
            }
        }
        onExited: (exitCode, exitStatus) => {
            const parsedCount = parseInt(checkOutput.text.trim());
            if (!isNaN(parsedCount)) root.count = parsedCount;
            const shouldInstall = root.pendingInstall;
            const showNoUpdate = root.pendingNoUpdateMessage;
            root.pendingInstall = false;
            root.pendingNoUpdateMessage = false;
            if (shouldInstall && root.count > 0 && !installProc.running) {
                print("[Updates] Installing " + root.count + " update(s)")
                installProc.running = true;
            } else if (showNoUpdate && root.count === 0) {
                root.showMessage(Translation.tr("No update."));
            }
        }
    }

    Process {
        id: installProc
        command: ["bash", "-c", Config.options.apps.update]
        onExited: (exitCode, exitStatus) => {
            print("[Updates] Update command finished with exit code", exitCode);
            root.refresh();
        }
    }
}
