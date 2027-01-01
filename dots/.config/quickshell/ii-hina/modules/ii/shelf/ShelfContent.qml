pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    signal close()
    color: Appearance.glass.panel
    border.width: dropArea.containsDrag ? 2 : 1
    border.color: dropArea.containsDrag ? Appearance.colors.colPrimary : Appearance.glass.borderAccent
    radius: Appearance.rounding.windowRounding

    DropArea {
        id: dropArea
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: drop => {
            FileShelf.add(drop.urls);
            drop.accept(Qt.CopyAction);
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            StyledText {
                Layout.fillWidth: true
                leftPadding: 4
                color: Appearance.colors.colOnLayer0
                font.pixelSize: Appearance.font.pixelSize.larger
                text: Translation.tr("File shelf")
            }
            Repeater {
                model: [
                    { icon: "content_copy", name: Translation.tr("Copy all"), filled: true, run: () => FileShelf.copy(FileShelf.files) },
                    { icon: "delete_sweep", name: Translation.tr("Empty the shelf (files stay where they are)"), filled: true, run: () => FileShelf.files = [] },
                    { icon: "close", name: Translation.tr("Close"), filled: false, run: () => root.close() }
                ]
                delegate: RippleButton {
                    id: button
                    required property var modelData
                    implicitWidth: 34
                    implicitHeight: 34
                    buttonRadius: Appearance.rounding.full
                    enabled: !button.modelData.filled || FileShelf.files.length > 0
                    opacity: enabled ? 1 : 0.4
                    onClicked: button.modelData.run()
                    contentItem: MaterialSymbol {
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: button.modelData.icon
                        iconSize: Appearance.font.pixelSize.larger
                        color: Appearance.colors.colOnLayer0
                    }
                    StyledToolTip {
                        text: button.modelData.name
                    }
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: FileShelf.files.length === 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("Drop files here, then drag them out somewhere else")
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: FileShelf.files.length > 0
            orientation: ListView.Horizontal
            spacing: 8
            clip: true
            model: FileShelf.files
            ScrollBar.horizontal: ScrollBar {}

            delegate: Rectangle {
                id: tile
                required property string modelData
                readonly property string path: {
                    try {
                        return FileUtils.trimFileProtocol(decodeURIComponent(tile.modelData));
                    } catch (error) {
                        return FileUtils.trimFileProtocol(tile.modelData);
                    }
                }
                width: 120
                height: ListView.view.height - 12
                radius: Appearance.rounding.small
                color: mouse.containsMouse ? Appearance.colors.colLayer2Hover : Appearance.colors.colLayer2

                Drag.active: mouse.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.CopyAction
                Drag.mimeData: ({ "text/uri-list": tile.modelData + "\r\n" })

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        MaterialSymbol {
                            anchors.centerIn: parent
                            visible: picture.status !== Image.Ready
                            text: "draft"
                            iconSize: 40
                            color: Appearance.colors.colPrimary
                        }
                        Image {
                            id: picture
                            anchors.fill: parent
                            asynchronous: true
                            fillMode: Image.PreserveAspectFit
                            sourceSize: Qt.size(240, 240)
                            source: /\.(png|jpe?g|webp|gif|bmp|svg|avif)$/i.test(tile.path) ? tile.modelData : ""
                        }
                    }
                    StyledText {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        textFormat: Text.PlainText
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colOnLayer1
                        text: FileUtils.fileNameForPath(tile.path)
                    }
                }

                Item {
                    id: dragPoint // Takes the movement, so the tile stays in place
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.OpenHandCursor
                    drag.target: dragPoint
                    onClicked: event => {
                        if (event.button === Qt.RightButton) FileShelf.remove(tile.modelData);
                        else Qt.openUrlExternally(tile.modelData);
                    }
                    StyledToolTip {
                        extraVisibleCondition: false
                        alternativeVisibleCondition: mouse.containsMouse && !mouse.drag.active
                        text: Translation.tr("Drag out, click to open, right-click to remove")
                    }
                }
            }
        }
    }
}
