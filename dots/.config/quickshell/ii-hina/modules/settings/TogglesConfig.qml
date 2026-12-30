import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets

ContentPage {
    forceWidth: true
    baseWidth: 700

    ContentSection {
        icon: "side_navigation"
        title: Translation.tr("Left sidebar")

        ContentSubsection {
            title: Translation.tr("Visible areas")
            tooltip: Translation.tr("Choose which tabs are shown in the left sidebar")

            ConfigRow {
                uniform: true
                ConfigSwitch {
                    buttonIcon: "bookmark_heart"
                    text: Translation.tr("Danbooru")
                    checked: Config.options.sidebar.booru.enable
                    onCheckedChanged: {
                        Config.options.sidebar.booru.enable = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "translate"
                    text: Translation.tr("Translator")
                    checked: Config.options.sidebar.translator.enable
                    onCheckedChanged: {
                        Config.options.sidebar.translator.enable = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "wallpaper"
                    text: Translation.tr("Wallpaper")
                    checked: Config.options.sidebar.wallpaper.enable
                    onCheckedChanged: {
                        Config.options.sidebar.wallpaper.enable = checked;
                    }
                }
            }
        }

        ContentSubsection {
            title: Translation.tr("Danbooru")
            tooltip: Translation.tr("Controls the rating filter used by the SFW search option")

            ConfigSwitch {
                buttonIcon: "verified_user"
                text: Translation.tr("Rating gate: General only (rating:g)")
                checked: Config.options.sidebar.booru.ratingGate
                onCheckedChanged: {
                    Config.options.sidebar.booru.ratingGate = checked;
                }
                StyledToolTip {
                    text: Translation.tr("Off: SFW uses rating:g,s (General and Safe)\nOn: SFW uses rating:g (General only)\nNSFW still shows all ratings")
                }
            }
        }
    }

    ContentSection {
        icon: "right_panel_open"
        title: Translation.tr("Right sidebar")

        ContentSubsection {
            title: Translation.tr("Quick toggles")

            ConfigSelectionArray {
                Layout.fillWidth: false
                currentValue: Config.options.sidebar.quickToggles.style
                onSelected: newValue => {
                    Config.options.sidebar.quickToggles.style = newValue;
                }
                options: [
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "password_2",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Android"),
                        icon: "action_key",
                        value: "android"
                    }
                ]
            }

            ConfigSpinBox {
                enabled: Config.options.sidebar.quickToggles.style === "android"
                icon: "splitscreen_left"
                text: Translation.tr("Columns")
                value: Config.options.sidebar.quickToggles.android.columns
                from: 1
                to: 8
                stepSize: 1
                onValueChanged: {
                    Config.options.sidebar.quickToggles.android.columns = value;
                }
            }
        }

        ContentSubsection {
            title: Translation.tr("Available toggles")
            tooltip: Translation.tr("Disabled toggles are hidden from the right sidebar and its edit menu")

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 10
                uniformCellWidths: true
                rowSpacing: 6

                Repeater {
                    model: QuickToggleCatalog.all
                    delegate: ConfigSwitch {
                        required property var modelData
                        buttonIcon: modelData.icon
                        text: modelData.name
                        checked: QuickToggleCatalog.isEnabled(modelData.type)
                        onCheckedChanged: {
                            QuickToggleCatalog.setEnabled(modelData.type, checked);
                        }
                    }
                }
            }
        }
    }
}
