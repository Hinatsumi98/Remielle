pragma Singleton
pragma ComponentBehavior: Bound

import qs.services
import QtQuick
import Quickshell

/**
 * Gooner mode: enables Do Not Disturb, suppresses notification popups,
 * and mutes all audio output. Disabling restores the previous state,
 * including the mute state of every audio sink touched while active.
 */
Singleton {
    id: root

    property bool active: false
    property bool savedNotificationsSilent: false
    property var savedSinks: ({})

    function snapshotAndMuteSink(sink) {
        if (!sink?.audio) return;
        const key = String(sink.id);
        if (!(key in root.savedSinks)) {
            root.savedSinks[key] = {
                "node": sink,
                "muted": sink.audio.muted,
            };
        }
        sink.audio.muted = true;
    }

    function enable() {
        if (root.active) return;
        root.savedNotificationsSilent = Notifications.silent;
        root.savedSinks = ({});
        root.active = true;
        Notifications.silent = true;
        Notifications.timeoutAll();
        root.snapshotAndMuteSink(Audio.sink);
    }

    function disable() {
        if (!root.active) return;
        root.active = false;
        Notifications.silent = root.savedNotificationsSilent;
        const saved = root.savedSinks;
        for (const key in saved) {
            const entry = saved[key];
            if (entry?.node?.audio) {
                entry.node.audio.muted = entry.muted;
            }
        }
        root.savedSinks = ({});
    }

    function toggle() {
        if (root.active) root.disable();
        else root.enable();
    }

    Connections {
        target: Audio
        function onSinkChanged() {
            if (root.active) {
                root.snapshotAndMuteSink(Audio.sink);
            }
        }
    }
}
