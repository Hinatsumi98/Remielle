pragma ComponentBehavior: Bound

import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io

Item {
    id: root

    signal closeRequested()
    signal applyRequested(string themeId, string wallpaperId)

    readonly property int columns: 2
    readonly property real dialogPadding: 24
    readonly property real cardSpacing: 16
    readonly property real dialogWidth: Math.min(width - 140, 1080)
    readonly property real cardWidth: Math.floor((dialogWidth - dialogPadding * 2 - cardSpacing * (columns - 1)) / columns)
    readonly property real cardHeight: Math.round(cardWidth * 9 / 16)
    property var options: []
    property int selectedIndex: 0

    focus: true

    function moveSelection(delta) {
        const count = root.options.length;
        if (count === 0) return;
        root.selectedIndex = (root.selectedIndex + delta + count) % count;
    }

    function activateSelection() {
        if (root.selectedIndex < 0 || root.selectedIndex >= root.options.length) return;
        const option = root.options[root.selectedIndex];
        root.applyRequested(option.themeId, option.wallpaperId);
    }

    Process {
        id: optionsProcess
        command: ["bash", FileUtils.trimFileProtocol(`${Directories.config}/theme-switcher/list-options.sh`)]
        stdout: StdioCollector {
            id: optionsOutput
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(optionsOutput.text);
                    root.options = Array.isArray(parsed) ? parsed : [];
                    const activeIndex = root.options.findIndex(option => option.active);
                    root.selectedIndex = activeIndex >= 0 ? activeIndex : 0;
                } catch (error) {
                    console.warn("[ThemeSelector] Failed to load options:", error);
                    root.options = [];
                }
            }
        }
    }

    Component.onCompleted: {
        optionsProcess.running = true;
        root.forceActiveFocus();
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Escape) {
            root.closeRequested();
            event.accepted = true;
        } else if (event.key === Qt.Key_Left) {
            root.moveSelection(-1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Right) {
            root.moveSelection(1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Tab) {
            root.moveSelection((event.modifiers & Qt.ShiftModifier) ? -1 : 1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Backtab) {
            root.moveSelection(-1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.activateSelection();
            event.accepted = true;
        }
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: ColorUtils.applyAlpha(Appearance.colors.colScrim, 0.62)

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: root.closeRequested()
        }
    }

    StyledRectangularShadow {
        target: dialog
    }

    Rectangle {
        id: dialog
        anchors.centerIn: parent
        width: root.dialogWidth
        height: dialogColumn.implicitHeight + root.dialogPadding * 2
        color: Appearance.colors.colLayer0
        border.width: 1
        border.color: Appearance.colors.colLayer0Border
        radius: Appearance.rounding.windowRounding

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        ColumnLayout {
            id: dialogColumn
            x: root.dialogPadding
            y: root.dialogPadding
            width: dialog.width - root.dialogPadding * 2
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    implicitWidth: 42
                    implicitHeight: 42
                    radius: Appearance.rounding.full
                    color: Appearance.colors.colPrimaryContainer

                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: "palette"
                        iconSize: 24
                        fill: 1
                        color: Appearance.colors.colOnPrimaryContainer
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    StyledText {
                        text: Translation.tr("Theme selector")
                        color: Appearance.colors.colOnLayer0
                        font {
                            pixelSize: Appearance.font.pixelSize.huge
                            weight: Font.DemiBold
                        }
                    }
                    StyledText {
                        text: Translation.tr("Choose a theme background")
                        color: Appearance.colors.colSubtext
                        font.pixelSize: Appearance.font.pixelSize.smallie
                    }
                }

                RippleButton {
                    implicitWidth: 38
                    implicitHeight: 38
                    buttonRadius: Appearance.rounding.full
                    colBackground: Appearance.colors.colLayer1
                    colBackgroundHover: Appearance.colors.colLayer1Hover
                    onClicked: root.closeRequested()

                    contentItem: MaterialSymbol {
                        anchors.centerIn: parent
                        horizontalAlignment: Text.AlignHCenter
                        text: "close"
                        iconSize: 20
                        color: Appearance.colors.colOnLayer1
                    }
                }
            }

            GridLayout {
                visible: root.options.length > 0
                Layout.fillWidth: true
                columns: root.columns
                columnSpacing: root.cardSpacing
                rowSpacing: root.cardSpacing

                Repeater {
                    model: root.options

                    delegate: Rectangle {
                        id: card

                        required property var modelData
                        required property int index

                        readonly property bool selected: root.selectedIndex === card.index
                        readonly property bool active: card.modelData.active === true

                        Layout.preferredWidth: root.cardWidth
                        Layout.preferredHeight: root.cardHeight
                        radius: Appearance.rounding.normal
                        color: Appearance.colors.colLayer1
                        scale: mouseArea.containsMouse ? 1.018 : 1.0

                        Behavior on scale {
                            NumberAnimation {
                                duration: 140
                                easing.type: Easing.OutCubic
                            }
                        }

                        Item {
                            id: imageClip
                            anchors.fill: parent
                            layer.enabled: true
                            layer.effect: OpacityMask {
                                maskSource: Rectangle {
                                    width: imageClip.width
                                    height: imageClip.height
                                    radius: card.radius
                                }
                            }

                            StyledImage {
                                anchors.fill: parent
                                source: card.modelData.sourcePath
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                                cache: true
                            }

                            Rectangle {
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    bottom: parent.bottom
                                }
                                height: parent.height * 0.62
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0) }
                                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.82) }
                                }
                            }
                        }

                        Rectangle {
                            anchors {
                                top: parent.top
                                left: parent.left
                                margins: 14
                            }
                            implicitWidth: 34
                            implicitHeight: 34
                            radius: Appearance.rounding.full
                            color: ColorUtils.applyAlpha(Appearance.colors.colLayer0, 0.82)
                            border.width: 1
                            border.color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.45)

                            StyledText {
                                anchors.centerIn: parent
                                text: card.modelData.icon
                                color: Appearance.colors.colPrimary
                                font.pixelSize: Appearance.font.pixelSize.small
                            }
                        }

                        Rectangle {
                            visible: card.active
                            anchors {
                                top: parent.top
                                right: parent.right
                                margins: 14
                            }
                            height: 30
                            width: activeRow.implicitWidth + 18
                            radius: Appearance.rounding.full
                            color: Appearance.colors.colPrimary

                            RowLayout {
                                id: activeRow
                                anchors.centerIn: parent
                                spacing: 4

                                MaterialSymbol {
                                    text: "check"
                                    iconSize: 16
                                    fill: 1
                                    color: Appearance.colors.colOnPrimary
                                }
                                StyledText {
                                    text: Translation.tr("Active")
                                    color: Appearance.colors.colOnPrimary
                                    font {
                                        pixelSize: Appearance.font.pixelSize.smaller
                                        weight: Font.DemiBold
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            anchors {
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom
                                margins: 18
                            }
                            spacing: 2

                            StyledText {
                                Layout.fillWidth: true
                                text: card.modelData.themeName
                                color: "#ffffff"
                                elide: Text.ElideRight
                                font {
                                    pixelSize: Appearance.font.pixelSize.huge
                                    weight: Font.DemiBold
                                }
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: card.modelData.wallpaperLabel
                                color: Qt.rgba(1, 1, 1, 0.82)
                                elide: Text.ElideRight
                                font.pixelSize: Appearance.font.pixelSize.smallie
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: "transparent"
                            radius: card.radius
                            border.width: card.selected ? 3 : (card.active ? 2 : 1)
                            border.color: card.selected
                                ? Appearance.colors.colPrimary
                                : (card.active
                                    ? ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.75)
                                    : ColorUtils.applyAlpha(Appearance.colors.colOnLayer0, 0.25))
                        }

                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton
                            onEntered: root.selectedIndex = card.index
                            onClicked: root.applyRequested(card.modelData.themeId, card.modelData.wallpaperId)
                        }
                    }
                }
            }

            StyledText {
                visible: root.options.length === 0
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Translation.tr("No bundled themes found")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.small
            }
        }
    }
}
