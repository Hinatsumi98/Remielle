pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * The current line of the track's lyrics, with the lines around it.
 */
Item {
    id: root
    required property var player
    readonly property string title: StringUtils.cleanMusicTitle(root.player?.trackTitle)
    readonly property string artist: root.player?.trackArtist ?? ""
    readonly property real length: root.player?.length ?? 0
    readonly property var result: Lyrics.results[Lyrics.trackKey(root.title, root.artist, root.length)] ?? null
    readonly property var lines: root.result?.lines ?? []
    property int currentLine: -1

    function update() {
        root.currentLine = Lyrics.lineAt(root.lines, (root.player?.position ?? 0) + 0.2);
    }

    onLinesChanged: root.update()
    onTitleChanged: fetchTimer.restart()
    onArtistChanged: fetchTimer.restart()
    onLengthChanged: fetchTimer.restart()
    Component.onCompleted: fetchTimer.restart()

    Timer { // Title, artist and length don't arrive together
        id: fetchTimer
        interval: 700
        onTriggered: Lyrics.fetch(root.title, root.artist, root.length)
    }

    Timer {
        interval: 250
        repeat: true
        running: root.lines.length > 0
        onTriggered: root.update()
    }

    StyledText {
        anchors.centerIn: parent
        width: parent.width
        visible: root.lines.length === 0
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
        text: {
            if (root.artist.length === 0) return Translation.tr("No artist to look lyrics up with");
            if (root.result?.state === "none") return Translation.tr("No synced lyrics for this track");
            if (root.result?.state === "error") return Translation.tr("Couldn't reach lrclib.net");
            return Translation.tr("Looking for lyrics...");
        }
    }

    ColumnLayout {
        anchors.fill: parent
        visible: root.lines.length > 0
        spacing: 2

        Repeater {
            model: [-1, 0, 1]
            delegate: StyledText {
                id: line
                required property int modelData
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.lines[root.currentLine + line.modelData]?.text || (line.modelData === 0 ? "♪" : " ")
                font.pixelSize: line.modelData === 0 ? Appearance.font.pixelSize.normal : Appearance.font.pixelSize.smaller
                color: line.modelData === 0 ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
            }
        }
    }
}
