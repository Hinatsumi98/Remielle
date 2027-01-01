pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.modules.common
import "defaults.js" as Defaults

/**
 * What the widget pack remembers: which widgets are on, where they are and what was changed in them.
 * Only changes are saved; everything else comes from defaults.js.
 */
Singleton {
    id: root
    readonly property var stored: Config.options.background.pack
    readonly property var enabled: Array.from(root.stored.enabled) // "clock_dial", and "clock_dial#2" for a second one
    readonly property var kinds: root.enabled.map(id => root.kind(id))
    readonly property var widgets: {
        const all = {};
        const changed = root.stored.options ?? {};
        for (const key in Defaults.values) {
            const value = Defaults.values[key];
            all[key] = value !== null && typeof value === "object" && !Array.isArray(value) ? root.merge(value, changed[key]) : value;
        }
        all.enableShadows = root.stored.shadows;
        all.enableInnerShadow = root.stored.shadows;
        all.colorScheme = root.stored.colors;
        all.tintOpacityEnabled = root.stored.opacity < 100;
        all.tintOpacity = root.stored.opacity / 100;
        all.widgetsScale = 1;
        return all;
    }

    function merge(base, changed) {
        const out = Object.assign({}, base);
        for (const key in changed ?? {}) {
            if (!(key in base)) continue; // Left over from another version
            const old = base[key];
            const nested = old !== null && typeof old === "object" && !Array.isArray(old);
            out[key] = nested ? root.merge(old, changed[key]) : changed[key];
        }
        return out;
    }

    function kind(id) {
        return id.split("#")[0];
    }
    // A name for one more of the same widget
    function free(kind) {
        if (!root.isOn(kind)) return kind;
        let i = 2;
        while (root.isOn(`${kind}#${i}`)) i++;
        return `${kind}#${i}`;
    }

    function defaults(name) {
        return Defaults.values[name] ?? {};
    }

    // set("clock_dial", "showTicks", false), or "glow.enable" for what's nested
    function set(name, option, value) {
        const all = JSON.parse(JSON.stringify(root.stored.options ?? {}));
        let target = all[name] = all[name] ?? {};
        const path = option.split(".");
        const last = path.pop();
        for (const part of path) target = target[part] = target[part] ?? {};
        target[last] = value;
        root.stored.options = all;
    }

    function reset(name) {
        const all = Object.assign({}, root.stored.options);
        delete all[name];
        root.stored.options = all;
    }

    function isOn(id) {
        return root.enabled.includes(id);
    }

    function turn(id, on) {
        if (root.isOn(id) === on) return;
        if (on && !root.stored.places?.[id]) {
            const count = root.enabled.length; // So new ones don't all land on each other
            root.save(id, { x: 80 + (count % 6) * 260, y: 90 + (Math.floor(count / 6) % 3) * 260 });
        }
        root.stored.enabled = on ? [...root.enabled, id] : root.enabled.filter(other => other !== id);
    }

    function place(id) {
        return Object.assign({ x: 80, y: 90, scale: 1, lock: false }, root.stored.places?.[id]);
    }
    function save(id, changes) {
        root.stored.places = Object.assign({}, root.stored.places, { [id]: Object.assign(root.place(id), changes) });
    }
    function move(id, x, y) {
        root.save(id, { x: x, y: y });
    }
    function onLockScreen(id) {
        return root.place(id).lock;
    }

    // ii-hina 1.5 had two of these clocks as its own widgets
    property bool loaded: false // Only in the main shell
    readonly property bool canAdopt: root.loaded && Config.ready
    onCanAdoptChanged: if (root.canAdopt) root.adopt()
    function load() {
        root.loaded = true;
    }
    function adopt() {
        for (const [old, id] of [["wordclock", "clock_word"], ["ringclock", "triple_ring_clock"]]) {
            const entry = Config.options.background.widgets[old];
            if (!entry.enable) continue;
            if (!root.isOn(id)) {
                root.turn(id, true);
                root.save(id, { x: entry.x, y: entry.y, scale: entry.zoom / 100 });
            }
            entry.enable = false;
        }
    }

    // Used by the picture widgets when a picture is dropped on them
    function updateWidgetImagePath(id, path) {
        root.save(id, { image: String(path) });
    }
}
