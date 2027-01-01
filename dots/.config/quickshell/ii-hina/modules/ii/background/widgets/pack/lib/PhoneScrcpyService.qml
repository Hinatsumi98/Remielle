pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Shows the phone's screen in a scrcpy window. Needs scrcpy, and USB debugging turned on on the phone.
 */
Singleton {
    id: root
    property bool available: false
    property bool connected: false
    readonly property bool mirrorRunning: mirrorProc.running
    readonly property bool mirrorLaunching: false

    function openMirrorWindow() {
        mirrorProc.running = true;
    }
    function focusMirror() {
        Quickshell.execDetached(["hyprctl", "dispatch", 'hl.dsp.focus({ window = "class:scrcpy" })']);
    }
    function stopMirroring() {
        mirrorProc.running = false;
    }

    Process {
        id: mirrorProc
        command: ["scrcpy", "--window-title", "Phone"]
        onExited: checkProc.running = true
    }
    Process {
        id: checkProc
        running: !PackBridge.sample
        // adb starts a server, so it's only asked when one runs already
        command: ["bash", "-c", "command -v scrcpy >/dev/null && echo scrcpy; pgrep -x adb >/dev/null && adb devices | grep -qw device$ && echo phone"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.available = text.includes("scrcpy");
                root.connected = text.includes("phone");
            }
        }
    }
}
