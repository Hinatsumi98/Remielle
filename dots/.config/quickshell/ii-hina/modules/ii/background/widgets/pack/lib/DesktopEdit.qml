pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.modules.common

/**
 * Arranging the desktop's widgets on the screen itself. The idea comes from ii-p3drovfx's Edit Mode.
 * Every widget on the desktop registers here, and everything that changes them while arranging goes
 * through here too, so that all of it can be undone.
 */
Singleton {
    id: root
    property bool active: false
    property string screenName: ""
    property var items: []
    property var selected: [] // Keys: "pack:clock_dial" or "own:note"
    property var past: []
    property var future: []
    readonly property var here: root.items.filter(item => item.editScreen === root.screenName && item.visible)
    readonly property var chosen: root.here.filter(item => root.selected.includes(item.editKey))

    // ii-hina's own widgets, which can each be there once
    readonly property var own: [
        { id: "clock", icon: "schedule", name: Translation.tr("Clock") },
        { id: "weather", icon: "partly_cloudy_day", name: Translation.tr("Weather") },
        ...DesktopWidgetCatalog.all
    ]

    onActiveChanged: {
        root.selected = [];
        root.past = [];
        root.future = [];
    }

    function start(screenName) {
        root.screenName = screenName;
        root.active = true;
    }

    function register(item) {
        root.items = [...root.items, item];
    }
    function unregister(item) {
        root.items = root.items.filter(other => other && other !== item);
    }
    function isOwn(key) {
        return key.startsWith("own:");
    }
    function idOf(key) {
        return key.slice(key.indexOf(":") + 1);
    }
    function ownConfig(id) {
        return Config.options.background.widgets[id];
    }

    // ---- Undo ----
    function state() {
        const own = {};
        for (const widget of root.own) {
            const entry = root.ownConfig(widget.id);
            own[widget.id] = { enable: entry.enable, x: entry.x, y: entry.y, zoom: entry.zoom, placementStrategy: entry.placementStrategy };
        }
        const pack = Config.options.background.pack;
        return JSON.stringify({ own: own, enabled: Array.from(pack.enabled), places: pack.places, options: pack.options });
    }
    function restore(text) {
        const state = JSON.parse(text);
        for (const id in state.own) {
            const entry = root.ownConfig(id);
            for (const name in state.own[id]) if (entry[name] !== state.own[id][name]) entry[name] = state.own[id][name];
        }
        const pack = Config.options.background.pack;
        pack.places = state.places;
        pack.options = state.options;
        pack.enabled = state.enabled;
        root.follow();
    }
    // Call this before every change
    function remember() {
        const now = root.state();
        if (root.past[root.past.length - 1] !== now) root.past = [...root.past.slice(-49), now];
        root.future = [];
    }
    function undo() {
        if (root.past.length === 0) return;
        root.future = [...root.future, root.state()];
        const last = root.past[root.past.length - 1];
        root.past = root.past.slice(0, -1);
        root.restore(last);
    }
    function redo() {
        if (root.future.length === 0) return;
        root.past = [...root.past, root.state()];
        const next = root.future[root.future.length - 1];
        root.future = root.future.slice(0, -1);
        root.restore(next);
    }
    function follow() {
        for (const item of root.items) item.followConfig();
    }

    // ---- Changing ----
    // changes: [{ key, x, y, zoom }], with zoom in percent
    function place(changes) {
        root.remember();
        for (const { key, x, y, zoom } of changes) {
            const id = root.idOf(key);
            if (root.isOwn(key)) {
                const entry = root.ownConfig(id);
                entry.placementStrategy = "free";
                if (x !== undefined) entry.x = Math.round(x);
                if (y !== undefined) entry.y = Math.round(y);
                if (zoom !== undefined) entry.zoom = Math.round(zoom);
            } else {
                const change = {};
                if (x !== undefined) change.x = Math.round(x);
                if (y !== undefined) change.y = Math.round(y);
                if (zoom !== undefined) change.scale = Math.round(zoom) / 100;
                PackConfig.save(id, change);
            }
        }
        root.follow();
    }
    function nudge(dx, dy) {
        if (root.chosen.length > 0) root.place(root.chosen.map(item => ({ key: item.editKey, x: item.targetX + dx, y: item.targetY + dy })));
    }
    function resize(item, zoom) {
        root.place([{ key: item.editKey, x: item.targetX, y: item.targetY, zoom: Math.max(50, Math.min(300, zoom)) }]);
    }
    function add(kind, x, y) {
        root.remember();
        const id = PackConfig.free(kind);
        PackConfig.save(id, { x: Math.round(x), y: Math.round(y) });
        PackConfig.turn(id, true);
        root.selected = [`pack:${id}`];
    }
    function turnOwn(id, on, x, y) {
        root.remember();
        const entry = root.ownConfig(id);
        if (x !== undefined) {
            entry.placementStrategy = "free";
            entry.x = Math.round(x);
            entry.y = Math.round(y);
        }
        entry.enable = on;
        root.selected = on ? [`own:${id}`] : [];
    }
    function remove(keys) {
        if (keys.length === 0) return;
        root.remember();
        for (const key of keys) {
            if (root.isOwn(key)) root.ownConfig(root.idOf(key)).enable = false;
            else PackConfig.turn(root.idOf(key), false);
        }
        root.selected = [];
    }
    function duplicate() {
        const copies = root.chosen.filter(item => !root.isOwn(item.editKey));
        if (copies.length === 0) return;
        root.remember();
        const keys = [];
        for (const item of copies) {
            const id = PackConfig.free(PackConfig.kind(item.widgetId));
            PackConfig.save(id, Object.assign(PackConfig.place(item.widgetId), { x: Math.round(item.targetX) + 30, y: Math.round(item.targetY) + 30 }));
            PackConfig.turn(id, true);
            keys.push(`pack:${id}`);
        }
        root.selected = keys;
    }

    // ---- Lining up ----
    function box(item) {
        return { key: item.editKey, x: item.targetX, y: item.targetY, w: item.width * item.zoom, h: item.height * item.zoom };
    }
    // One widget lines up with the screen, several with each other
    function align(edge, screenWidth, screenHeight) {
        const boxes = root.chosen.map(item => root.box(item));
        if (boxes.length === 0) return;
        const margin = 20, alone = boxes.length === 1;
        const left = alone ? margin : Math.min(...boxes.map(box => box.x)), right = alone ? screenWidth - margin : Math.max(...boxes.map(box => box.x + box.w));
        const top = alone ? margin : Math.min(...boxes.map(box => box.y)), bottom = alone ? screenHeight - margin : Math.max(...boxes.map(box => box.y + box.h));
        root.place(boxes.map(box => ({
            key: box.key,
            x: edge === "left" ? left : edge === "right" ? right - box.w : edge === "center" ? (left + right - box.w) / 2 : box.x,
            y: edge === "top" ? top : edge === "bottom" ? bottom - box.h : edge === "middle" ? (top + bottom - box.h) / 2 : box.y
        })));
    }
    // The same gap between all of them, along the longer side
    function spread() {
        const boxes = root.chosen.map(item => root.box(item));
        if (boxes.length < 3) return;
        const wide = Math.max(...boxes.map(b => b.x + b.w)) - Math.min(...boxes.map(b => b.x)) >= Math.max(...boxes.map(b => b.y + b.h)) - Math.min(...boxes.map(b => b.y));
        const at = wide ? "x" : "y", size = wide ? "w" : "h";
        boxes.sort((a, b) => a[at] - b[at]);
        const last = boxes[boxes.length - 1];
        const gap = (last[at] + last[size] - boxes[0][at] - boxes.reduce((sum, box) => sum + box[size], 0)) / (boxes.length - 1);
        let next = boxes[0][at];
        root.place(boxes.map(box => {
            const change = { key: box.key, x: box.x, y: box.y };
            change[at] = next;
            next += box[size] + gap;
            return change;
        }));
    }
    // Where a dragged box sticks to others and the screen, and the lines to show for it
    function snap(x, y, w, h, moving, screenWidth, screenHeight) {
        if (Config.options.background.widgetsSnap) return { x: Math.round(x / 20) * 20, y: Math.round(y / 20) * 20, lineX: -1, lineY: -1 };
        const others = root.here.filter(item => !moving.includes(item.editKey)).map(item => root.box(item));
        const near = (start, size, lines) => {
            let best = { off: 9, line: -1, at: start };
            for (const line of lines) for (const part of [0, size / 2, size]) {
                const off = Math.abs(start + part - line);
                if (off < best.off) best = { off: off, line: line, at: line - part };
            }
            return best;
        };
        const sideways = near(x, w, [20, screenWidth / 2, screenWidth - 20, ...others.map(box => box.x), ...others.map(box => box.x + box.w / 2), ...others.map(box => box.x + box.w)]);
        const down = near(y, h, [20, screenHeight / 2, screenHeight - 20, ...others.map(box => box.y), ...others.map(box => box.y + box.h / 2), ...others.map(box => box.y + box.h)]);
        return { x: sideways.at, y: down.at, lineX: sideways.line, lineY: down.line };
    }
}
