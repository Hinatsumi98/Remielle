pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Do Not Disturb that turns itself off. Adapted from qscrow, see CREDITS.md.
 */
Singleton {
    id: root
    property real until: 0 // ms since epoch, 0 = no timer
    property int step: 0 // Which of the choices below is on
    readonly property string remaining: {
        DateTime.clock.minutes;
        const minutes = Math.ceil((root.until - Date.now()) / 60000);
        return root.until === 0 || minutes <= 0 ? "" : Translation.tr("%1 left").arg(FocusStats.duration(minutes));
    }

    function start(minutes) {
        Notifications.silent = true;
        root.until = Date.now() + minutes * 60000;
        end.interval = minutes * 60000;
        end.restart();
    }

    // 30 minutes, 1 hour, 2 hours, until 7:00, off
    function cycle() {
        root.step = root.until === 0 ? 1 : root.step + 1;
        if (root.step <= 3) return root.start([30, 60, 120][root.step - 1]);
        if (root.step === 4) {
            const morning = new Date();
            if (morning.getHours() >= 7) morning.setDate(morning.getDate() + 1);
            morning.setHours(7, 0, 0, 0);
            return root.start(Math.max(1, Math.round((morning - Date.now()) / 60000)));
        }
        root.finish();
    }

    function finish() {
        root.until = 0;
        root.step = 0;
        end.stop();
        Scenes.setBase({ silent: false }); // Stays silent if the active scene wants it
    }

    Timer {
        id: end
        onTriggered: root.finish()
    }
    Timer { // The one above doesn't count time spent asleep
        interval: 30000
        repeat: true
        running: root.until > 0
        onTriggered: if (Date.now() >= root.until) root.finish()
    }
    Connections {
        target: Notifications
        function onSilentChanged() {
            if (Notifications.silent) return;
            root.until = 0;
            root.step = 0;
            end.stop();
        }
    }

    IpcHandler {
        target: "dnd"
        function start(minutes: int): void {
            if (minutes > 0) root.start(minutes);
        }
        function cycle(): void {
            root.cycle();
        }
        function stop(): void {
            root.finish();
        }
    }
}
