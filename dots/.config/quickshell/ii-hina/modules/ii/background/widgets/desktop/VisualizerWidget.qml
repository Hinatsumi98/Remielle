pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

/**
 * Bars that follow the music. Cava runs only while something plays.
 */
DesktopWidget {
    id: root
    configEntryName: "visualizer"
    readonly property int bars: 40
    readonly property bool playing: (MprisController.activePlayer?.isPlaying ?? false) && !GlobalStates.screenLocked
    property var levels: []
    padding: 0
    card.visible: false
    implicitWidth: 640
    implicitHeight: 140
    opacity: root.playing ? 1 : 0
    enabled: root.playing

    Process {
        running: root.playing
        command: ["cava", "-p", FileUtils.trimFileProtocol(`${Directories.scriptPath}/cava/desktop.txt`)]
        stdout: SplitParser {
            onRead: line => root.levels = line.split(";").slice(0, root.bars).map(level => Math.min(1, Number(level) / 1000))
        }
        onExited: root.levels = []
    }

    Row {
        anchors.fill: parent
        spacing: 6
        Repeater {
            model: root.bars
            delegate: Rectangle {
                required property int index
                anchors.bottom: parent.bottom
                width: (root.width - 6 * (root.bars - 1)) / root.bars
                height: Math.max(width, (root.levels[index] ?? 0) * root.height)
                radius: width / 2
                color: ColorUtils.mix(Appearance.colors.colPrimary, Appearance.colors.colTertiary, 1 - index / root.bars)
                Behavior on height {
                    NumberAnimation {
                        duration: 60
                    }
                }
            }
        }
    }
}
