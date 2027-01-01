pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack
import qs.modules.ii.background.widgets.pack.lib
import qs.modules.ii.background.widgets.pack.clock

AbstractBackgroundWidget {
    id: root

    configEntryName: "nagasaki_text"

    readonly property real configSize: PackConfig.widgets.nagasaki_text.size ?? 200
    implicitWidth: configSize
    implicitHeight: configSize

    FontLoader {
        id: nagasakiFont
        source: Quickshell.shellPath("assets/fonts/RocknRollOne-digits.ttf")
    }

    readonly property string hour: DateTime.time.split(":")[0].padStart(2, "0")
    readonly property string minute: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")
    readonly property string timeText: hour + minute

    readonly property color textColor: WidgetColorScheme.cardBgColor

    Text {
        id: timeLabel
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.height * 0.12
        text: root.timeText
        font.family: nagasakiFont.name
        font.pixelSize: root.height * 0.8
        color: root.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    PackStyledDropShadow {
        target: timeLabel
        visible: PackConfig.widgets.enableShadows ?? false
    }
}
