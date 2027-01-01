pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Bytes per second on the connection in use, read from /proc.
 * The idea comes from ii-p3drovfx, see CREDITS.md.
 */
Singleton {
    id: root
    readonly property bool enabled: Config.ready && Config.options.bar.resources.showNetwork
    property string device: ""
    property real down: 0
    property real up: 0
    property var last: null // { device, time, down, up }

    function text(speed) {
        if (speed < 1000) return "0K";
        if (speed < 999500) return `${Math.round(speed / 1000)}K`;
        return speed < 9950000 ? `${(speed / 1e6).toFixed(1)}M` : `${Math.round(speed / 1e6)}M`;
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.enabled
        triggeredOnStart: true
        onTriggered: routes.reload()
        onRunningChanged: if (!running) root.last = null
    }
    FileView {
        id: routes
        path: root.enabled ? "/proc/net/route" : ""
        onLoaded: {
            const route = routes.text().split("\n").slice(1).map(line => line.split("\t")).filter(line => line[1] === "00000000")
                .sort((a, b) => Number(a[6]) - Number(b[6]))[0];
            root.device = route ? route[0].trim() : "";
            counters.reload();
        }
    }
    FileView {
        id: counters
        path: root.enabled ? "/proc/net/dev" : ""
        onLoaded: {
            const line = counters.text().split("\n").map(line => line.trim()).find(line => line.startsWith(root.device + ":"));
            if (root.device === "" || !line) {
                root.down = root.up = 0;
                root.last = null;
                return;
            }
            const fields = line.slice(root.device.length + 1).trim().split(/\s+/).map(Number);
            const now = { device: root.device, time: Date.now(), down: fields[0], up: fields[8] };
            const last = root.last;
            if (last && last.device === now.device && now.time - last.time < 500) return;
            const seconds = last ? (now.time - last.time) / 1000 : 0;
            const known = last && last.device === now.device && seconds > 0;
            root.down = known ? Math.max(0, (now.down - last.down) / seconds) : 0;
            root.up = known ? Math.max(0, (now.up - last.up) / seconds) : 0;
            root.last = now;
        }
    }
}
