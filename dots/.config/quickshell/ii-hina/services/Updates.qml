pragma Singleton

import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell
import Quickshell.Io

/*
 * Updates of ii-hina itself, from its git repository. System packages are not handled here.
 */
Singleton {
    id: root

    property bool available: true // False when the local clone can't be found
    property alias checking: checkUpdatesProc.running
    property alias installing: installProc.running
    property int count: 0 // Commits behind the repository
    property string message: ""
    property bool manualCheck: false

    readonly property bool updateAdvised: available && count > 0
    readonly property bool updateStronglyAdvised: available && count > Config.options.updates.stronglyAdviseUpdateThreshold

    readonly property string scriptPath: FileUtils.trimFileProtocol(`${Directories.scriptPath}/updates/repo-update.sh`)

    function load() {}
    function refresh() {
        if (checkUpdatesProc.running || installProc.running) return;
        print("[Updates] Checking the ii-hina repository");
        checkUpdatesProc.running = true;
    }
    // Checks first, then installs if there's something new. Only for user actions.
    function checkAndUpdate() {
        if (installProc.running) return;
        root.manualCheck = true;
        root.refresh();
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
        // Only checks. Installing is always started by the user.
        interval: 15 * 60 * 1000
        repeat: true
        triggeredOnStart: true
        running: Config.ready && Config.options.updates.enableCheck
        onTriggered: root.refresh()
    }

    Process {
        id: checkUpdatesProc
        command: ["bash", root.scriptPath, "check"]
        stdout: StdioCollector {
            id: checkOutput
        }
        onExited: (exitCode, exitStatus) => {
            const manual = root.manualCheck;
            root.manualCheck = false;
            root.available = exitCode !== 3;
            if (exitCode !== 0) {
                print("[Updates] Check failed with exit code", exitCode);
                if (manual) root.showMessage(root.available ? Translation.tr("Check failed") : Translation.tr("Repo not found"));
                return;
            }
            root.count = parseInt(checkOutput.text.trim()) || 0;
            if (!manual) return;
            if (root.count > 0) installProc.running = true;
            else root.showMessage(Translation.tr("No update."));
        }
    }

    Process {
        id: installProc
        command: ["kitty", "--title", "ii-hina update", "bash", root.scriptPath, "update"]
        onExited: (exitCode, exitStatus) => root.refresh()
    }
}
