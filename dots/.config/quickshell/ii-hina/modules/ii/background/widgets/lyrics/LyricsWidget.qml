import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets
import qs.modules.ii.mediaControls

/**
 * The line being sung, shown only while something with lyrics plays.
 */
AbstractBackgroundWidget {
    id: root
    configEntryName: "lyrics"
    visibleWhenLocked: Config.options.lock.extras.lyrics
    readonly property var player: MprisController.activePlayer
    readonly property bool shown: (root.player?.isPlaying ?? false) && view.lines.length > 0

    implicitWidth: 480
    implicitHeight: 104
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
        LyricsView {
            id: view
            anchors.fill: parent
            anchors.margins: 12
            player: root.player
            interactive: false // Dragging moves the widget
        }
    }
}
