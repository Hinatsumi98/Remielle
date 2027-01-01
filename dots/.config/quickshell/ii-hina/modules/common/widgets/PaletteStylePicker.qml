pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

/**
 * Dark or light, and which Matugen style turns the wallpaper into colors.
 * Every style is shown with the colors it gives for the current wallpaper.
 */
ColumnLayout {
    id: root
    readonly property var palette: Config.options.appearance.palette
    readonly property string wallpaper: {
        const path = FileUtils.trimFileProtocol(Config.options.background.wallpaperPath);
        return /\.(mp4|webm|mkv|avi|mov)$/i.test(path) ? FileUtils.trimFileProtocol(Config.options.background.thumbnailPath) : path;
    }
    property var previews: ({})
    readonly property list<var> styles: [
        { type: "scheme-tonal-spot", name: Translation.tr("Balanced") },
        { type: "scheme-neutral", name: Translation.tr("Muted") },
        { type: "scheme-vibrant", name: Translation.tr("Vibrant") },
        { type: "scheme-expressive", name: Translation.tr("Expressive") },
        { type: "scheme-fidelity", name: Translation.tr("True to image") },
        { type: "scheme-content", name: Translation.tr("Soft image colors") },
        { type: "scheme-rainbow", name: Translation.tr("Rainbow") },
        { type: "scheme-fruit-salad", name: Translation.tr("Fruit salad") },
        { type: "scheme-monochrome", name: Translation.tr("Monochrome") }
    ]

    spacing: 8

    function apply(type, mode) {
        root.palette.type = type;
        root.palette.mode = mode;
        // Passed along, because the config is saved with a delay
        Quickshell.execDetached([FileUtils.trimFileProtocol(`${Directories.config}/matugen/apply-matugen.sh`),
            root.wallpaper, "--type", type, "--mode", mode]);
    }

    function refresh() {
        previewProc.running = false;
        if (Config.ready && root.wallpaper.length > 0) previewProc.running = true;
    }

    onWallpaperChanged: Qt.callLater(root.refresh)
    Component.onCompleted: Qt.callLater(root.refresh)
    Connections {
        target: root.palette
        function onModeChanged() {
            Qt.callLater(root.refresh);
        }
    }

    Process {
        id: previewProc
        command: ["bash", FileUtils.trimFileProtocol(`${Directories.scriptPath}/colors/palette-styles.sh`), root.wallpaper, root.palette.mode]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.length === 0) return;
                try {
                    root.previews = JSON.parse(text);
                } catch (error) {
                    console.log("[PaletteStylePicker] Could not read previews: " + error);
                }
            }
        }
    }

    ConfigSelectionArray {
        currentValue: root.palette.mode
        onSelected: newValue => root.apply(root.palette.type, newValue)
        options: [
            { displayName: Translation.tr("Dark"), icon: "dark_mode", value: "dark" },
            { displayName: Translation.tr("Light"), icon: "light_mode", value: "light" }
        ]
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 3
        columnSpacing: 6
        rowSpacing: 6
        uniformCellWidths: true

        Repeater {
            model: root.styles
            delegate: RippleButton {
                id: styleButton
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 62
                buttonRadius: Appearance.rounding.small
                toggled: root.palette.type === styleButton.modelData.type
                colBackground: Appearance.glass.settingsTile
                colBackgroundHover: Appearance.glass.settingsTileHover
                colRipple: Appearance.glass.settingsTileActive
                colBackgroundToggled: Appearance.glass.settingsTileSelected
                colBackgroundToggledHover: Appearance.glass.settingsTileSelectedHover
                colRippleToggled: Appearance.glass.settingsTileActive
                onClicked: root.apply(styleButton.modelData.type, root.palette.mode)

                contentItem: ColumnLayout {
                    spacing: 4
                    StyledText {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: styleButton.modelData.name
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: styleButton.toggled ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnLayer1
                    }
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 3
                        Repeater {
                            model: root.previews[styleButton.modelData.type] ?? []
                            delegate: Rectangle {
                                required property string modelData
                                implicitWidth: 18
                                implicitHeight: 18
                                radius: 9
                                color: modelData
                                border.width: 1
                                border.color: Appearance.glass.borderStrong
                            }
                        }
                    }
                }
            }
        }
    }
}
