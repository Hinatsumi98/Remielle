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
        if (key === "mode") return ["dark", "light"].includes(scene.mode) ? scene.mode : undefined;
    }

    function current(key) {
        if (key === "silent") return Notifications.silent;
        if (key === "nightLight") return Hyprsunset.temperatureActive;
        if (key === "power") return PowerProfiles.profile === PowerProfile.PowerSaver ? "power-saver"
            : PowerProfiles.profile === PowerProfile.Performance ? "performance" : "balanced";
        if (key === "glass") return Config.options.appearance.transparency.glassOpacity;
        if (key === "wallpaper") return FileUtils.trimFileProtocol(lookTimer.wallpaper || Config.options.background.wallpaperPath);
        if (key === "mode") return lookTimer.mode || Config.options.appearance.palette.mode;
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
        else if ((key === "wallpaper" || key === "mode") && value !== "") {
            lookTimer[key] = value;
            lookTimer.restart();
        }
    }

    Timer { // Wallpaper and mode together, and after the shell has saved its own settings to the same file
        id: lookTimer
        property string wallpaper: ""
        property string mode: ""
        interval: 400
        onTriggered: {
            const image = lookTimer.wallpaper || FileUtils.trimFileProtocol(Config.options.background.wallpaperPath);
            if (image) Quickshell.execDetached(["bash", Directories.wallpaperSwitchScriptPath, "--no-upscale-prompt",
                ...(lookTimer.mode ? ["--mode", lookTimer.mode] : []), "--image", image]);
            lookTimer.wallpaper = "";
            lookTimer.mode = "";
        }
    }

    function readBefore() {
        try {
            return JSON.parse(Persistent.states.scenes.before || "{}");
        } catch (error) {
            console.log("[Scenes] Could not read the earlier settings: " + error);
            return {};
        }
    }

    // Change settings now, or once the active scene no longer holds them
    function setBase(values) {
        const before = root.readBefore();
        for (const key in values) {
            if (values[key] === undefined) continue;
            if (key in before) before[key] = values[key];
            else root.set(key, values[key]);
        }
        Persistent.states.scenes.before = JSON.stringify(before);
    }

    // An empty id turns the active scene off
    function activate(id) {
        if (!root.usable || (id !== "" && !root.item(id))) return;
        const states = Persistent.states.scenes;
        const old = root.item(states.active);
        const scene = id === "" ? null : root.item(id);
        const before = root.readBefore();
        for (const key of ["silent", "nightLight", "power", "glass", "wallpaper", "mode"]) {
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

    // ---- Games ----

    readonly property bool gameOpen: root.usable && Config.options.scenes.autoGaming && HyprlandData.windowList.some(window => root.isGame(window))

    function isGame(window) {
        const name = String(window.initialClass || window.class || "").toLowerCase();
        if (!name) return false;
        return /^(steam_app_|gamescope$|minecraft|.*\.exe$|osu!?$|hl2_linux|cs2$|dota2$|factorio|stardewvalley|terraria|org\.vinegarhq\.sober)/.test(name)
            || Config.options.scenes.games.some(game => game.trim() !== "" && name === game.trim().toLowerCase());
    }

    onGameOpenChanged: gameTimer.restart()
    Timer { // Games often close and reopen their window while starting
        id: gameTimer
        interval: 4000
        onTriggered: {
            if (!root.usable) return;
            const states = Persistent.states.scenes;
            if (root.gameOpen && !states.game) {
                states.game = true;
                states.beforeGame = root.active;
                if (root.active !== "gaming") root.activate("gaming");
            } else if (!root.gameOpen && states.game) {
                states.game = false;
                // Unless it was changed by hand while playing
                if (root.active === "gaming" && states.beforeGame !== "gaming") root.activate(states.beforeGame);
            }
        }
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
        gameTimer.restart(); // The game may have closed while the shell was off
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
