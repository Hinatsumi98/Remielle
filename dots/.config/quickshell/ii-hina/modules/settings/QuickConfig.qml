import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

ContentPage {
    forceWidth: true
    baseWidth: 700

    // Wallpaper selection
    ContentSection {
        icon: "format_paint"
        title: Translation.tr("Wallpaper")
        Layout.fillWidth: true

        Item {
            id: wallpaperPreviewContainer
            property real radius: Appearance.rounding.normal + 2
            Layout.fillWidth: true
            implicitHeight: 200

            StyledImage {
                id: wallpaperPreview
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: Config.options.background.wallpaperPath
                cache: false
                asynchronous: true
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: wallpaperPreview.width
                        height: wallpaperPreview.height
                        radius: wallpaperPreviewContainer.radius
                    }
                }
            }

            // Bottom scrim keeps the wallpaper hint readable.
            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: 96
                bottomLeftRadius: wallpaperPreviewContainer.radius
                bottomRightRadius: wallpaperPreviewContainer.radius
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: ColorUtils.applyAlpha(Appearance.m3colors.m3background, 0.72) }
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: wallpaperPreviewContainer.radius
                color: "transparent"
                border.width: previewMouseArea.containsMouse ? 1.5 : 1
                border.color: previewMouseArea.containsMouse
                    ? Appearance.colors.colPrimary
                    : Appearance.glass.settingsBorder
                Behavior on border.color {
                    animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
                }
            }

            Rectangle {
                anchors {
                    right: parent.right
                    bottom: parent.bottom
                    margins: 12
                }
                implicitWidth: changeWallpaperRow.implicitWidth + 22
                implicitHeight: 34
                radius: Appearance.rounding.full
                color: ColorUtils.mix(
                    previewMouseArea.containsMouse ? Appearance.glass.settingsTileSelectedHover : Appearance.glass.settingsTile,
                    Appearance.glass.tooltip,
                    0.45)
                border.width: 1
                border.color: previewMouseArea.containsMouse
                    ? Appearance.colors.colPrimary
                    : Appearance.glass.settingsBorder
                Behavior on border.color {
                    animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
                }

                RowLayout {
                    id: changeWallpaperRow
                    anchors.centerIn: parent
                    spacing: 6

                    MaterialSymbol {
                        text: "wallpaper"
                        iconSize: 18
                        fill: 1
                        color: Appearance.colors.colPrimary
                    }

                    StyledText {
                        text: Translation.tr("Change wallpaper")
                        font.pixelSize: Appearance.font.pixelSize.small
                        font.weight: Font.Medium
                        color: Appearance.colors.colOnLayer0
                    }
                }
            }

            MouseArea {
                id: previewMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Quickshell.execDetached(`${Directories.wallpaperSwitchScriptPath}`);
                }

                StyledToolTip {
                    extraVisibleCondition: previewMouseArea.containsMouse
                    text: Translation.tr("Pick wallpaper image on your system")
                }
            }
        }

        PaletteStylePicker {
            Layout.fillWidth: true
        }

        ConfigSwitch {
            buttonIcon: "ev_shadow"
            text: Translation.tr("Transparency")
            checked: Config.options.appearance.transparency.enable
            onCheckedChanged: {
                Config.options.appearance.transparency.enable = checked;
            }
        }

        GlassPreview {
            Layout.fillWidth: true
        }
        ConfigSlider {
            visible: Config.options.appearance.transparency.enable && !Config.options.appearance.transparency.automatic
            buttonIcon: "opacity"
            text: Translation.tr("Glass strength")
            from: 0.4
            to: 0.95
            value: Config.options.appearance.transparency.glassOpacity
            onValueChanged: {
                Config.options.appearance.transparency.glassOpacity = value;
            }
        }
        ConfigSwitch {
            buttonIcon: "visibility"
            text: Translation.tr("More readable")
            checked: Config.options.appearance.transparency.moreReadable
            onCheckedChanged: {
                Config.options.appearance.transparency.moreReadable = checked;
            }
            StyledToolTip {
                text: Translation.tr("Makes panels nearly solid and brightens small text")
            }
        }
    }

    ContentSection {
        icon: "accessibility_new"
        title: Translation.tr("Comfort")

        ConfigSlider {
            buttonIcon: "format_size"
            text: Translation.tr("Text size")
            from: 0.9
            to: 1.25
            value: Config.options.appearance.textScale
            onValueChanged: {
                Config.options.appearance.textScale = Math.round(value * 20) / 20;
            }
        }
        ConfigSwitch {
            buttonIcon: "motion_photos_off"
            text: Translation.tr("Less motion")
            checked: Config.options.appearance.reduceMotion
            onCheckedChanged: {
                if (Config.options.appearance.reduceMotion === checked) return;
                Config.options.appearance.reduceMotion = checked;
                if (checked) HyprlandConfig.set("animations:enabled", 0);
                else HyprlandConfig.reset("animations:enabled");
            }
            StyledToolTip {
                text: Translation.tr("Turns off animations in the shell and for windows")
            }
        }
    }

    ContentSection {
        icon: "screenshot_monitor"
        title: Translation.tr("Screen")

        ContentSubsection {
            title: Translation.tr("Screen round corner")

            ConfigSelectionArray {
                currentValue: Config.options.appearance.fakeScreenRounding
                onSelected: newValue => {
                    Config.options.appearance.fakeScreenRounding = newValue;
                }
                options: [
                    {
                        displayName: Translation.tr("No"),
                        icon: "close",
                        value: 0
                    },
                    {
                        displayName: Translation.tr("Yes"),
                        icon: "check",
                        value: 1
                    },
                    {
                        displayName: Translation.tr("When not fullscreen"),
                        icon: "fullscreen_exit",
                        value: 2
                    }
                ]
            }
        }
    }

    NoticeBox {
        Layout.fillWidth: true
        text: Translation.tr('Not all options are available in this app. You can also edit the config file directly at %1.').arg(Directories.shellConfigPath)

        Item {
            Layout.fillWidth: true
        }
        RippleButtonWithIcon {
            id: copyPathButton
            property bool justCopied: false
            Layout.fillWidth: false
            buttonRadius: Appearance.rounding.small
            materialIcon: justCopied ? "check" : "content_copy"
            mainText: justCopied ? Translation.tr("Path copied") : Translation.tr("Copy path")
            onClicked: {
                copyPathButton.justCopied = true
                Quickshell.clipboardText = FileUtils.trimFileProtocol(`${Directories.config}/illogical-impulse/config.json`);
                revertTextTimer.restart();
            }
            colBackground: ColorUtils.transparentize(Appearance.colors.colPrimaryContainer)
            colBackgroundHover: Appearance.colors.colPrimaryContainerHover
            colRipple: Appearance.colors.colPrimaryContainerActive

            Timer {
                id: revertTextTimer
                interval: 1500
                onTriggered: {
                    copyPathButton.justCopied = false
                }
            }
        }
    }
}
