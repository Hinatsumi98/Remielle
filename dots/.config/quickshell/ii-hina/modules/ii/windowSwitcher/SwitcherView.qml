pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

FocusScope {
    id: root
    property var windows: []
    property int index: 0
    property real maxWidth: 1200
    property real maxHeight: 800
    readonly property int cardWidth: 220
    readonly property int columns: Math.max(1, Math.min(root.windows.length, Math.floor((root.maxWidth - 32) / (root.cardWidth + 10)), 6))
    signal moved(direction: int)
    signal picked(index: int)
    signal accepted
    signal cancelled

    implicitWidth: root.columns * (root.cardWidth + 10) + 22
    implicitHeight: Math.min(root.maxHeight, Math.ceil(root.windows.length / root.columns) * 186 + 22)

    Keys.onPressed: event => {
        const direction = { [Qt.Key_Right]: 1, [Qt.Key_Left]: -1, [Qt.Key_Down]: root.columns, [Qt.Key_Up]: -root.columns, [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 }[event.key];
        if (direction !== undefined) {
            if (Math.abs(direction) === 1 || (root.index + direction >= 0 && root.index + direction < root.windows.length)) root.moved(direction);
        } else if (event.key === Qt.Key_Escape) root.cancelled();
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.accepted();
        else return;
        event.accepted = true;
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Alt || event.key === Qt.Key_Meta) root.accepted();
    }

    StyledRectangularShadow {
        target: background
    }
    Rectangle {
        id: background
        anchors.fill: parent
        radius: Appearance.rounding.windowRounding
        color: Appearance.glass.panelStrong
        border.width: 1
        border.color: Appearance.glass.borderAccent
    }

    GridView {
        id: grid
        anchors.fill: parent
        anchors.margins: 16
        anchors.rightMargin: 6
        clip: true
        interactive: contentHeight > height
        cellWidth: root.cardWidth + 10
        cellHeight: 186
        model: root.windows
        currentIndex: root.index
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: card
            required property var modelData
            required property int index
            readonly property bool current: card.index === root.index
            readonly property var toplevel: ToplevelManager.toplevels.values.find(toplevel => `0x${toplevel.HyprlandToplevel?.address}` === card.modelData.address) ?? null
            width: root.cardWidth
            height: 176
            radius: Appearance.rounding.normal
            color: card.current ? Appearance.colors.colPrimaryContainer : mouse.containsMouse ? Appearance.colors.colLayer2Hover : Appearance.colors.colLayer2
            border.width: card.current ? 2 : 0
            border.color: Appearance.colors.colPrimary

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    IconImage {
                        anchors.centerIn: parent
                        visible: !preview.hasContent
                        implicitSize: 56
                        source: Quickshell.iconPath(AppSearch.guessIcon(card.modelData.class), "image-missing")
                    }
                    ScreencopyView {
                        id: preview
                        anchors.centerIn: parent
                        constraintSize: Qt.size(parent.width, parent.height)
                        captureSource: card.toplevel
                        live: false
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    IconImage {
                        implicitSize: 18
                        source: Quickshell.iconPath(AppSearch.guessIcon(card.modelData.class), "image-missing")
                    }
                    StyledText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: card.current ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnLayer2
                        text: card.modelData.title || card.modelData.class
                    }
                    StyledText {
                        visible: card.modelData.workspace.id > 0
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: card.current ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colSubtext
                        text: card.modelData.workspace.name
                    }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.picked(card.index)
            }
        }
    }
}
