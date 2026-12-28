import qs.modules.common
import QtQuick
import QtQuick.Controls.FluentWinUI3
import QtQuick.Controls

TextField {
    id: root
    
    clip: true
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
    color: Looks.colors.fg

    palette {
        active: Looks.colors.accent
    }

    background: Rectangle {
        implicitHeight: 36
        radius: Looks.radius.medium
        color: Looks.colors.inputBg
        border.width: 1
        border.color: root.activeFocus ? Looks.colors.accent : Looks.colors.bg2Border
        Behavior on border.color {
            animation: Looks.transition.color.createObject(this)
        }
    }

    font {
        hintingPreference: Font.PreferDefaultHinting
        family: Looks.font.family.ui
        pixelSize: Looks.font.pixelSize.normal
        weight: Looks.font.weight.regular
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        cursorShape: Qt.IBeamCursor
    }
}
