pragma ComponentBehavior: Bound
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
        icon: "theater_comedy"
        title: Translation.tr("Scenes")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("A scene changes several settings with one click. Turning it off puts back what it changed.")
        }
        ConfigSwitch {
            buttonIcon: "right_panel_open"
            text: Translation.tr("Show in the right sidebar")
            checked: Config.options.scenes.showInSidebar
            onCheckedChanged: {
                Config.options.scenes.showInSidebar = checked;
            }
        }
    }

    Repeater {
        model: Scenes.all
        delegate: ContentSection {
            id: section
            required property var modelData
            readonly property var scene: Scenes.item(section.modelData.id) ?? ({})
            function set(changes) {
                Scenes.setItem(section.modelData.id, changes);
            }
            icon: section.modelData.icon
            title: section.modelData.name

            ContentSubsection {
                title: Translation.tr("Notifications")
                ConfigSelectionArray {
                    currentValue: section.scene.notifications
                    onSelected: newValue => section.set({ notifications: newValue })
                    options: [
                        { displayName: Translation.tr("Don't change"), icon: "remove", value: "keep" },
                        { displayName: Translation.tr("Silent"), icon: "notifications_off", value: "silent" },
                        { displayName: Translation.tr("Show"), icon: "notifications_active", value: "allow" }
                    ]
                }
            }
            ContentSubsection {
                title: Translation.tr("Night light")
                ConfigSelectionArray {
                    currentValue: section.scene.nightLight
                    onSelected: newValue => section.set({ nightLight: newValue })
                    options: [
                        { displayName: Translation.tr("Don't change"), icon: "remove", value: "keep" },
                        { displayName: Translation.tr("On"), icon: "bedtime", value: "on" },
                        { displayName: Translation.tr("Off"), icon: "bedtime_off", value: "off" }
                    ]
                }
            }
            ContentSubsection {
                title: Translation.tr("Power mode")
                ConfigSelectionArray {
                    currentValue: section.scene.power
                    onSelected: newValue => section.set({ power: newValue })
                    options: [
                        { displayName: Translation.tr("Don't change"), icon: "remove", value: "keep" },
                        { displayName: Translation.tr("Power saver"), icon: "energy_savings_leaf", value: "power-saver" },
                        { displayName: Translation.tr("Balanced"), icon: "airwave", value: "balanced" },
                        { displayName: Translation.tr("Performance"), icon: "local_fire_department", value: "performance" }
                    ]
                }
            }
            ContentSubsection {
                title: Translation.tr("Glass")
                ConfigSelectionArray {
                    currentValue: section.scene.glass
                    onSelected: newValue => section.set({ glass: newValue })
                    options: [
                        { displayName: Translation.tr("Don't change"), icon: "remove", value: 0 },
                        { displayName: Translation.tr("Clear"), icon: "blur_on", value: 0.45 },
                        { displayName: Translation.tr("Medium"), icon: "blur_medium", value: 0.65 },
                        { displayName: Translation.tr("Solid"), icon: "square", value: 0.95 }
                    ]
                }
            }
            ContentSubsection {
                title: Translation.tr("Wallpaper")
                RowLayout {
                    Layout.fillWidth: true
                    StyledText {
                        Layout.fillWidth: true
                        elide: Text.ElideMiddle
                        color: Appearance.colors.colSubtext
                        text: section.scene.wallpaper ? FileUtils.fileNameForPath(section.scene.wallpaper) : Translation.tr("Don't change")
                    }
                    RippleButtonWithIcon {
                        visible: (section.scene.wallpaper ?? "") !== ""
                        materialIcon: "close"
                        mainText: Translation.tr("Don't change")
                        onClicked: section.set({ wallpaper: "" })
                    }
                    RippleButtonWithIcon {
                        materialIcon: "wallpaper"
                        mainText: Translation.tr("Use current")
                        onClicked: section.set({ wallpaper: FileUtils.trimFileProtocol(Config.options.background.wallpaperPath) })
                    }
                    FilePickButton {
                        filter: "*.png *.jpg *.jpeg *.webp *.avif *.bmp"
                        onPicked: path => section.set({ wallpaper: path })
                    }
                }
            }
            ContentSubsection {
                title: Translation.tr("Schedule")
                RowLayout {
                    Layout.fillWidth: true
                    ConfigSwitch {
                        buttonIcon: "schedule"
                        text: Translation.tr("Turn on by itself")
                        checked: section.scene.scheduled ?? false
                        onCheckedChanged: {
                            if (checked !== (section.scene.scheduled ?? false)) section.set({ scheduled: checked });
                        }
                    }
                    Repeater {
                        model: ["from", "to"]
                        delegate: MaterialTextField {
                            id: timeField
                            required property string modelData
                            Layout.preferredWidth: 100
                            visible: section.scene.scheduled ?? false
                            placeholderText: timeField.modelData === "from" ? Translation.tr("From") : Translation.tr("Until")
                            text: section.scene[timeField.modelData] ?? ""
                            color: Scenes.minutes(text) >= 0 ? Appearance.colors.colOnSurface : Appearance.m3colors.m3error
                            onEditingFinished: {
                                if (Scenes.minutes(text) >= 0 && text !== section.scene[timeField.modelData]) section.set({ [timeField.modelData]: text.trim() });
                            }
                        }
                    }
                }
            }
        }
    }
}
