pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "worldclock"
    readonly property string zones: root.configEntry.zones.join("\n")
    property var offsets: ({}) // Zone -> minutes from UTC
    implicitWidth: 250
    implicitHeight: column.implicitHeight + 32

    onZonesChanged: offsetProc.exec(offsetProc.command)
    Timer { // For summer time
        interval: 15 * 60000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: offsetProc.running = true
    }
    Process {
        id: offsetProc
        command: ["bash", "-c", 'for zone in "$@"; do [ -f "/usr/share/zoneinfo/$zone" ] && echo "$zone $(TZ="$zone" date +%z)"; done', "bash", ...root.configEntry.zones]
        stdout: StdioCollector {
            onStreamFinished: {
                const offsets = {};
                for (const line of text.trim().split("\n")) {
                    const match = /^(\S+) ([+-])(\d\d)(\d\d)$/.exec(line);
                    if (match) offsets[match[1]] = (match[2] === "-" ? -1 : 1) * (Number(match[3]) * 60 + Number(match[4]));
                }
                root.offsets = offsets;
            }
        }
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 8
        Repeater {
            model: root.configEntry.zones.filter(zone => root.offsets[zone] !== undefined)
            delegate: RowLayout {
                id: row
                required property string modelData
                readonly property date now: DateTime.clock.date
                // Shifted, so reading it as local time shows the time over there
                readonly property date there: new Date(row.now.getTime() + (root.offsets[row.modelData] + row.now.getTimezoneOffset()) * 60000)
                readonly property int days: Math.round((new Date(row.there).setHours(12, 0, 0, 0) - new Date(row.now).setHours(12, 0, 0, 0)) / 86400000)
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    WidgetText {
                        Layout.fillWidth: true
                        text: row.modelData.split("/").pop().replace(/_/g, " ")
                    }
                    WidgetText {
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colSubtext
                        text: row.days === 0 ? Translation.tr("Today") : row.days > 0 ? Translation.tr("Tomorrow") : Translation.tr("Yesterday")
                    }
                }
                WidgetText {
                    font.pixelSize: 26
                    color: Appearance.colors.colPrimary
                    text: Qt.locale().toString(row.there, Config.options.time.format)
                }
            }
        }
    }
}
