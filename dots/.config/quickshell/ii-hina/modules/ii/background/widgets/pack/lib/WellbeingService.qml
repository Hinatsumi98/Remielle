pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

/** Time at the screen since the last pause of three minutes. */
Singleton {
    id: root
    readonly property bool away: idle.isIdle || GlobalStates.screenLocked
    property real sessionStart: PackBridge.sample ? Date.now() - 32 * 60000 : Date.now()
    onAwayChanged: if (!root.away) root.sessionStart = Date.now()
    function takeBreak() {
        root.sessionStart = Date.now();
        Wellbeing.worked = 0;
    }
    IdleMonitor {
        id: idle
        enabled: !PackBridge.sample
        timeout: 180
        respectInhibitors: true
    }
}
