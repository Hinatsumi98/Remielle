import qs.modules.common.widgets
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import QtQuick.Layouts
import qs.services

Rectangle {
    id: root

    property string text: ""
    property string buttonIcon: ""
    property alias value: slider.value
    property alias stopIndicatorValues: slider.stopIndicatorValues
    property bool usePercentTooltip: true
    property real from: slider.from
    property real to: slider.to
    property real textWidth: 120

    Layout.fillWidth: true
    implicitWidth: contentRow.implicitWidth + 24
    implicitHeight: contentRow.implicitHeight + 16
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
            rightMargin: 12
            topMargin: 8
            bottomMargin: 8
        }
        spacing: 10

        RowLayout {
            id: row
            spacing: 10

            OptionalMaterialSymbol {
                id: iconWidget
                icon: root.buttonIcon
                iconSize: Appearance.font.pixelSize.larger
                color: Appearance.colors.colOnLayer1
            }
            StyledText {
                id: labelWidget
                Layout.preferredWidth: root.textWidth
                text: root.text
                color: Appearance.colors.colOnLayer0
                font.pixelSize: Appearance.font.pixelSize.small
                elide: Text.ElideRight
            }
        }

        StyledSlider {
            id: slider
            configuration: StyledSlider.Configuration.XS
            usePercentTooltip: root.usePercentTooltip
            value: root.value
            from: root.from
            to: root.to
        }
    }
}
