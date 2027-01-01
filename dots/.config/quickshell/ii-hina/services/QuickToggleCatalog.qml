pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.modules.common
import qs.services

/**
 * Registry of right-sidebar quick toggles. Settings uses this list to
 * enable/disable toggles, while the quick panels filter both active and
 * unused edit-mode entries through disabledTypes.
 */
Singleton {
    id: root

    readonly property list<var> all: [
        { type: "network", name: Translation.tr("Internet"), icon: "wifi" },
        { type: "bluetooth", name: Translation.tr("Bluetooth"), icon: "bluetooth" },
        { type: "idleInhibitor", name: Translation.tr("Keep awake"), icon: "coffee" },
        { type: "easyEffects", name: Translation.tr("EasyEffects"), icon: "graphic_eq" },
        { type: "nightLight", name: Translation.tr("Night Light"), icon: "bedtime" },
        { type: "cloudflareWarp", name: Translation.tr("Cloudflare WARP"), icon: "cloud_lock" },
        { type: "gameMode", name: Translation.tr("Game mode"), icon: "gamepad" },
        { type: "gooner", name: Translation.tr("Gooner mode"), icon: "seat_read" },
        { type: "screenSnip", name: Translation.tr("Screen snip"), icon: "screenshot_region" },
        { type: "screenshots", name: Translation.tr("Screenshots"), icon: "photo_library" },
        { type: "colorPicker", name: Translation.tr("Color picker"), icon: "colorize" },
        { type: "onScreenKeyboard", name: Translation.tr("Virtual Keyboard"), icon: "keyboard" },
        { type: "mic", name: Translation.tr("Audio input"), icon: "mic" },
        { type: "audio", name: Translation.tr("Audio output"), icon: "volume_up" },
        { type: "notifications", name: Translation.tr("Notifications"), icon: "notifications_active" },
        { type: "powerProfile", name: Translation.tr("Power Profile"), icon: "energy_savings_leaf" },
        { type: "musicRecognition", name: Translation.tr("Identify Music"), icon: "music_cast" },
        { type: "antiFlashbang", name: Translation.tr("Anti-flashbang"), icon: "flash_off" },
        { type: "updates", name: Translation.tr("Updates"), icon: "update" },
        { type: "kdeConnect", name: Translation.tr("Phone"), icon: "smartphone" },
        { type: "ambience", name: Translation.tr("Petals"), icon: "local_florist" },
        { type: "screenFilter", name: Translation.tr("Screen filter"), icon: "eyeglasses" },
        { type: "shelf", name: Translation.tr("File shelf"), icon: "shelves" }
    ]
    readonly property list<string> types: root.all.map(entry => entry.type)
    readonly property list<string> disabledTypes: {
        if (!Config.ready || !Config.options?.sidebar?.quickToggles) return [];
        return Config.options.sidebar.quickToggles.disabled ?? [];
    }

    function isEnabled(type) {
        return !root.disabledTypes.includes(type);
    }

    function setEnabled(type, enabled) {
        const next = root.disabledTypes.slice();
        const index = next.indexOf(type);
        if (enabled) {
            if (index === -1) return;
            next.splice(index, 1);
        } else {
            if (index !== -1) return;
            next.push(type);
        }
        Config.options.sidebar.quickToggles.disabled = next;
    }
}
