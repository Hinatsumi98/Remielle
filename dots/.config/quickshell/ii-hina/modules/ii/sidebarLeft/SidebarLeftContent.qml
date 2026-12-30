import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Qt.labs.synchronizer

Item {
    id: root
    required property var scopeRoot
    property int sidebarPadding: 10
    anchors.fill: parent
    property bool translatorEnabled: Config.options.sidebar.translator.enable
    property bool danbooruEnabled: Config.options.sidebar.booru.enable
    property bool wallpaperEnabled: Config.options.sidebar.wallpaper.enable
    property var tabButtonList: [
        ...(root.danbooruEnabled ? [{"type": "danbooru", "icon": "bookmark_heart", "name": Translation.tr("Danbooru")}] : []),
        ...(root.translatorEnabled ? [{"type": "translator", "icon": "translate", "name": Translation.tr("Translator")}] : []),
        ...(root.wallpaperEnabled ? [{"type": "wallpaper", "icon": "wallpaper", "name": Translation.tr("Wallpaper")}] : [])
    ]
    property int tabCount: swipeView.count

    function focusActiveItem() {
        swipeView.currentItem.forceActiveFocus()
    }

    // Frosted reflection over the sidebar's outer glass background.
    GlassSheen {
        anchors.fill: parent
        radius: Appearance.rounding.screenRounding - Appearance.sizes.hyprlandGapsOut + 1
    }

    Keys.onPressed: (event) => {
        if (event.modifiers === Qt.ControlModifier) {
            if (event.key === Qt.Key_PageDown) {
                swipeView.incrementCurrentIndex()
                event.accepted = true;
            }
            else if (event.key === Qt.Key_PageUp) {
                swipeView.decrementCurrentIndex()
                event.accepted = true;
            }
        }
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: sidebarPadding
        }
        spacing: sidebarPadding

        Toolbar {
            visible: tabButtonList.length > 0
            Layout.alignment: Qt.AlignHCenter
            enableShadow: false
            ToolbarTabBar {
                id: tabBar
                Layout.alignment: Qt.AlignHCenter
                tabButtonList: root.tabButtonList

                Synchronizer on currentIndex {
                    property alias source: swipeView.currentIndex
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitWidth: swipeView.implicitWidth
            implicitHeight: swipeView.implicitHeight
            radius: Appearance.rounding.normal
            color: Appearance.colors.colLayer1

            SwipeView { // Content pages
                id: swipeView
                anchors.fill: parent
                spacing: 10

                clip: true
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: swipeView.width
                        height: swipeView.height
                        radius: Appearance.rounding.small
                    }
                }

                // The repeater owns the pages. Parentless createObject() pages in a binding
                // leak on every re-evaluation and get garbage collected while still connected.
                Repeater {
                    // Not a ScriptModel: with a DelegateChooser it drops the wrong page
                    // when a middle entry is removed.
                    model: root.tabButtonList
                    delegate: DelegateChooser {
                        role: "type"
                        DelegateChoice { roleValue: "danbooru"; Danbooru {} }
                        DelegateChoice { roleValue: "translator"; Translator {} }
                        DelegateChoice { roleValue: "wallpaper"; Wallpaper {} }
                    }
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: root.tabButtonList.length === 0
                text: Translation.tr("Enjoy your empty sidebar...")
                color: Appearance.colors.colSubtext
            }
        }
    }
}
