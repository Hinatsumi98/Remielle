import qs.modules.common
import qs.modules.common.functions
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * When the day or night starts, and how it looks.
 */
ColumnLayout {
    id: root
    required property string period // "day" or "night"
    readonly property var options: Config.options.background.dayNight
    readonly property string wallpaper: root.options[root.period + "Wallpaper"]
    spacing: 8

    function set(name, value) {
        if (root.options[root.period + name] === value) return;
        root.options[root.period + name] = value;
        Persistent.states.wallpaper.period = ""; // Apply it right away if it's for now
    }

    RowLayout {
        Layout.fillWidth: true
        MaterialTextField {
            Layout.preferredWidth: 110
            placeholderText: Translation.tr("Starts at")
            text: root.options[root.period + "From"]
            color: Scenes.minutes(text) >= 0 ? Appearance.colors.colOnSurface : Appearance.m3colors.m3error
            onEditingFinished: {
                if (Scenes.minutes(text) >= 0) root.set("From", text.trim());
            }
        }
        ConfigSelectionArray {
            currentValue: root.options[root.period + "Mode"]
            onSelected: newValue => root.set("Mode", newValue)
            options: [
                { displayName: Translation.tr("Don't change"), icon: "remove", value: "keep" },
                { displayName: Translation.tr("Light"), icon: "light_mode", value: "light" },
                { displayName: Translation.tr("Dark"), icon: "dark_mode", value: "dark" }
            ]
        }
    }
    WallpaperField {
        Layout.fillWidth: true
        path: root.wallpaper
        onChosen: path => root.set("Wallpaper", path)
    }
}
