import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import qs.services
import qs.modules.common
import qs.modules.common.widgets

/**
 * A panel over the blurred wallpaper, showing how readable the glass is.
 */
Item {
    id: root
    implicitHeight: 120

    layer.enabled: true
    layer.effect: OpacityMask {
        maskSource: Rectangle {
            width: root.width
            height: root.height
            radius: Appearance.rounding.normal
        }
    }

    StyledImage {
        id: wallpaper
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        source: Config.options.background.wallpaperPath
        sourceSize.width: 700
        cache: false
        asynchronous: true
    }

    Item {
        anchors {
            fill: parent
            margins: 16
        }
        clip: true

        GaussianBlur {
            x: -parent.x
            y: -parent.y
            width: root.width
            height: root.height
            source: wallpaper
            radius: 24
            samples: 49
        }

        Rectangle {
            anchors.fill: parent
            color: Appearance.glass.panel
            border.width: 1
            border.color: Appearance.glass.border
        }

        ColumnLayout {
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
                margins: 14
            }
            spacing: 4
            StyledText {
                text: Translation.tr("Panel title")
                font.pixelSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer0
            }
            StyledText {
                text: Translation.tr("Smaller text, like descriptions and times")
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
            }
        }
    }
}
