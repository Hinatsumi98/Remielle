pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "photo"
    readonly property string frame: root.configEntry.frame // "rounded", "circle", "polaroid" or "none"
    readonly property bool polaroid: root.frame === "polaroid"
    readonly property real ratio: picture.status === Image.Ready && picture.implicitHeight > 0 ? picture.implicitWidth / picture.implicitHeight : 1
    padding: 0
    implicitWidth: 240
    implicitHeight: root.polaroid ? 280 : root.frame === "circle" ? 240 : Math.max(80, Math.min(480, 240 / root.ratio))
    card.color: root.polaroid ? "#f7f4ee" : Appearance.glass.panel // Photo paper is white in every theme
    card.radius: root.polaroid ? 4 : root.frame === "circle" ? 120 : Appearance.rounding.large
    card.visible: root.frame !== "none" || !picture.visible
    rotation: root.polaroid ? -4 : 0

    ClippingRectangle {
        anchors {
            fill: parent
            margins: root.polaroid ? 14 : 0
            bottomMargin: root.polaroid ? 54 : 0
        }
        color: "transparent"
        radius: root.frame === "circle" ? width / 2 : root.frame === "rounded" ? Appearance.rounding.large : 0
        AnimatedImage {
            id: picture
            anchors.fill: parent
            asynchronous: true
            visible: status === Image.Ready
            fillMode: root.frame === "none" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
            source: root.configEntry.image === "" ? "" : `file://${root.configEntry.image}`
        }
        Rectangle {
            anchors.fill: parent
            visible: root.polaroid && !picture.visible
            color: "#d8d2c8"
        }
        WidgetText {
            anchors.centerIn: parent
            width: parent.width - 40
            visible: !picture.visible
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: root.polaroid ? "#5a544b" : Appearance.colors.colSubtext
            text: Translation.tr("Choose a picture in Settings → Widgets")
        }
    }
    WidgetText {
        visible: root.polaroid
        anchors {
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
            bottomMargin: 16
        }
        width: parent.width - 28
        horizontalAlignment: Text.AlignHCenter
        color: "#3a352e"
        text: root.configEntry.caption
    }
}
