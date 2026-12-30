import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

Rectangle {
    id: root
    property string title: ""
    property string tooltip: ""
    default property alias contentData: sectionContent.data

    Layout.fillWidth: true
    Layout.topMargin: 2
    implicitWidth: sectionColumn.implicitWidth + 24
    implicitHeight: sectionColumn.implicitHeight + 20
    radius: Appearance.rounding.normal
    gradient: Gradient {
        GradientStop { position: 0.0; color: Appearance.glass.settingsInsetStrong }
        GradientStop { position: 1.0; color: Appearance.glass.settingsInset }
    }
    border.width: 1
    border.color: Appearance.glass.settingsBorderSoft
    clip: true

    GlassSheen {
        anchors.fill: parent
        radius: root.radius
        opacity: 0.42
    }

    ColumnLayout {
        id: sectionColumn
        anchors {
            fill: parent
            margins: 12
        }
        spacing: 8

        RowLayout {
            visible: root.title && root.title.length > 0
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                implicitWidth: 3
                implicitHeight: 14
                radius: Appearance.rounding.full
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Appearance.colors.colPrimary }
                    GradientStop { position: 1.0; color: Appearance.colors.colTertiary }
                }
            }

            ContentSubsectionLabel {
                Layout.fillWidth: true
                text: root.title
            }

            MaterialSymbol {
                visible: root.tooltip && root.tooltip.length > 0
                text: "info"
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colSubtext

                MouseArea {
                    id: infoMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.WhatsThisCursor
                    StyledToolTip {
                        extraVisibleCondition: false
                        alternativeVisibleCondition: infoMouseArea.containsMouse
                        text: root.tooltip
                    }
                }
            }
        }

        ColumnLayout {
            id: sectionContent
            Layout.fillWidth: true
            spacing: 6
        }
    }
}
