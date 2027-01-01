import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack
import qs.modules.ii.background.widgets.pack.lib
import qs.modules.ii.background.widgets.pack.weather

AbstractBackgroundWidget {
    id: root

    configEntryName: "weather_pill"

    implicitWidth: 240
    implicitHeight: 120

    readonly property color cardBgColor: WidgetColorScheme.cardBgColor
    readonly property color textColorOnBg: WidgetColorScheme.textColorOnBg

    PackStyledDropShadow {
        id: shadowEffect
        target: mainContainer
        visible: PackConfig.widgets.enableShadows ?? true
    }

    Rectangle {
        id: mainContainer
        anchors.fill: parent
        radius: Appearance.rounding.full
        color: WidgetColorScheme.tintBackground(root.cardBgColor)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 36
            spacing: 8

            Image {
                Layout.alignment: Qt.AlignVCenter
                source: WeatherIcons.getWeatherIcon(PackBridge.weather?.wCode ?? 113, false)
                sourceSize: Qt.size(78, 78)
            }

            Item { Layout.fillWidth: true }

            StyledText {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                text: PackBridge.weather?.temp ? PackBridge.weather.temp.replace("°C", "°").replace("°F", "°") : ""
                color: root.textColorOnBg
                font.pixelSize: Appearance.font.pixelSize.huge * 1.9
                font.weight: Font.Bold
            }
        }
    }
}
