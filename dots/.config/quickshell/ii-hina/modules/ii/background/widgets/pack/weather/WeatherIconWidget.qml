import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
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

    configEntryName: "weather_icon"

    readonly property string shapeString: PackConfig.widgets.weather_icon.backgroundShape ?? "Cookie12Sided"

    implicitWidth: 240
    implicitHeight: 240

    readonly property color cardBgColor: WidgetColorScheme.cardBgColor
    readonly property color iconColor: WidgetColorScheme.textColorOnBg

    PackStyledDropShadow {
        id: shadowEffect
        target: weatherShape
        visible: PackConfig.widgets.enableShadows ?? true
    }

    PackMaterialShape {
        id: weatherShape
        anchors.centerIn: parent
        implicitSize: Math.min(root.width, root.height)
        shapeString: root.shapeString
        color: "transparent"

        PackMaterialShape {
            id: bgShape
            anchors.fill: parent
            shapeString: parent.shapeString
            color: WidgetColorScheme.tintBackground(root.cardBgColor)
            visible: !(PackConfig.widgets.enableInnerShadow ?? true)
        }

        InnerShadow {
            id: innerShadow
            anchors.fill: parent
            radius: 24
            samples: 49
            color: Qt.rgba(0, 0, 0, 0.35)
            source: bgShape
            visible: PackConfig.widgets.enableInnerShadow ?? true
        }

        Image {
            anchors.centerIn: parent
            source: WeatherIcons.getWeatherIcon(PackBridge.weather?.wCode ?? 113, false)
            sourceSize: Qt.size(110, 110)
        }
    }
}
