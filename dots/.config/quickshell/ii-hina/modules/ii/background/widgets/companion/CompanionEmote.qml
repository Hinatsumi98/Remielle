import QtQuick
import qs.modules.common
import qs.modules.common.widgets

/**
 * Notes, Zzz or a drop of sweat floating up beside the companion's head.
 */
Item {
    id: root
    property string mood: "" // "happy", "sleepy", "worried" or nothing
    readonly property bool moving: root.mood !== "" && root.visible && Appearance.motion > 0
    opacity: root.mood !== "" ? 1 : 0
    visible: opacity > 0
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    Repeater {
        model: root.mood === "worried" ? 1 : 2
        delegate: Item {
            id: bit
            required property int index
            property real progress: 0.3 + index * 0.3 // Where it stays without animations
            x: bit.index * root.width * 0.45 + Math.sin(bit.progress * 6) * 4
            y: root.mood === "worried" ? root.height * (0.2 + bit.progress * 0.5) : root.height * (1 - bit.progress) - 10
            opacity: Math.min(1, 4 * bit.progress, 3 * (1 - bit.progress))

            SequentialAnimation on progress {
                running: root.moving
                loops: Animation.Infinite
                PauseAnimation { duration: bit.index * 900 }
                NumberAnimation { from: 0; to: 1; duration: 2600 }
                PauseAnimation { duration: 900 - bit.index * 900 }
            }

            StyledText {
                visible: root.mood === "sleepy"
                text: bit.index === 0 ? "z" : "Z"
                font.pixelSize: 16 + bit.index * 8
                font.weight: Font.Bold
                color: Appearance.colors.colPrimary
                style: Text.Outline
                styleColor: Appearance.m3colors.m3background
            }
            MaterialSymbol {
                visible: root.mood === "happy" || root.mood === "worried"
                text: root.mood === "worried" ? "water_drop" : bit.index === 0 ? "music_note" : "queue_music"
                fill: 1
                iconSize: 24
                color: Appearance.colors.colPrimary
                style: Text.Outline
                styleColor: Appearance.m3colors.m3background
            }
        }
    }
}
