import qs
import qs.services
import qs.modules.common
import QtQuick

/**
 * The wallpaper's character, drawn exactly over itself and in front of the clock.
 */
Image {
    id: root
    required property Item wallpaper
    required property string wallpaperPath
    readonly property var cutout: DepthEffect.cutout
    readonly property real factor: root.cutout ? root.wallpaper.width / root.cutout.sourceWidth : 1
    readonly property bool shown: root.cutout !== null && root.cutout.source === root.wallpaperPath
        && root.status === Image.Ready && !GlobalStates.screenLocked

    source: root.cutout ? `file://${root.cutout.png}` : ""
    asynchronous: true
    cache: false
    smooth: false // Like the wallpaper, so the pixels match
    x: root.wallpaper.x - parent.x + (root.cutout?.x ?? 0) * root.factor
    y: root.wallpaper.y - parent.y + (root.cutout?.y ?? 0) * root.factor
    width: (root.cutout?.width ?? 0) * root.factor
    height: (root.cutout?.height ?? 0) * root.factor
    opacity: root.shown ? 1 : 0
    visible: opacity > 0
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }
}
