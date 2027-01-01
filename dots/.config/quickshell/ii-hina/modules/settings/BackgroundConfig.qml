import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

ContentPage {
    forceWidth: true
    baseWidth: 700

    ContentSection {
        icon: "sync_alt"
        title: Translation.tr("Parallax")

        ConfigSwitch {
            buttonIcon: "unfold_more_double"
            text: Translation.tr("Vertical")
            checked: Config.options.background.parallax.vertical
            onCheckedChanged: {
                Config.options.background.parallax.vertical = checked;
            }
        }

        ConfigRow {
            uniform: true
            ConfigSwitch {
                buttonIcon: "counter_1"
                text: Translation.tr("Depends on workspace")
                checked: Config.options.background.parallax.enableWorkspace
                onCheckedChanged: {
                    Config.options.background.parallax.enableWorkspace = checked;
                }
            }
            ConfigSwitch {
                buttonIcon: "side_navigation"
                text: Translation.tr("Depends on sidebars")
                checked: Config.options.background.parallax.enableSidebar
                onCheckedChanged: {
                    Config.options.background.parallax.enableSidebar = checked;
                }
            }
        }
        ConfigSpinBox {
            icon: "loupe"
            text: Translation.tr("Preferred wallpaper zoom (%)")
            value: Config.options.background.parallax.workspaceZoom * 100
            from: 10
            to: 200
            stepSize: 1
            onValueChanged: {
                Config.options.background.parallax.workspaceZoom = value / 100;
            }
        }
    }

    ContentSection {
        icon: "layers"
        title: Translation.tr("Depth effect")

        DepthSettings {
            Layout.fillWidth: true
        }
    }

    ContentSection {
        icon: "local_florist"
        title: Translation.tr("Petals and snow")

        ConfigSwitch {
            buttonIcon: "check"
            text: Translation.tr("Let them drift over the wallpaper")
            checked: Config.options.background.ambience.enable
            onCheckedChanged: {
                Config.options.background.ambience.enable = checked;
            }
        }
        ConfigSelectionArray {
            visible: Config.options.background.ambience.enable
            currentValue: Config.options.background.ambience.style
            onSelected: newValue => {
                Config.options.background.ambience.style = newValue;
            }
            options: [
                { displayName: Translation.tr("Sakura"), icon: "local_florist", value: "sakura" },
                { displayName: Translation.tr("Leaves"), icon: "eco", value: "leaves" },
                { displayName: Translation.tr("Snow"), icon: "ac_unit", value: "snow" },
                { displayName: Translation.tr("Bubbles"), icon: "bubble_chart", value: "bubbles" },
                { displayName: Translation.tr("Fireflies"), icon: "flare", value: "fireflies" }
            ]
        }
        ConfigSpinBox {
            visible: Config.options.background.ambience.enable
            icon: "density_medium"
            text: Translation.tr("How many")
            value: Config.options.background.ambience.amount
            from: 5
            to: 100
            stepSize: 5
            onValueChanged: {
                Config.options.background.ambience.amount = value;
            }
        }
    }

    ContentSection {
        icon: "routine"
        title: Translation.tr("Day and night")

        ConfigSwitch {
            buttonIcon: "check"
            text: Translation.tr("Change wallpaper and colors by time of day")
            checked: Config.options.background.dayNight.enable
            onCheckedChanged: {
                Config.options.background.dayNight.enable = checked;
            }
        }
        ContentSubsection {
            visible: Config.options.background.dayNight.enable
            title: Translation.tr("Day")
            DayNightHalf {
                Layout.fillWidth: true
                period: "day"
            }
        }
        ContentSubsection {
            visible: Config.options.background.dayNight.enable
            title: Translation.tr("Night")
            DayNightHalf {
                Layout.fillWidth: true
                period: "night"
            }
        }
    }

    ContentSection {
        icon: "slideshow"
        title: Translation.tr("Wallpaper rotation")

        ConfigSwitch {
            buttonIcon: "check"
            text: Translation.tr("Change the wallpaper automatically")
            checked: Config.options.background.rotation.enable
            onCheckedChanged: {
                Config.options.background.rotation.enable = checked;
            }
        }
        ConfigSelectionArray {
            visible: Config.options.background.rotation.enable
            currentValue: Config.options.background.rotation.source
            onSelected: newValue => {
                Config.options.background.rotation.source = newValue;
            }
            options: [
                {
                    displayName: Translation.tr("Folder"),
                    icon: "folder",
                    value: "folder"
                },
                {
                    displayName: Translation.tr("Favorites"),
                    icon: "favorite",
                    value: "favorites"
                }
            ]
        }
        MaterialTextArea {
            Layout.fillWidth: true
            visible: Config.options.background.rotation.enable && Config.options.background.rotation.source === "folder"
            placeholderText: Translation.tr("Folder (empty for ~/Pictures/ii-hina)")
            text: Config.options.background.rotation.folder
            wrapMode: TextEdit.Wrap
            onTextChanged: {
                Config.options.background.rotation.folder = text.trim();
            }
        }
        ConfigSpinBox {
            visible: Config.options.background.rotation.enable
            icon: "timer"
            text: Translation.tr("Minutes between changes")
            value: Config.options.background.rotation.interval
            from: 1
            to: 1440
            stepSize: 5
            onValueChanged: {
                Config.options.background.rotation.interval = value;
            }
        }
        ConfigRow {
            uniform: true
            visible: Config.options.background.rotation.enable
            ConfigSwitch {
                buttonIcon: "shuffle"
                text: Translation.tr("Shuffle")
                checked: Config.options.background.rotation.shuffle
                onCheckedChanged: {
                    Config.options.background.rotation.shuffle = checked;
                }
            }
            ConfigSwitch {
                buttonIcon: "fullscreen"
                text: Translation.tr("Pause in fullscreen")
                checked: Config.options.background.rotation.pauseWhenFullscreen
                onCheckedChanged: {
                    Config.options.background.rotation.pauseWhenFullscreen = checked;
                }
            }
        }
    }
}
