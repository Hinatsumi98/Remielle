import QtQuick
import QtQuick.Effects
import qs.modules.common

RectangularShadow {
    required property var target
    anchors.fill: target
    radius: target.radius
    blur: 1.0 * Appearance.sizes.elevationMargin
    offset: Qt.vector2d(0.0, 2.0)
    spread: 1
    color: Appearance.glass.shadow
    cached: true
}
