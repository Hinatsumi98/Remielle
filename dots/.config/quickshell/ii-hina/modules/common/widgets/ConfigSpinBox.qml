import qs.modules.common.widgets
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property string text: ""
    property string icon
    property alias value: spinBoxWidget.value
    property alias stepSize: spinBoxWidget.stepSize
    property alias from: spinBoxWidget.from
    property alias to: spinBoxWidget.to

    Layout.fillWidth: true
    implicitWidth: contentRow.implicitWidth + 26
    implicitHeight: contentRow.implicitHeight + 12
    radius: Appearance.rounding.normal - 1
    gradient: Gradient {
        GradientStop {
            position: 0.0
            color: ColorUtils.mix(Appearance.glass.settingsTile, Appearance.m3colors.m3onSurface, 0.96)
        }
        GradientStop {
            position: 1.0
            color: Appearance.glass.settingsTile
        }
    }
    border.width: 1
    border.color: Appearance.glass.settingsBorderSoft

    RowLayout {
        id: contentRow
        anchors {
            fill: parent
            leftMargin: 12
            rightMargin: 10
            topMargin: 6
            bottomMargin: 6
        }
        spacing: 10

        OptionalMaterialSymbol {
            icon: root.icon
            opacity: root.enabled ? 1 : 0.4
            iconSize: Appearance.font.pixelSize.larger
            color: Appearance.colors.colOnLayer1
        }

        StyledText {
            id: labelWidget
            Layout.fillWidth: true
            text: root.text
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer0
            elide: Text.ElideRight
            opacity: root.enabled ? 1 : 0.4
        }

        StyledSpinBox {
            id: spinBoxWidget
            baseHeight: 34 // Keeps the row as tall as a ConfigSwitch
            Layout.fillWidth: false
            value: root.value
        }
    }
}
