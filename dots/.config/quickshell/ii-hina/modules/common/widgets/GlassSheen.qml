import QtQuick
import qs.modules.common

// Subtle frosted-glass reflection layered over translucent surfaces.
// The actual backdrop blur is provided by the compositor; this adds the
// soft top sheen, specular rim, and lower shade that make panels read as glass.
Item {
    id: root

    anchors.fill: parent
    property real radius: 0
    property bool showHighlight: true

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: Appearance.glass.sheen }
            GradientStop { position: 0.34; color: Appearance.glass.sheenSoft }
            GradientStop { position: 0.68; color: "transparent" }
            GradientStop { position: 1.0; color: Appearance.glass.shade }
        }
    }

    Rectangle {
        visible: root.showHighlight
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: root.radius
            rightMargin: root.radius
            topMargin: 1
        }
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.14; color: Appearance.glass.topSheen }
            GradientStop { position: 0.5; color: Appearance.glass.topSheen }
            GradientStop { position: 0.86; color: Appearance.glass.topSheen }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
