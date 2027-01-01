pragma ComponentBehavior: Bound
import qs.modules.common
import QtQuick
import Quickshell

/**
 * Petals, leaves, snow, bubbles or fireflies drifting across.
 * The styles come from qscrow and Kazahana, see CREDITS.md.
 */
Item {
    id: root
    property string style: "sakura"
    property int amount: 30
    property bool running: true
    property real time: 0 // Seconds
    readonly property bool rising: root.style === "bubbles"
    readonly property bool floating: root.style === "fireflies"

    Timer { // 30 fps is enough for slow movement
        interval: 33
        repeat: true
        running: root.running && root.visible
        onTriggered: root.time += 0.033
    }

    Repeater {
        model: root.amount
        delegate: Image {
            id: bit
            required property int index
            readonly property real seed: Math.random()
            readonly property real phase: Math.random() * 6.28
            readonly property real size: 10 + Math.random() * 14
            readonly property real speed: (root.rising ? 18 : 26) + Math.random() * 34 // Pixels per second
            readonly property real range: root.height + 60
            readonly property real travelled: (bit.seed * bit.range * 7 + root.time * bit.speed) % bit.range
            readonly property real drift: root.style === "snow" || root.rising ? 0 : root.time * 12

            width: bit.size
            height: bit.size
            sourceSize: Qt.size(48, 48)
            source: Quickshell.shellPath(`assets/images/ambience/${root.style}.svg`)
            x: root.floating ? root.width * bit.seed + Math.sin(root.time * 0.3 + bit.phase) * 90
                : (bit.phase / 6.28 * (root.width + 60) + bit.drift + Math.sin(root.time * 0.8 + bit.phase) * 24) % (root.width + 60) - 30
            y: root.floating ? root.height * (bit.phase / 6.28) + Math.cos(root.time * 0.23 + bit.seed * 6.28) * 70
                : root.rising ? root.height + 30 - bit.travelled : bit.travelled - 30
            rotation: root.style === "sakura" || root.style === "leaves" ? bit.seed * 360 + root.time * (bit.seed - 0.5) * 90 : 0
            opacity: root.floating ? 0.15 + 0.85 * Math.abs(Math.sin(root.time * 0.7 + bit.phase)) : 0.9
        }
    }
}
