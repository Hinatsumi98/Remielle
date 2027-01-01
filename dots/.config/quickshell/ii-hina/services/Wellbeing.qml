pragma Singleton
pragma ComponentBehavior: Bound

import qs
import qs.modules.common
import qs.services
import Quickshell
import Quickshell.Wayland
import QtQuick

/**
 * Reminders to take a break, drink water and go to bed. All off by default.
 * The ideas come from ii-p3drovfx, see CREDITS.md.
 */
Singleton {
    id: root
    signal nudge(text: string)
    readonly property var options: Config.options.wellbeing
    property bool running: false // Only in the main shell
    readonly property bool active: root.running && Config.ready && (root.options.breaks || root.options.water || root.options.bedtime)
    property int worked: 0 // Minutes since the last break
    property int sinceWater: 0
    property string bedtimeDone: "" // The night it was last said

    function load() {
        root.running = true;
    }

    function say(icon, text) {
        Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", icon, "--", text]);
        root.nudge(text);
    }

    // Called once a minute
    function tick(away) {
        if (away) {
            root.worked = 0;
            return;
        }
        root.worked++;
        root.sinceWater++;
        if (root.options.breaks && root.worked >= root.options.breakEvery) {
            root.say("appointment-soon", Translation.tr("You've been at it for %1 minutes. Stretch a little?").arg(root.worked));
            root.worked = 0;
        } else if (root.options.water && root.sinceWater >= root.options.waterEvery) {
            root.say("appointment-soon", Translation.tr("Time for some water!"));
            root.sinceWater = 0;
        }
        root.checkBedtime(new Date());
    }

    function checkBedtime(now) {
        const bedtime = Scenes.minutes(root.options.bedtimeAt);
        if (!root.options.bedtime || bedtime < 0) return;
        const late = (now.getHours() * 60 + now.getMinutes() - bedtime + 1440) % 1440; // Minutes past bedtime
        if (late >= 300) return;
        const night = new Date(now.getTime() - late * 60000).toDateString();
        if (night === root.bedtimeDone) return;
        root.bedtimeDone = night;
        root.say("weather-clear-night", Translation.tr("It's %1. Time for bed?").arg(Qt.locale().toString(now, Config.options.time.format)));
    }

    IdleMonitor {
        id: idle
        enabled: root.active
        timeout: 180
        respectInhibitors: true
    }
    Timer {
        interval: 60000
        repeat: true
        running: root.active
        onTriggered: root.tick(idle.isIdle || GlobalStates.screenLocked)
    }
}
