pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.models.hyprland
import qs.services
import Quickshell
import QtQuick

/**
 * Color filters for the whole screen, drawn by Hyprland. Adapted from qscrow, see CREDITS.md.
 * Anti-flashbang uses the same Hyprland option, so only one of them can be on.
 */
Singleton {
    id: root
    readonly property var filters: [
        { id: "reading", name: Translation.tr("Paper"), icon: "menu_book" },
        { id: "blue_light", name: Translation.tr("Warm"), icon: "eyeglasses" },
        { id: "oled_dim", name: Translation.tr("Extra dim"), icon: "brightness_4" },
        { id: "vibrance", name: Translation.tr("Vivid"), icon: "palette" },
        { id: "grayscale", name: Translation.tr("Grayscale"), icon: "filter_b_and_w" },
        { id: "crt", name: Translation.tr("Old TV"), icon: "tv" },
        { id: "invert", name: Translation.tr("Inverted"), icon: "invert_colors" }
    ]
    readonly property string folder: Quickshell.shellPath("assets/shaders/screen")
    readonly property string active: {
        const path = String(option.value ?? "");
        return path.startsWith(root.folder + "/") ? path.slice(root.folder.length + 1).replace(/\.frag$/, "") : "";
    }
    readonly property var current: root.filters.find(filter => filter.id === (root.active || Config.options.screenFilter.last)) ?? root.filters[0]

    function apply(id) {
        if (!root.filters.some(filter => filter.id === id)) {
            if (root.active !== "") HyprlandConfig.resetMany(["decoration:screen_shader"]);
            return;
        }
        Config.options.screenFilter.last = id;
        if (HyprlandAntiFlashbangShader.enabled) HyprlandConfig.resetMany(["debug:damage_tracking"]);
        HyprlandConfig.setMany({ "decoration:screen_shader": `${root.folder}/${id}.frag` });
    }

    function toggle() {
        root.apply(root.active === "" ? root.current.id : "");
    }

    function cycle() {
        const index = root.filters.findIndex(filter => filter.id === root.active);
        root.apply(index === -1 ? root.current.id : (root.filters[index + 1]?.id ?? ""));
    }

    HyprlandConfigOption {
        id: option
        key: "decoration:screen_shader"
    }
}
