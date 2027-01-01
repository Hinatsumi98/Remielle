pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "resources"
    property real disk: 0
    implicitWidth: 320
    implicitHeight: 138

    Timer {
        interval: 60000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: diskProc.running = true
    }
    Process {
        id: diskProc
        command: ["df", "--output=pcent", "/"]
        stdout: StdioCollector {
            onStreamFinished: root.disk = (parseInt(text.split("\n")[1]) || 0) / 100
        }
    }

    RowLayout {
        anchors.fill: parent
        Repeater {
            model: [
                { icon: "planner_review", name: Translation.tr("CPU"), value: ResourceUsage.cpuUsage },
                { icon: "memory", name: Translation.tr("RAM"), value: ResourceUsage.memoryUsedPercentage },
                { icon: "hard_drive", name: Translation.tr("Disk"), value: root.disk }
            ]
            delegate: ColumnLayout {
                id: meter
                required property var modelData
                Layout.fillWidth: true
                spacing: 6
                CircularProgress {
                    Layout.alignment: Qt.AlignHCenter
                    implicitSize: 74
                    lineWidth: 6
                    value: Math.min(0.999, meter.modelData.value)
                    enableAnimation: false
                    colPrimary: meter.modelData.value > 0.9 ? Appearance.m3colors.m3error : Appearance.colors.colPrimary
                    MaterialSymbol {
                        anchors.centerIn: parent
                        renderType: Text.QtRendering
                        text: meter.modelData.icon
                        iconSize: 26
                        color: Appearance.colors.colOnLayer0
                    }
                }
                WidgetText {
                    Layout.alignment: Qt.AlignHCenter
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    text: `${meter.modelData.name} ${Math.round(meter.modelData.value * 100)}%`
                }
            }
        }
    }
}
