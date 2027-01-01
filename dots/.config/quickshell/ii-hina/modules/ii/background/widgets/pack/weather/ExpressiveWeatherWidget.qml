import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack
import Qt5Compat.GraphicalEffects
import qs.modules.ii.background.widgets.pack.lib
import qs.modules.ii.background.widgets.pack.weather

AbstractBackgroundWidget {
    id: root

    configEntryName: "weather"

    readonly property string tempText: PackBridge.weather?.temp ?? "20°C"
    readonly property color expressiveTempRect: WidgetColorScheme.innerShapeColor

    readonly property color solidSurfaceHighest: {
        const c = Qt.color(Appearance.colors.colSurfaceContainerHighest);
        return Qt.rgba(c.r, c.g, c.b, 1.0);
    }

    implicitWidth: 200
    implicitHeight: 240

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 4

        Item {
            Layout.preferredWidth: 200
            Layout.preferredHeight: 200
            Layout.alignment: Qt.AlignHCenter

            PackStyledDropShadow {
                id: weatherShadow
                target: weatherIconShape
                visible: PackConfig.widgets.enableShadows ?? true
            }

            PackMaterialShape {
                id: weatherIconShape
                anchors.fill: parent
                shapeString: PackConfig.widgets.weather.backgroundShape
                color: "transparent"

                // Background shape matching main shape to serve as source for InnerShadow
                PackMaterialShape {
                    id: bgShape
                    anchors.fill: parent
                    shapeString: parent.shapeString
                    color: WidgetColorScheme.tintBackground(root.expressive ? Appearance.colors.colPrimaryContainer : Appearance.colors.colSurfaceContainerHigh)
                    visible: !(PackConfig.widgets.enableInnerShadow ?? true)
                }

                InnerShadow {
                    id: innerShadow
                    anchors.fill: parent
                    radius: 24 // balanced radius for expressive shape
                    samples: 49
                    color: Qt.rgba(0, 0, 0, 0.35) // deep soft shadow
                    source: bgShape
                    visible: PackConfig.widgets.enableInnerShadow ?? true
                }

                Image {
                    anchors.centerIn: parent
                    source: WeatherIcons.getWeatherIcon(PackBridge.weather?.wCode ?? 113, false)
                    sourceSize: Qt.size(120, 120)
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
            Layout.alignment: Qt.AlignHCenter
            color: WidgetColorScheme.tintBackground(root.expressive ? root.expressiveTempRect : root.solidSurfaceHighest)
            radius: Appearance.rounding.small

            StyledText {
                anchors.centerIn: parent
                text: root.tempText
                color: root.expressive ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnSurfaceVariant
                font.pixelSize: 42
                font.weight: Font.Bold
            }
        }
    }
}
