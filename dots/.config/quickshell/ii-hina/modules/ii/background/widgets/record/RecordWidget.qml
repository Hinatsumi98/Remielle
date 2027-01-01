pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

/**
 * A record that spins while music plays. The idea comes from ii-p3drovfx, see CREDITS.md.
 */
AbstractBackgroundWidget {
    id: root
    configEntryName: "record"
    readonly property var player: MprisController.activePlayer
    readonly property bool playing: root.player?.isPlaying ?? false
    readonly property bool shown: (root.player?.trackTitle ?? "") !== ""
    implicitWidth: 380
    implicitHeight: 130
    enabled: root.shown

    Rectangle {
        anchors.fill: parent
        opacity: root.shown ? 1 : 0
        visible: opacity > 0
        radius: Appearance.rounding.large
        color: Appearance.glass.panel
        border.width: 1
        border.color: Appearance.glass.border
        Behavior on opacity {
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
        }

        Rectangle {
            id: disc
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 102
            height: 102
            radius: width / 2
            color: "#141216" // Vinyl is black in every theme
            border.width: 1
            border.color: Appearance.glass.border

            RotationAnimation on rotation {
                running: root.visible && root.shown && Appearance.motion > 0
                paused: running && !root.playing
                loops: Animation.Infinite
                from: 0
                to: 360
                duration: 9000
            }
            Repeater { // Grooves
                model: 4
                delegate: Rectangle {
                    required property int index
                    anchors.centerIn: parent
                    width: disc.width - 10 - index * 9
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: "#2b2830"
                }
            }
            ClippingRectangle {
                anchors.centerIn: parent
                width: 58
                height: 58
                radius: width / 2
                color: Appearance.colors.colPrimaryContainer
                MaterialSymbol {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    text: "music_note"
                    iconSize: 26
                    color: Appearance.colors.colOnPrimaryContainer
                }
                Image {
                    id: art
                    anchors.fill: parent
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(160, 160)
                    source: root.player?.trackArtUrl ?? ""
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 8
                height: 8
                radius: 4
                color: "#141216"
            }
        }

        ColumnLayout {
            anchors {
                left: disc.right
                right: parent.right
                verticalCenter: parent.verticalCenter
                leftMargin: 16
                rightMargin: 14
            }
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.pixelSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer0
                text: root.player?.trackTitle ?? ""
            }
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font.pixelSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colSubtext
                text: root.player?.trackArtist ?? ""
            }
            RowLayout {
                Layout.topMargin: 4
                spacing: 4
                Repeater {
                    model: [
                        { icon: "skip_previous", run: () => root.player.previous() },
                        { icon: root.playing ? "pause" : "play_arrow", run: () => root.player.togglePlaying() },
                        { icon: "skip_next", run: () => root.player.next() }
                    ]
                    delegate: RippleButton {
                        id: button
                        required property var modelData
                        implicitWidth: 34
                        implicitHeight: 34
                        buttonRadius: Appearance.rounding.full
                        onClicked: if (root.player) button.modelData.run()
                        contentItem: MaterialSymbol {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: button.modelData.icon
                            fill: 1
                            iconSize: Appearance.font.pixelSize.huge
                            color: Appearance.colors.colPrimary
                        }
                    }
                }
            }
        }
    }
}
