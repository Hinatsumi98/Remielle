pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * The current line of the track's lyrics, with the lines around it.
 * Click to try another site, scroll to shift the timing.
 */
Item {
    id: root
    required property var player
    property bool interactive: true
    readonly property string title: root.player?.trackTitle ?? ""
    readonly property string artist: root.player?.trackArtist ?? ""
    readonly property real length: root.player?.length ?? 0
    readonly property string key: Lyrics.trackKey(root.title, root.artist, root.length)
    readonly property var track: Lyrics.tracks[root.key] ?? null
    readonly property var result: root.track?.results[root.track.selected] ?? null
    readonly property var lines: root.result?.lines ?? []
    readonly property real offset: root.track?.offset ?? 0
    property int currentLine: -1
    property int currentWord: -1

    function update() {
        const position = (root.player?.position ?? 0) + root.offset + 0.1;
        root.currentLine = Lyrics.indexAt(root.lines, position);
        root.currentWord = Lyrics.indexAt(root.lines[root.currentLine]?.words ?? [], position);
    }

    // Marks the words that have been sung, if the site times single words
    function lineText(index, current) {
        const line = root.lines[index];
        if (!line?.text) return current ? "♪" : " ";
        if (!current || line.words.length < 2) return StringUtils.escapeHtml(line.text);
        const join = words => StringUtils.escapeHtml(words.map(word => word.text).join(""));
        return `${join(line.words.slice(0, root.currentWord + 1))}<font color="${Appearance.colors.colSubtext}">${join(line.words.slice(root.currentWord + 1))}</font>`;
    }

    onLinesChanged: root.update()
    onOffsetChanged: root.update()
    onKeyChanged: fetchTimer.restart()
    onTrackChanged: if (!root.track) fetchTimer.restart()
    Component.onCompleted: fetchTimer.restart()

    Timer { // Title, artist and length don't arrive together
        id: fetchTimer
        interval: 700
        onTriggered: Lyrics.fetch(root.title, root.artist, root.length)
    }

    Timer {
        interval: 80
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
            if (Lyrics.sources.length === 0) return Translation.tr("All lyrics sites are turned off in Settings");
            if (root.artist.length === 0) return Translation.tr("No artist to look lyrics up with");
            if (root.track?.state === "none") return Translation.tr("No synced lyrics for this track");
            if (root.track?.state === "error") return Translation.tr("Couldn't reach the lyrics sites");
            return Translation.tr("Looking for lyrics...");
        }
    }

    ColumnLayout {
        anchors.fill: parent
        visible: root.lines.length > 0
        spacing: 1

        Repeater {
            model: [-1, 0, 1]
            delegate: StyledText {
                id: line
                required property int modelData
                readonly property bool current: line.modelData === 0
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                textFormat: Text.StyledText
                elide: Text.ElideRight
                text: root.lineText(root.currentLine + line.modelData, line.current)
                fontSizeMode: Text.HorizontalFit // Long lines shrink before they're cut off
                minimumPixelSize: 10
                font.pixelSize: line.current ? Appearance.font.pixelSize.normal : Appearance.font.pixelSize.smaller
                color: line.current ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
            }
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: Appearance.colors.colSubtext
            opacity: 0.8
            text: {
                const parts = [Lyrics.sourceName(root.result?.source ?? "")];
                if ((root.track?.results.length ?? 0) > 1) parts.push(`${root.track.selected + 1}/${root.track.results.length}`);
                if (root.offset !== 0) parts.push(`${root.offset > 0 ? "+" : ""}${root.offset.toFixed(1)} s`);
                return parts.join(" • ");
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        visible: root.interactive && root.lines.length > 0
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Lyrics.nextSource(root.key)
        onWheel: event => {
            if (event.angleDelta.y !== 0) Lyrics.shift(root.key, event.angleDelta.y > 0 ? 0.1 : -0.1);
        }

        StyledToolTip {
            extraVisibleCondition: false
            alternativeVisibleCondition: mouse.containsMouse
            text: Translation.tr("Click: try another site\nScroll up: lyrics earlier, scroll down: later")
        }
    }
}
