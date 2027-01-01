pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

/**
 * Gaming, Study and Night: notifications, night light, power mode, glass and
 * wallpaper set together. Turning a scene off puts back what it changed.
 */
Singleton {
    id: root

    readonly property list<var> all: [
        { id: "gaming", name: Translation.tr("Gaming"), icon: "stadia_controller" },
        { id: "study", name: Translation.tr("Study"), icon: "menu_book" },
        { id: "night", name: Translation.tr("Night"), icon: "bedtime" }
    ]
    readonly property var items: Config.options.scenes.items
    readonly property string active: Persistent.states.scenes.active
    readonly property bool holdsWallpaper: root.active !== "" && (root.item(root.active)?.wallpaper ?? "") !== ""
    property bool running: false // Only the main shell applies scenes, Settings just edits them
    readonly property bool usable: root.running && Config.ready && Persistent.ready

    function load() {
        root.running = true;
    }

    function item(id) {
        return root.items.find(item => item.id === id);
    }

    function setItem(id, changes) {
        Config.options.scenes.items = root.items.map(item => item.id === id ? Object.assign({}, item, changes) : item);
    }

    // What a scene wants for each setting, undefined to leave it alone
    function wanted(scene, key) {
        if (!scene) return undefined;
        if (key === "silent") return { silent: true, allow: false }[scene.notifications];
        if (key === "nightLight") return { on: true, off: false }[scene.nightLight];
        if (key === "power") return ["power-saver", "balanced", "performance"].includes(scene.power) ? scene.power : undefined;
        if (key === "glass") return scene.glass > 0 ? scene.glass : undefined;
        if (key === "wallpaper") return scene.wallpaper ? scene.wallpaper : undefined;
    }

    function current(key) {
        if (key === "silent") return Notifications.silent;
        if (key === "nightLight") return Hyprsunset.temperatureActive;
        if (key === "power") return PowerProfiles.profile === PowerProfile.PowerSaver ? "power-saver"
            : PowerProfiles.profile === PowerProfile.Performance ? "performance" : "balanced";
        if (key === "glass") return Config.options.appearance.transparency.glassOpacity;
        if (key === "wallpaper") return FileUtils.trimFileProtocol(Config.options.background.wallpaperPath);
    }

    function set(key, value) {
        if (value === undefined || value === null || root.current(key) === value) return;
        if (key === "silent") Notifications.silent = value;
        else if (key === "nightLight") Hyprsunset.toggleTemperature(value);
        else if (key === "power") {
            if (value === "performance" && !PowerProfiles.hasPerformanceProfile) return;
            PowerProfiles.profile = value === "power-saver" ? PowerProfile.PowerSaver
                : value === "performance" ? PowerProfile.Performance : PowerProfile.Balanced;
        } else if (key === "glass") Config.options.appearance.transparency.glassOpacity = value;
        else if (key === "wallpaper" && value !== "")
            Quickshell.execDetached(["bash", Directories.wallpaperSwitchScriptPath, "--no-upscale-prompt", "--image", value]);
    }

    // An empty id turns the active scene off
    function activate(id) {
        if (!root.usable || (id !== "" && !root.item(id))) return;
        const states = Persistent.states.scenes;
        const old = root.item(states.active);
        const scene = id === "" ? null : root.item(id);
        let before = {};
        try {
            before = JSON.parse(states.before || "{}");
        } catch (error) {
            console.log("[Scenes] Could not read the earlier settings: " + error);
        }
        for (const key of ["silent", "nightLight", "power", "glass", "wallpaper"]) {
            const value = root.wanted(scene, key);
            if (value !== undefined) {
                if (!(key in before)) before[key] = root.current(key);
                root.set(key, value);
            } else if (key in before) {
                // A wallpaper picked by hand in the meantime stays
                if (key !== "wallpaper" || root.current(key) === root.wanted(old, key)) root.set(key, before[key]);
                delete before[key];
            }
        }
        states.before = JSON.stringify(before);
        states.active = id;
    }

    function toggle(id) {
        root.activate(root.active === id ? "" : id);
    }

    // ---- Schedule ----

    function minutes(text) {
        const match = /^(\d{1,2}):(\d{2})$/.exec(String(text ?? "").trim());
        if (!match || Number(match[1]) > 23 || Number(match[2]) > 59) return -1;
        return Number(match[1]) * 60 + Number(match[2]);
    }

    function scheduledAt(now) {
        return root.items.find(item => {
            const from = root.minutes(item.from), to = root.minutes(item.to);
            if (!item.scheduled || from < 0 || to < 0 || from === to) return false;
            return from < to ? now >= from && now < to : now >= from || now < to;
        })?.id ?? "";
    }

    // Only acts when a time window starts or ends, so scenes can still be changed by hand
    function checkSchedule() {
        if (!root.usable) return;
        const states = Persistent.states.scenes;
        const due = root.scheduledAt(DateTime.clock.hours * 60 + DateTime.clock.minutes);
        if (due === states.scheduled) return;
        const ended = states.scheduled;
        states.scheduled = due;
        if (due !== "") root.activate(due);
        else if (root.active === ended) root.activate("");
    }

    onUsableChanged: {
        if (!root.usable) return;
        if (root.wanted(root.item(root.active), "silent")) Notifications.silent = true; // Forgotten on restart
        root.checkSchedule();
    }
    onItemsChanged: Qt.callLater(root.checkSchedule)
    Connections {
        target: DateTime.clock
        function onMinutesChanged() {
            root.checkSchedule();
        }
    }

    IpcHandler {
        target: "scenes"

        function toggle(id: string): void {
            root.toggle(id);
        }
        function activate(id: string): void {
            root.activate(id);
        }
        function off(): void {
            root.activate("");
        }
        function current(): string {
            return root.active || "none";
        }
    }
}
