import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

Rectangle {
    id: root
    property string title
    property string icon: ""
    default property alias contentData: sectionContent.data

    Layout.fillWidth: true
    implicitWidth: mainColumn.implicitWidth + 36
    implicitHeight: mainColumn.implicitHeight + 36
    radius: Appearance.rounding.large
    gradient: Gradient {
        GradientStop { position: 0.0; color: Appearance.glass.settingsCardTop }
        GradientStop { position: 0.44; color: Appearance.glass.settingsCard }
        GradientStop { position: 1.0; color: Appearance.glass.settingsCardBottom }
    }
    border.width: 1
    border.color: Appearance.glass.settingsBorder
    clip: true

    // Right-side glass falloff spanning the full card so it has no seam.
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.58; color: "transparent" }
            GradientStop { position: 0.86; color: Appearance.glass.settingsGlowSoft }
            GradientStop { position: 1.0; color: Appearance.glass.settingsGlow }
        }
    }

    GlassSheen {
        anchors.fill: parent
        radius: root.radius
        opacity: 0.82
    }

    // Luminous accent along the top rim.
    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            topMargin: 1
            leftMargin: root.radius
            rightMargin: root.radius
        }
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.20; color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.20) }
            GradientStop { position: 0.55; color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.55) }
            GradientStop { position: 0.80; color: ColorUtils.applyAlpha(Appearance.colors.colTertiary, 0.35) }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    ColumnLayout {
        id: mainColumn
        anchors {
            fill: parent
            margins: 18
        }
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                visible: root.icon && root.icon.length > 0
                implicitWidth: 38
                implicitHeight: 38
                radius: Appearance.rounding.small + 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.30) }
                    GradientStop { position: 1.0; color: ColorUtils.applyAlpha(Appearance.colors.colTertiary, 0.12) }
                }
                border.width: 1
                border.color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.42)

                Rectangle {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        topMargin: 1
                        leftMargin: 7
                        rightMargin: 7
                    }
                    height: 1
                    radius: 1
                    color: ColorUtils.applyAlpha(Appearance.m3colors.m3onSurface, 0.38)
                }

                MaterialSymbol {
                    anchors.centerIn: parent
                    text: root.icon
                    iconSize: Appearance.font.pixelSize.huge
                    color: Appearance.colors.colPrimary
                    fill: 1
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: root.title
                font {
                    family: Appearance.font.family.title
                    pixelSize: Appearance.font.pixelSize.title
                    variableAxes: Appearance.font.variableAxes.title
                }
                color: Appearance.colors.colOnLayer0
                elide: Text.ElideRight
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: ColorUtils.applyAlpha(Appearance.colors.colPrimary, 0.42) }
                GradientStop { position: 0.45; color: Appearance.glass.settingsBorderSoft }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        ColumnLayout {
            id: sectionContent
            Layout.fillWidth: true
            spacing: 10
        }
    }
}
