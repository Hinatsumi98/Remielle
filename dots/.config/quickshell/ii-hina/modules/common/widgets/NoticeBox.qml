import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias materialIcon: icon.text
    property alias text: noticeText.text
    default property alias boxData: buttonRow.data

    radius: Appearance.rounding.normal
    gradient: Gradient {
        GradientStop {
            position: 0.0
            color: ColorUtils.mix(Appearance.glass.settingsInsetStrong, Appearance.colors.colPrimary, 0.94)
        }
        GradientStop {
            position: 1.0
            color: Appearance.glass.settingsInset
        }
    }
    border.width: 1
    border.color: Appearance.glass.settingsBorder
    clip: true
    implicitWidth: mainRowLayout.implicitWidth + mainRowLayout.anchors.margins * 2
    implicitHeight: mainRowLayout.implicitHeight + mainRowLayout.anchors.margins * 2

    GlassSheen {
        anchors.fill: parent
        radius: root.radius
        opacity: 0.5
    }

    RowLayout {
        id: mainRowLayout
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 30
            implicitHeight: 30
            radius: Appearance.rounding.small
            color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.16)
            border.width: 1
            border.color: Appearance.glass.settingsBorder

            MaterialSymbol {
                id: icon
                anchors.centerIn: parent
                text: "info"
                iconSize: Appearance.font.pixelSize.huge
                color: Appearance.colors.colPrimary
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            StyledText {
                id: noticeText
                Layout.fillWidth: true
                text: "Notice message"
                color: Appearance.colors.colOnLayer0
                wrapMode: Text.WordWrap
            }

            RowLayout {
                id: buttonRow
                visible: children.length > 0
                Layout.fillWidth: true
            }
        }
    }
}
