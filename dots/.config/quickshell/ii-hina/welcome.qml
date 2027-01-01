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
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

ApplicationWindow {
    id: root
    property string firstRunFilePath: FileUtils.trimFileProtocol(`${Directories.state}/user/first_run.txt`)
    property string firstRunFileContent: "This file is just here to confirm you've been greeted :>"
    property real contentPadding: 8
    property bool showNextTime: false
    property int step: 0
    readonly property var steps: [
        { title: Translation.tr("Hi there! First things first..."), page: startPage },
        { title: Translation.tr("Make it yours"), page: lookPage },
        { title: Translation.tr("The sidebars"), page: sidebarPage },
        { title: Translation.tr("Turn on what you like"), page: optionsPage },
        { title: Translation.tr("Good to know"), page: shortcutPage }
    ]
    visible: true
    onClosing: {
        Quickshell.execDetached(["notify-send", Translation.tr("Welcome app"), Translation.tr("Enjoy! You can reopen the welcome app any time with <tt>Super+Shift+Alt+/</tt>. To open the settings app, hit <tt>Super+I</tt>"), "-a", "Shell"]);
        Qt.quit();
    }
    title: Translation.tr("ii-hina Welcome")

    Component.onCompleted: {
        Config.readWriteDelay = 0 // Welcome app always only sets one var at a time so delay isn't needed
    }

    minimumWidth: 600
    minimumHeight: 400
    width: 900
    height: 650
    color: ColorUtils.applyAlpha(Appearance.m3colors.m3background, 0.56)

    GlassSheen {
        anchors.fill: parent
        radius: 0
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: contentPadding
        }

        Item {
            // Titlebar
            visible: Config.options?.windows.showTitlebar
            Layout.fillWidth: true
            implicitHeight: Math.max(welcomeText.implicitHeight, windowControlsRow.implicitHeight)
            StyledText {
                id: welcomeText
                anchors {
                    left: Config.options.windows.centerTitle ? undefined : parent.left
                    horizontalCenter: Config.options.windows.centerTitle ? parent.horizontalCenter : undefined
                    verticalCenter: parent.verticalCenter
                    leftMargin: 12
                }
                color: Appearance.colors.colOnLayer0
                text: root.steps[root.step].title
                font {
                    family: Appearance.font.family.title
                    pixelSize: Appearance.font.pixelSize.title
                    variableAxes: Appearance.font.variableAxes.title
                }
            }
            RowLayout { // Window controls row
                id: windowControlsRow
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                StyledText {
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    text: Translation.tr("Show next time")
                }
                StyledSwitch {
                    id: showNextTimeSwitch
                    checked: root.showNextTime
                    scale: 0.6
                    Layout.alignment: Qt.AlignVCenter
                    onCheckedChanged: {
                        if (checked) {
                            Quickshell.execDetached(["rm", root.firstRunFilePath]);
                        } else {
                            Quickshell.execDetached(["bash", "-c", `echo '${StringUtils.shellSingleQuoteEscape(root.firstRunFileContent)}' > '${StringUtils.shellSingleQuoteEscape(root.firstRunFilePath)}'`]);
                        }
                    }
                }
                RippleButton {
                    buttonRadius: Appearance.rounding.full
                    implicitWidth: 35
                    implicitHeight: 35
                    onClicked: root.close()
                    contentItem: MaterialSymbol {
                        anchors.centerIn: parent
                        horizontalAlignment: Text.AlignHCenter
                        text: "close"
                        iconSize: 20
                    }

                    StyledToolTip {
                        text: Translation.tr("Tip: Close a window with Super+Q")
                    }
                }
            }
        }

        Rectangle {
            // Content container
            color: Appearance.glass.panelSoft
            border.width: 1
            border.color: Appearance.glass.border
            radius: Appearance.rounding.windowRounding - root.contentPadding
            Layout.fillWidth: true
            Layout.fillHeight: true

            GlassSheen {
                anchors.fill: parent
                radius: parent.radius
            }

            Loader {
                anchors.fill: parent
                sourceComponent: root.steps[root.step].page
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 4
            spacing: 8
            RippleButtonWithIcon {
                opacity: root.step > 0 ? 1 : 0
                enabled: root.step > 0
                materialIcon: "arrow_back"
                mainText: Translation.tr("Back")
                onClicked: root.step--
            }
            Item {
                Layout.fillWidth: true
            }
            Repeater {
                model: root.steps.length
                delegate: Rectangle {
                    required property int index
                    implicitWidth: index === root.step ? 22 : 8
                    implicitHeight: 8
                    radius: 4
                    color: index === root.step ? Appearance.colors.colPrimary : Appearance.glass.borderStrong
                }
            }
            Item {
                Layout.fillWidth: true
            }
            RippleButtonWithIcon {
                readonly property bool last: root.step === root.steps.length - 1
                materialIcon: last ? "check" : "arrow_forward"
                mainText: last ? Translation.tr("Done") : Translation.tr("Next")
                onClicked: last ? root.close() : root.step++
            }
        }
    }

    Component {
        id: startPage
        ContentPage {
            forceWidth: true
            baseWidth: 700
            ContentSection {
                Layout.fillWidth: true
                icon: "language"
                title: Translation.tr("Language")

                ContentSubsection {
                    title: Translation.tr("Select language")
                    ConfigSelectionArray {
                        id: languageSelector
                        currentValue: Config.options.language.ui
                        onSelected: newValue => {
                            Config.options.language.ui = newValue;
                        }
                        options: [
                            {
                                displayName: Translation.tr("Auto (System)"),
                                value: "auto"
                            },
                            ...Translation.allAvailableLanguages.map(lang => {
                                return {
                                    displayName: lang,
                                    value: lang
                                };
                            })]
                    }
                }
            }

            ContentSection {
                icon: "screenshot_monitor"
                title: Translation.tr("Bar")

                ConfigRow {
                    ContentSubsection {
                        title: Translation.tr("Bar position")
                        ConfigSelectionArray {
                            currentValue: (Config.options.bar.bottom ? 1 : 0) | (Config.options.bar.vertical ? 2 : 0)
                            onSelected: newValue => {
                                Config.options.bar.bottom = (newValue & 1) !== 0;
                                Config.options.bar.vertical = (newValue & 2) !== 0;
                            }
                            options: [
                                {
                                    displayName: Translation.tr("Top"),
                                    icon: "arrow_upward",
                                    value: 0 // bottom: false, vertical: false
                                },
                                {
                                    displayName: Translation.tr("Left"),
                                    icon: "arrow_back",
                                    value: 2 // bottom: false, vertical: true
                                },
                                {
                                    displayName: Translation.tr("Bottom"),
                                    icon: "arrow_downward",
                                    value: 1 // bottom: true, vertical: false
                                },
                                {
                                    displayName: Translation.tr("Right"),
                                    icon: "arrow_forward",
                                    value: 3 // bottom: true, vertical: true
                                }
                            ]
                        }
                    }
                    ContentSubsection {
                        title: Translation.tr("Bar style")

                        ConfigSelectionArray {
                            currentValue: Config.options.bar.cornerStyle
                            onSelected: newValue => {
                                Config.options.bar.cornerStyle = newValue; // Update local copy
                            }
                            options: [
                                {
                                    displayName: Translation.tr("Hug"),
                                    icon: "line_curve",
                                    value: 0
                                },
                                {
                                    displayName: Translation.tr("Float"),
                                    icon: "page_header",
                                    value: 1
                                },
                                {
                                    displayName: Translation.tr("Rect"),
                                    icon: "toolbar",
                                    value: 2
                                }
                            ]
                        }
                    }
                }
            }
        }
    }

    Component {
        id: lookPage
        ContentPage {
            forceWidth: true
            baseWidth: 700
            ContentSection {
                icon: "format_paint"
                title: Translation.tr("Style & wallpaper")

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    RippleButtonWithIcon {
                        materialIcon: "wallpaper"
                        StyledToolTip {
                            text: Translation.tr("Pick wallpaper image on your system")
                        }
                        onClicked: {
                            Quickshell.execDetached([`${Directories.wallpaperSwitchScriptPath}`]);
                        }
                        mainContentComponent: Component {
                            RowLayout {
                                spacing: 10
                                StyledText {
                                    font.pixelSize: Appearance.font.pixelSize.small
                                    text: Translation.tr("Choose file")
                                    color: Appearance.colors.colOnSecondaryContainer
                                }
                                RowLayout {
                                    spacing: 3
                                    KeyboardKey {
                                        key: "Ctrl"
                                    }
                                    KeyboardKey {
                                        key: "󰖳"
                                    }
                                    StyledText {
                                        Layout.alignment: Qt.AlignVCenter
                                        text: "+"
                                    }
                                    KeyboardKey {
                                        key: "T"
                                    }
                                }
                            }
                        }
                    }
                }

                PaletteStylePicker {
                    Layout.fillWidth: true
                }

                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Appearance.colors.colSubtext
                    text: Translation.tr("The colors of the shell and your apps follow the wallpaper. Images in the sidebar can also become your wallpaper with a right-click.")
                }
            }
        }
    }

    Component {
        id: sidebarPage
        ContentPage {
            forceWidth: true
            baseWidth: 700
            ContentSection {
                icon: "side_navigation"
                title: Translation.tr("Left sidebar")

                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Appearance.colors.colOnLayer1
                    text: Translation.tr("Danbooru: search art, save favorites, set pictures as wallpaper. It shows safe images unless you change that.")
                }
                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Appearance.colors.colOnLayer1
                    text: Translation.tr("Translator: translate text while you type.")
                }
                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Appearance.colors.colOnLayer1
                    text: Translation.tr("Wallpaper: find wallpapers on Wallhaven or Konachan.")
                }
                RippleButtonWithIcon {
                    materialIcon: "left_panel_open"
                    mainText: Translation.tr("Open it (Super+A)")
                    onClicked: Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "sidebarLeft", "toggle"])
                }
            }

            ContentSection {
                icon: "right_panel_open"
                title: Translation.tr("Right sidebar")

                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Appearance.colors.colOnLayer1
                    text: Translation.tr("Quick toggles, scenes, notifications, calendar, to-do list and timer. The pencil at the top lets you rearrange the toggles, and the Updates tile installs new versions of ii-hina.")
                }
                RippleButtonWithIcon {
                    materialIcon: "right_panel_open"
                    mainText: Translation.tr("Open it (Super+N)")
                    onClicked: Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "sidebarRight", "toggle"])
                }
            }
        }
    }

    Component {
        id: optionsPage
        ContentPage {
            forceWidth: true
            baseWidth: 700
            ContentSection {
                icon: "tune"
                title: Translation.tr("Optional features")

                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: Appearance.colors.colOnLayer1
                    text: Translation.tr("All of these can be changed later in Settings.")
                }
                ConfigSwitch {
                    buttonIcon: "lyrics"
                    text: Translation.tr("Synced lyrics (sends song titles to lyrics sites)")
                    checked: Config.options.media.lyrics.enable
                    onCheckedChanged: {
                        Config.options.media.lyrics.enable = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "cruelty_free"
                    text: Translation.tr("A companion on the desktop")
                    checked: Config.options.background.widgets.companion.enable
                    onCheckedChanged: {
                        Config.options.background.widgets.companion.enable = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "slideshow"
                    text: Translation.tr("Change the wallpaper every hour")
                    checked: Config.options.background.rotation.enable
                    onCheckedChanged: {
                        Config.options.background.rotation.enable = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "theater_comedy"
                    text: Translation.tr("Scene buttons in the right sidebar")
                    checked: Config.options.scenes.showInSidebar
                    onCheckedChanged: {
                        Config.options.scenes.showInSidebar = checked;
                    }
                }
            }
        }
    }

    Component {
        id: shortcutPage
        ContentPage {
            forceWidth: true
            baseWidth: 700
            ContentSection {
                icon: "keyboard"
                title: Translation.tr("Main shortcuts")

                Repeater {
                    model: [
                        { keys: ["󰖳"], text: Translation.tr("Search apps, files and more") },
                        { keys: ["󰖳", "/"], text: Translation.tr("All shortcuts") },
                        { keys: ["󰖳", "A"], text: Translation.tr("Left sidebar") },
                        { keys: ["󰖳", "N"], text: Translation.tr("Right sidebar") },
                        { keys: ["󰖳", "T"], text: Translation.tr("Terminal") },
                        { keys: ["󰖳", "Q"], text: Translation.tr("Close the window") },
                        { keys: ["󰖳", "V"], text: Translation.tr("Clipboard history") },
                        { keys: ["󰖳", "Shift", "S"], text: Translation.tr("Copy a part of the screen") },
                        { keys: ["󰖳", "Print"], text: Translation.tr("Recent saved screenshots") },
                        { keys: ["Ctrl", "󰖳", "T"], text: Translation.tr("Change the wallpaper") },
                        { keys: ["󰖳", "I"], text: Translation.tr("Settings") }
                    ]
                    delegate: RowLayout {
                        id: shortcut
                        required property var modelData
                        Layout.fillWidth: true
                        StyledText {
                            Layout.fillWidth: true
                            color: Appearance.colors.colOnLayer1
                            text: shortcut.modelData.text
                        }
                        Repeater {
                            model: shortcut.modelData.keys
                            delegate: KeyboardKey {
                                required property string modelData
                                key: modelData
                            }
                        }
                    }
                }
            }

            ContentSection {
                icon: "monitoring"
                title: Translation.tr("Links")

                Flow {
                    Layout.fillWidth: true
                    spacing: 5

                    RippleButtonWithIcon {
                        nerdIcon: "󰊤"
                        mainText: Translation.tr("GitHub")
                        onClicked: {
                            Qt.openUrlExternally("https://github.com/Hinatsumi98/ii-hina");
                        }
                    }
                    RippleButtonWithIcon {
                        materialIcon: "favorite"
                        mainText: "Upstream (ii)"
                        onClicked: {
                            Qt.openUrlExternally("https://github.com/end-4/dots-hyprland");
                        }
                    }
                }
            }
        }
    }
}
