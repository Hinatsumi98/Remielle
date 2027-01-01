pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack
import qs.modules.ii.background.widgets.pack.lib

/**
 * The panel on the right: every widget there is, the options of the selected one, and how they all look.
 */
Rectangle {
    id: root
    required property Item view
    property string page: "widgets" // "widgets", "options" or "look"
    property string category: ""
    property string search: ""
    readonly property var shown: {
        const words = root.search.trim().toLowerCase();
        return [
            ...DesktopEdit.own.map(widget => ({ id: widget.id, name: widget.name, icon: widget.icon, category: "ii-hina", own: true })),
            ...PackCatalog.all
        ].filter(widget => words !== "" ? `${widget.name} ${widget.category} ${widget.about ?? ""}`.toLowerCase().includes(words) : root.category === "" || widget.category === root.category);
    }
    readonly property var one: DesktopEdit.chosen.length === 1 ? DesktopEdit.chosen[0] : null
    signal picked(var info)
    signal carried(var info, real x, real y)
    signal dropped(var info, real x, real y)
    signal dropCanceled
    signal close

    radius: Appearance.rounding.large
    color: Appearance.glass.toolbar
    border.width: 1
    border.color: Appearance.glass.border

    Component.onCompleted: PackBridge.previews = true
    Component.onDestruction: PackBridge.previews = false

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onWheel: event => event.accepted = true
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        RowLayout {
            spacing: 4
            Repeater {
                model: [["widgets", "widgets", Translation.tr("Widgets")], ["options", "tune", Translation.tr("Options")], ["look", "palette", Translation.tr("Look")]]
                delegate: SelectionGroupButton {
                    required property var modelData
                    required property int index
                    Layout.fillHeight: false
                    leftmost: index === 0
                    rightmost: index === 2
                    buttonIcon: modelData[1]
                    buttonText: modelData[2]
                    toggled: root.page === modelData[0]
                    onClicked: root.page = modelData[0]
                }
            }
            Item {
                Layout.fillWidth: true
            }
            IconToolbarButton {
                Layout.fillHeight: false
                implicitWidth: 36
                implicitHeight: 36
                text: "close"
                onClicked: root.close()
            }
        }

        // ---- Every widget ----
        ToolbarTextField {
            id: searchField
            visible: root.page === "widgets"
            Layout.fillWidth: true
            Layout.fillHeight: false
            implicitHeight: 40
            placeholderText: Translation.tr("Search %1 widgets").arg(PackCatalog.all.length + DesktopEdit.own.length)
            onTextChanged: root.search = text
            Keys.onEscapePressed: event => {
                if (text === "") return event.accepted = false;
                text = "";
            }
        }
        StyledFlickable {
            visible: root.page === "widgets" && root.search === ""
            Layout.fillWidth: true
            implicitHeight: 36
            contentWidth: chips.implicitWidth
            flickableDirection: Flickable.HorizontalFlick
            clip: true
            Row {
                id: chips
                spacing: 4
                Repeater {
                    model: ["", "ii-hina", ...PackCatalog.categories]
                    delegate: SelectionGroupButton {
                        required property string modelData
                        leftmost: true
                        rightmost: true
                        buttonText: modelData === "" ? Translation.tr("All") : modelData === "ii-hina" ? modelData : Translation.tr(modelData.charAt(0).toUpperCase() + modelData.slice(1))
                        toggled: root.category === modelData
                        onClicked: root.category = modelData
                    }
                }
            }
        }
        GridView {
            id: grid
            visible: root.page === "widgets"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: width / 2
            cellHeight: 168
            cacheBuffer: 200
            boundsBehavior: Flickable.StopAtBounds
            model: root.page === "widgets" ? root.shown : []
            delegate: Item {
                id: cell
                required property var modelData
                width: grid.cellWidth
                height: grid.cellHeight
                EditCard {
                    anchors.fill: parent
                    anchors.margins: 4
                    info: cell.modelData
                    view: root.view
                    onPicked: root.picked(cell.modelData)
                    onCarried: (x, y) => root.carried(cell.modelData, x, y)
                    onDropped: (x, y) => root.dropped(cell.modelData, x, y)
                    onDropCanceled: root.dropCanceled()
                }
            }
        }

        // ---- The selected one ----
        StyledFlickable {
            visible: root.page === "options"
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: options.implicitHeight
            clip: true
            ColumnLayout {
                id: options
                width: parent.width
                spacing: 8
                StyledText {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: root.one ? root.one.editName : DesktopEdit.chosen.length > 1 ? Translation.tr("%1 widgets selected").arg(DesktopEdit.chosen.length) : Translation.tr("Select a widget on the desktop to change it.")
                    font.pixelSize: root.one ? Appearance.font.pixelSize.larger : Appearance.font.pixelSize.normal
                    color: Appearance.colors.colOnLayer0
                }
                Loader {
                    id: packOptions
                    readonly property string widgetId: root.one && !DesktopEdit.isOwn(root.one.editKey) ? root.one.widgetId : ""
                    Layout.fillWidth: true
                    active: packOptions.widgetId !== ""
                    visible: packOptions.active
                    sourceComponent: ColumnLayout {
                        spacing: 4
                        ConfigSwitch {
                            buttonIcon: "lock"
                            text: Translation.tr("Also on the lock screen")
                            checked: PackConfig.onLockScreen(packOptions.widgetId)
                            onCheckedChanged: {
                                if (checked === PackConfig.onLockScreen(packOptions.widgetId)) return;
                                DesktopEdit.remember();
                                PackConfig.save(packOptions.widgetId, { lock: checked });
                            }
                        }
                        PackOptions {
                            Layout.fillWidth: true
                            widgetId: packOptions.widgetId
                            onAboutToChange: DesktopEdit.remember()
                        }
                        RippleButtonWithIcon {
                            Layout.topMargin: 6
                            materialIcon: "restart_alt"
                            mainText: Translation.tr("Back to how it was")
                            onClicked: {
                                DesktopEdit.remember();
                                const info = PackCatalog.byId[PackConfig.kind(packOptions.widgetId)];
                                PackConfig.reset(info.options ?? info.id);
                            }
                        }
                    }
                }
                RippleButtonWithIcon {
                    visible: root.one !== null && DesktopEdit.isOwn(root.one.editKey)
                    materialIcon: "settings"
                    mainText: Translation.tr("Its options are in Settings")
                    onClicked: {
                        DesktopEdit.active = false;
                        Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("settings.qml")]);
                    }
                }
            }
        }

        // ---- All of them ----
        StyledFlickable {
            visible: root.page === "look"
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: look.implicitHeight
            clip: true
            PackLook {
                id: look
                width: parent.width
            }
        }
    }
}
