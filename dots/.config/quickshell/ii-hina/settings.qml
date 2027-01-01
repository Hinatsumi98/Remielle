//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

// Adjust this to make the app smaller or larger
//@ pragma Env QT_SCALE_FACTOR=1

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions as CF
import qs.modules.ii.background.widgets.pack
import qs.modules.ii.background.widgets.pack.lib

ApplicationWindow {
    id: root
    property string firstRunFilePath: CF.FileUtils.trimFileProtocol(`${Directories.state}/user/first_run.txt`)
    property string firstRunFileContent: "This file is just here to confirm you've been greeted :>"
    property real contentPadding: 10
    property bool showNextTime: false
    property var pages: [
        {
            name: Translation.tr("Quick"),
            icon: "instant_mix",
            component: "modules/settings/QuickConfig.qml"
        },
        {
            name: Translation.tr("General"),
            icon: "browse",
            component: "modules/settings/GeneralConfig.qml"
        },
        {
            name: Translation.tr("Bar"),
            icon: "toast",
            iconRotation: 180,
            component: "modules/settings/BarConfig.qml"
        },
        {
            name: Translation.tr("Background"),
            icon: "texture",
            component: "modules/settings/BackgroundConfig.qml"
        },
        {
            name: Translation.tr("Widgets"),
            icon: "widgets",
            component: "modules/settings/WidgetsConfig.qml"
        },
        {
            name: Translation.tr("Windows"),
            icon: "select_window",
            component: "modules/settings/WindowsConfig.qml"
        },
        {
            name: Translation.tr("Interface"),
            icon: "bottom_app_bar",
            component: "modules/settings/InterfaceConfig.qml"
        },
        {
            name: Translation.tr("Toggles"),
            icon: "toggle_on",
            component: "modules/settings/TogglesConfig.qml"
        },
        {
            name: Translation.tr("Scenes"),
            icon: "theater_comedy",
            component: "modules/settings/ScenesConfig.qml"
        },
        {
            name: Translation.tr("Services"),
            icon: "settings",
            component: "modules/settings/ServicesConfig.qml"
        },
        {
            name: Translation.tr("Maintenance"),
            icon: "build",
            component: "modules/settings/MaintenanceConfig.qml"
        },
        {
            name: Translation.tr("About"),
            icon: "info",
            component: "modules/settings/About.qml"
        }
    ]
    property int currentPage: 0
    readonly property bool compactTabs: root.width < 900

    visible: true
    onClosing: Qt.quit()
    title: "ii-hina Settings"

    Component.onCompleted: {
        Config.readWriteDelay = 0 // Settings app always only sets one var at a time so delay isn't needed
    }

    minimumWidth: 750
    minimumHeight: 500
    width: 1100
    height: 750
    color: CF.ColorUtils.applyAlpha(Appearance.m3colors.m3background, 0.42)

    // Ambient tinted backdrop so the frosted surfaces have depth.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.09)
            }
            GradientStop {
                position: 0.42
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: CF.ColorUtils.applyAlpha(Appearance.colors.colTertiary, 0.08)
            }
        }
    }

    GlassSheen {
        anchors.fill: parent
        radius: 0
        opacity: 0.55
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: contentPadding
        }
        spacing: 8
        focus: true

        Keys.onPressed: (event) => {
            if (event.modifiers === Qt.ControlModifier) {
                if (event.key === Qt.Key_PageDown) {
                    root.currentPage = Math.min(root.currentPage + 1, root.pages.length - 1)
                    event.accepted = true;
                }
                else if (event.key === Qt.Key_PageUp) {
                    root.currentPage = Math.max(root.currentPage - 1, 0)
                    event.accepted = true;
                }
                else if (event.key === Qt.Key_Tab) {
                    root.currentPage = (root.currentPage + 1) % root.pages.length;
                    event.accepted = true;
                }
                else if (event.key === Qt.Key_Backtab) {
                    root.currentPage = (root.currentPage - 1 + root.pages.length) % root.pages.length;
                    event.accepted = true;
                }
            }
        }

        Item { // Titlebar
            id: titlebar
            visible: Config.options?.windows.showTitlebar
            Layout.fillWidth: true
            Layout.fillHeight: false
            implicitHeight: Math.max(titleText.implicitHeight, windowControlsRow.implicitHeight)

            RowLayout {
                id: titleText
                anchors {
                    left: Config.options.windows.centerTitle ? undefined : parent.left
                    horizontalCenter: Config.options.windows.centerTitle ? parent.horizontalCenter : undefined
                    verticalCenter: parent.verticalCenter
                    leftMargin: 4
                }
                spacing: 10

                Rectangle {
                    implicitWidth: 32
                    implicitHeight: 32
                    radius: Appearance.rounding.small
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.26) }
                        GradientStop { position: 1.0; color: CF.ColorUtils.applyAlpha(Appearance.colors.colTertiary, 0.12) }
                    }
                    border.width: 1
                    border.color: Appearance.glass.settingsBorder

                    CustomIcon {
                        anchors.centerIn: parent
                        source: "ii-hina-symbolic"
                        colorize: true
                        color: Appearance.colors.colPrimary
                        width: 20
                        height: 20
                    }
                }

                StyledText {
                    color: Appearance.colors.colOnLayer0
                    text: Translation.tr("ii-hina Settings")
                    font {
                        family: Appearance.font.family.title
                        pixelSize: Appearance.font.pixelSize.title
                        variableAxes: Appearance.font.variableAxes.title
                    }
                }
            }

            RowLayout { // Window controls row
                id: windowControlsRow
                anchors {
                    verticalCenter: parent.verticalCenter
                    right: parent.right
                }
                spacing: 4

                RippleButton {
                    implicitWidth: 34
                    implicitHeight: 34
                    buttonRadius: Appearance.rounding.full
                    colBackground: Appearance.glass.settingsTile
                    colBackgroundHover: Appearance.glass.settingsTileHover
                    colBorder: Appearance.glass.settingsBorderSoft
                    colBorderHover: Appearance.glass.settingsBorder
                    colBorderWidth: 1
                    colRipple: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.18)
                    onClicked: root.close()
                    contentItem: MaterialSymbol {
                        anchors.centerIn: parent
                        horizontalAlignment: Text.AlignHCenter
                        text: "close"
                        iconSize: 20
                        color: Appearance.colors.colOnLayer0
                    }
                }
            }
        }

        // Top navigation shelf with little glass bar tabs.
        Rectangle {
            id: navBar
            Layout.fillWidth: true
            implicitHeight: 50
            radius: Appearance.rounding.large
            gradient: Gradient {
                GradientStop { position: 0.0; color: Appearance.glass.settingsCardTop }
                GradientStop { position: 0.46; color: Appearance.glass.settingsCard }
                GradientStop { position: 1.0; color: Appearance.glass.settingsCardBottom }
            }
            border.width: 1
            border.color: Appearance.glass.settingsBorder
            clip: true

            GlassSheen {
                anchors.fill: parent
                radius: parent.radius
                opacity: 0.78
            }

            Rectangle {
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    topMargin: 1
                    leftMargin: parent.radius
                    rightMargin: parent.radius
                }
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.25; color: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.45) }
                    GradientStop { position: 0.70; color: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.35) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            Flickable {
                id: navFlick
                anchors {
                    fill: parent
                    leftMargin: 10
                    rightMargin: 10
                    topMargin: 8
                    bottomMargin: 8
                }
                contentWidth: navRow.width
                contentHeight: navRow.height
                clip: true
                interactive: contentWidth > width
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick

                RowLayout {
                    id: navRow
                    width: implicitWidth
                    height: implicitHeight
                    spacing: 5
                    x: Math.max(0, (navFlick.width - width) / 2)
                    y: Math.max(0, (navFlick.height - height) / 2)

                    Repeater {
                        model: root.pages
                        delegate: RippleButton {
                            id: navTab
                            required property int index
                            required property var modelData
                            readonly property bool active: root.currentPage === index

                            toggled: active
                            implicitHeight: 32
                            implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
                            leftPadding: 10
                            rightPadding: 11
                            topPadding: 0
                            bottomPadding: 0
                            buttonRadius: Appearance.rounding.full
                            colBackground: Appearance.glass.settingsTile
                            colBackgroundHover: Appearance.glass.settingsTileHover
                            colBackgroundToggled: Appearance.glass.settingsTileSelected
                            colBackgroundToggledHover: Appearance.glass.settingsTileSelectedHover
                            colBorder: active ? Appearance.glass.settingsBorderStrong : Appearance.glass.settingsBorderSoft
                            colBorderHover: active ? Appearance.colors.colPrimary : Appearance.glass.settingsBorder
                            colBorderWidth: 1
                            colRipple: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.16)
                            colRippleToggled: CF.ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.22)

                            onClicked: root.currentPage = index

                            StyledToolTip {
                                text: modelData.name
                            }

                            contentItem: RowLayout {
                                spacing: 5

                                MaterialSymbol {
                                    text: navTab.modelData.icon
                                    rotation: navTab.modelData.iconRotation || 0
                                    iconSize: 17
                                    fill: navTab.active ? 1 : 0
                                    color: navTab.active ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                                }

                                StyledText {
                                    visible: !root.compactTabs
                                    text: navTab.modelData.name
                                    font.pixelSize: 13
                                    font.weight: navTab.active ? Font.DemiBold : Font.Medium
                                    color: navTab.active ? Appearance.colors.colOnLayer0 : Appearance.colors.colOnLayer1
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle { // Content container
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Appearance.rounding.large
            gradient: Gradient {
                GradientStop { position: 0.0; color: Appearance.glass.settingsPaneTop }
                GradientStop { position: 0.46; color: Appearance.glass.settingsPane }
                GradientStop { position: 1.0; color: Appearance.glass.settingsPaneBottom }
            }
            border.width: 1
            border.color: Appearance.glass.settingsBorder
            clip: true

            GlassSheen {
                anchors.fill: parent
                radius: parent.radius
                opacity: 0.55
            }

            Loader {
                id: pageLoader
                anchors.fill: parent
                opacity: 1.0

                active: Config.ready
                Component.onCompleted: {
                    source = root.pages[root.currentPage].component
                }

                Connections {
                    target: root
                    function onCurrentPageChanged() {
                        switchAnim.complete();
                        switchAnim.start();
                    }
                }

                SequentialAnimation {
                    id: switchAnim

                    NumberAnimation {
                        target: pageLoader
                        properties: "opacity"
                        from: 1
                        to: 0
                        duration: 100
                        easing.type: Appearance.animation.elementMoveExit.type
                        easing.bezierCurve: Appearance.animationCurves.emphasizedFirstHalf
                    }
                    ParallelAnimation {
                        PropertyAction {
                            target: pageLoader
                            property: "source"
                            value: root.pages[root.currentPage].component
                        }
                        PropertyAction {
                            target: pageLoader
                            property: "anchors.topMargin"
                            value: 20
                        }
                    }
                    ParallelAnimation {
                        NumberAnimation {
                            target: pageLoader
                            properties: "opacity"
                            from: 0
                            to: 1
                            duration: 200
                            easing.type: Appearance.animation.elementMoveEnter.type
                            easing.bezierCurve: Appearance.animationCurves.emphasizedLastHalf
                        }
                        NumberAnimation {
                            target: pageLoader
                            properties: "anchors.topMargin"
                            to: 0
                            duration: 200
                            easing.type: Appearance.animation.elementMoveEnter.type
                            easing.bezierCurve: Appearance.animationCurves.emphasizedLastHalf
                        }
                    }
                }
            }
        }
    }
}
