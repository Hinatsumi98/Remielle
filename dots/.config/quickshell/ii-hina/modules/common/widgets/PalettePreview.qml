pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.functions
import QtQuick
import Quickshell.Io

/**
 * The colors the shell would get from an image, without applying them.
 */
Row {
    id: root
    property string imagePath: ""
    property real swatchSize: 18
    property var palette: []
    property string mode: Config.options.appearance.palette.mode

    spacing: 4
    visible: root.palette.length > 0

    onImagePathChanged: {
        root.palette = [];
        refreshTimer.restart();
    }
    Component.onCompleted: refreshTimer.restart()

    Timer { // Skips images that are only passed over
        id: refreshTimer
        interval: 200
        onTriggered: {
            matugenProc.running = false;
            if (root.imagePath.length > 0) matugenProc.running = true;
        }
    }

    Process {
        id: matugenProc
        property string path: FileUtils.trimFileProtocol(root.imagePath)
        // Same options as apply-matugen.sh
        command: ["matugen", "image", matugenProc.path, "--mode", root.mode, "--type", Config.options.appearance.palette.type,
            "--source-color-index", "0", "--prefer", "saturation", "--fallback-color", "#ee9fbe",
            "--json", "hex", "--dry-run", "--quiet"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.length === 0) return;
                try {
                    const colors = JSON.parse(text).colors;
                    root.palette = ["primary", "primary_container", "secondary", "secondary_container", "tertiary", "surface_container_high", "surface"]
                        .map(role => colors[role].default.color);
                } catch (error) {
                    console.log("[PalettePreview] Could not read colors: " + error);
                }
            }
        }
    }

    Repeater {
        model: root.palette
        delegate: Rectangle {
            required property string modelData
            implicitWidth: root.swatchSize
            implicitHeight: root.swatchSize
            radius: width / 2
            color: modelData
            border.width: 1
            border.color: Appearance.glass.borderStrong
        }
    }
}
