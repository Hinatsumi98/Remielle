pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

Rectangle {
    id: root
    signal close()
    property var files: [] // { path, time }
    property bool loaded: false
    property string copied: ""
    readonly property string savePath: FileUtils.trimFileProtocol(Config.options.screenSnip.savePath)
        .replace(/^~(?=\/|$)/, FileUtils.trimFileProtocol(Directories.home))

    color: Appearance.glass.panel
    border.width: 1
    border.color: Appearance.glass.borderAccent
    radius: Appearance.rounding.windowRounding
    focus: true
    Keys.onEscapePressed: root.close()

    function copy(path) {
        Quickshell.execDetached(["bash", "-c", 'wl-copy --type "$(file -b --mime-type -- "$1")" < "$1"', "bash", path]);
        root.copied = path;
        copiedTimer.restart();
    }

    function edit(path) {
        const editor = Config.options.regionSelector.annotation.useSatty ? "satty" : "swappy";
        Quickshell.execDetached(["bash", "-c", '"$1" -f "$2" || notify-send -a Shell "$3"', "bash", editor, path,
            Translation.tr("Couldn't open %1").arg(editor)]);
        root.close();
    }

    function pin(path) {
        pinProc.path = path;
        pinProc.running = true;
    }

    Timer {
        id: copiedTimer
        interval: 1500
        onTriggered: root.copied = ""
    }

    Process {
        running: true
        command: ["bash", "-c", `
            for dir in "$(xdg-user-dir PICTURES)/Screenshots" "$1"; do [ -n "$dir" ] && [ -d "$dir" ] && realpath "$dir"; done | sort -u |
                while IFS= read -r dir; do find "$dir" -maxdepth 1 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \\) -printf '%T@\\t%p\\n'; done | sort -rn | head -60
        `, "bash", root.savePath]
        stdout: StdioCollector {
            onStreamFinished: {
                root.files = text.split("\n").filter(Boolean).map(line => {
                    const tab = line.indexOf("\t");
                    return { time: Number(line.slice(0, tab)) * 1000, path: line.slice(tab + 1) };
                });
                root.loaded = true;
            }
        }
    }

    Process { // The floating image needs a scale, so look at the width first
        id: pinProc
        property string path
        command: ["magick", "identify", "-format", "%w", `${pinProc.path}[0]`]
        stdout: StdioCollector {
            onStreamFinished: {
                const states = Persistent.states.overlay;
                Config.options.overlay.floatingImage.scale = Math.max(0.1, Math.min(1, 480 / (Number(text) || 960)));
                Config.options.overlay.floatingImage.imageSource = "file://" + pinProc.path.split("/").map(encodeURIComponent).join("/");
                states.floatingImage.pinned = true;
                if (!states.open.includes("floatingImage")) states.open = [...states.open, "floatingImage"];
                root.close();
            }
        }
    }

    GlassSheen {
        anchors.fill: parent
        radius: parent.radius
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Screenshots")
                color: Appearance.colors.colOnLayer0
                font {
                    family: Appearance.font.family.title
                    pixelSize: Appearance.font.pixelSize.title
                    variableAxes: Appearance.font.variableAxes.title
                }
            }
            RippleButton {
                implicitWidth: 36
                implicitHeight: 36
                buttonRadius: Appearance.rounding.full
                onClicked: root.close()
                contentItem: MaterialSymbol {
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "close"
                    iconSize: Appearance.font.pixelSize.title
                    color: Appearance.colors.colOnLayer0
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.files.length === 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: !root.loaded ? Translation.tr("Loading...") : root.savePath.length > 0
                ? Translation.tr("No saved screenshots yet")
                : Translation.tr("No saved screenshots yet\nCtrl+Print saves the whole screen. To keep Super+Shift+S snips too, set a screenshot path in Settings → Services.")
        }

        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: root.files.length > 0
            clip: true
            cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 230)))
            cellHeight: 190
            model: root.files
            ScrollBar.vertical: StyledScrollBar {}

            delegate: Item {
                id: shot
                required property var modelData
                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 5
                    radius: Appearance.rounding.small
                    color: Appearance.colors.colLayer1

                    Image {
                        id: preview
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            bottom: actions.top
                            margins: 6
                        }
                        source: "file://" + shot.modelData.path.split("/").map(encodeURIComponent).join("/")
                        sourceSize.width: 320
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        MouseArea {
                            id: previewMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Qt.openUrlExternally(preview.source);
                                root.close();
                            }
                            StyledToolTip {
                                extraVisibleCondition: false
                                alternativeVisibleCondition: previewMouse.containsMouse
                                text: Qt.locale().toString(new Date(shot.modelData.time), "ddd d MMM, hh:mm")
                            }
                        }
                    }

                    Row {
                        id: actions
                        anchors {
                            bottom: parent.bottom
                            horizontalCenter: parent.horizontalCenter
                            bottomMargin: 4
                        }
                        Repeater {
                            model: [
                                { icon: root.copied === shot.modelData.path ? "check" : "content_copy", tip: Translation.tr("Copy"), run: root.copy },
                                { icon: "edit", tip: Translation.tr("Edit"), run: root.edit },
                                { icon: "keep", tip: Translation.tr("Pin on top\nSuper+G to move or close it"), run: root.pin },
                                ...(KdeConnect.activeDevice ? [{ icon: "send_to_mobile", tip: Translation.tr("Send to %1").arg(KdeConnect.activeDevice.name),
                                    run: path => KdeConnect.sendFile(KdeConnect.activeDevice, path) }] : [])
                            ]
                            delegate: RippleButton {
                                id: actionButton
                                required property var modelData
                                implicitWidth: 34
                                implicitHeight: 34
                                buttonRadius: Appearance.rounding.full
                                colBackground: "transparent"
                                onClicked: actionButton.modelData.run(shot.modelData.path)
                                contentItem: MaterialSymbol {
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: actionButton.modelData.icon
                                    iconSize: Appearance.font.pixelSize.larger
                                    color: Appearance.colors.colOnLayer1
                                }
                                StyledToolTip {
                                    text: actionButton.modelData.tip
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    Component.onCompleted: KdeConnect.refresh()
}
