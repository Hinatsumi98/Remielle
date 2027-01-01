pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.services
import Quickshell
import QtQuick

/**
 * One wallpaper and color mode for the day, another for the night.
 * Acts only when the day or night starts, so both can still be changed by hand.
 */
Singleton {
    id: root

    readonly property var options: Config.options.background.dayNight
    property bool running: false // Only in the main shell
    readonly property bool enabled: root.running && Config.ready && Persistent.ready && root.options.enable
    readonly property string period: {
        const now = DateTime.clock.hours * 60 + DateTime.clock.minutes;
        const day = Scenes.minutes(root.options.dayFrom), night = Scenes.minutes(root.options.nightFrom);
        if (day < 0 || night < 0 || day === night) return "";
        const isDay = day < night ? now >= day && now < night : now >= day || now < night;
        return isDay ? "day" : "night";
    }
    readonly property bool holdsWallpaper: root.enabled && (root.period === "day" ? root.options.dayWallpaper : root.options.nightWallpaper) !== ""

    function load() {
        root.running = true;
    }

    function check() {
        const states = Persistent.states.wallpaper;
        if (!root.enabled) {
            if (root.running && Config.ready && Persistent.ready && states.period !== "") states.period = "";
            return;
        }
        if (root.period === "" || root.period === states.period) return;
        states.period = root.period;
        root.apply();
    }

    function apply() {
        const day = root.period === "day";
        // While a scene is on, this becomes what the scene goes back to
        Scenes.setBase({
            wallpaper: (day ? root.options.dayWallpaper : root.options.nightWallpaper) || undefined,
            mode: { dark: "dark", light: "light" }[day ? root.options.dayMode : root.options.nightMode],
        });
    }

    onEnabledChanged: Qt.callLater(root.check)
    onPeriodChanged: Qt.callLater(root.check)
    Connections { // Settings clears it after a change
        target: Persistent.states.wallpaper
        function onPeriodChanged() {
            Qt.callLater(root.check);
        }
    }
}
