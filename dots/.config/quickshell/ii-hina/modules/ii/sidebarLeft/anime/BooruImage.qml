import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.utils
import qs.modules.common.widgets
import QtQml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Button {
    id: root
    property var imageData
    property var rowHeight
    property bool manualDownload: false
    property string previewDownloadPath
    property string downloadPath
    property string postActionLabel: Translation.tr("Open Danbooru post")
    property string downloadUserAgent: Booru.userAgent
    property bool preferPreviewForDisplay: false
    property int maxTagStringLineLength: 50
    property real imageRadius: Appearance.rounding.small

    readonly property string fullUrl: root.imageData?.original_url ?? root.imageData?.file_url ?? root.imageData?.sample_url ?? root.imageData?.preview_url ?? ""
    readonly property string postUrl: root.imageData?.post_url ?? (root.imageData?.id ? `https://danbooru.donmai.us/posts/${root.imageData.id}` : "")
    readonly property bool isVideo: ["mp4", "webm", "mov", "m4v", "mkv"].includes((root.imageData?.file_ext ?? "").toLowerCase())
    // Show the original image when it's a still, unless the provider supplies a lighter preview.
    readonly property string displayUrl: (root.isVideo || root.preferPreviewForDisplay)
        ? (root.imageData?.preview_url ?? root.imageData?.sample_url ?? root.fullUrl)
        : root.fullUrl
    function urlFileName(url, fallback) {
        const value = url ?? "";
        const lastSlash = value.lastIndexOf("/");
        const name = lastSlash >= 0 ? value.substring(lastSlash + 1) : fallback;
        try {
            return decodeURIComponent(name);
        } catch (e) {
            return name;
        }
    }
    readonly property string fileName: root.urlFileName(root.fullUrl, "image")
    readonly property string cacheFileName: root.urlFileName(root.displayUrl, "image")
    readonly property string filePath: `${root.previewDownloadPath}/${root.cacheFileName}`

    property bool showActions: false
    property bool previewReady: false
    ImageDownloaderProcess {
        id: imageDownloader
        running: root.manualDownload
        filePath: root.filePath
        sourceUrl: root.displayUrl
        downloadUserAgent: root.downloadUserAgent
        onDone: (path, width, height) => {
            root.previewReady = true
            if (!root.imageData.width || !root.imageData.height) {
                root.imageData.width = width
                root.imageData.height = height
                root.imageData.aspect_ratio = width / height
            }
        }
    }

    function openPost() {
        if (!root.postUrl || root.postUrl.length === 0) return;
        root.showActions = false;
        Hyprland.dispatch("hl.config({cursor = {no_warps = true}})");
        Qt.openUrlExternally(root.postUrl);
        Hyprland.dispatch("hl.config({cursor = {no_warps = false}})");
    }

    function openOriginal() {
        if (!root.fullUrl || root.fullUrl.length === 0) return;
        root.showActions = false;
        Hyprland.dispatch("hl.config({cursor = {no_warps = true}})");
        Qt.openUrlExternally(root.fullUrl);
        Hyprland.dispatch("hl.config({cursor = {no_warps = false}})");
    }

    function setAsBackground() {
        if (!root.fullUrl || root.fullUrl.length === 0) return;
        root.showActions = false;
        const targetDir = root.downloadPath;
        const targetPath = `${targetDir}/${root.fileName}`;
        const userAgent = root.downloadUserAgent;
        const userAgentHeader = userAgent ? ` -H 'User-Agent: ${StringUtils.shellSingleQuoteEscape(userAgent)}'` : "";
        const switchwall = Directories.wallpaperSwitchScriptPath;
        const script = [
            `mkdir -p '${StringUtils.shellSingleQuoteEscape(targetDir)}'`,
            `curl -fsSL '${StringUtils.shellSingleQuoteEscape(root.fullUrl)}'${userAgentHeader} -o '${StringUtils.shellSingleQuoteEscape(targetPath)}'`,
            `bash '${StringUtils.shellSingleQuoteEscape(switchwall)}' --image '${StringUtils.shellSingleQuoteEscape(targetPath)}'`,
            `notify-send -a 'Shell' '${StringUtils.shellSingleQuoteEscape(Translation.tr("Background updated"))}' '${StringUtils.shellSingleQuoteEscape(root.fileName)}'`
        ].join(" && ");
        Quickshell.execDetached(["bash", "-c", script]);
    }

    function setAsTerminalImage() {
        if (!root.fullUrl || root.fullUrl.length === 0 || root.isVideo) return;
        root.showActions = false;
        Quickshell.execDetached([
            "bash",
            Directories.setTerminalImageScriptPath,
            root.fullUrl,
            root.downloadUserAgent ?? ""
        ]);
    }

    StyledToolTip {
        text: `${StringUtils.wordWrap(root.imageData?.tooltip ?? root.imageData?.tags ?? "", root.maxTagStringLineLength)}`
    }

    onClicked: root.openPost()
    padding: 0
    implicitWidth: root.rowHeight * (root.imageData?.aspect_ratio ?? 16 / 9)
    implicitHeight: root.rowHeight

    background: Rectangle {
        implicitWidth: root.rowHeight * (root.imageData?.aspect_ratio ?? 16 / 9)
        implicitHeight: root.rowHeight
        radius: imageRadius
        color: Appearance.colors.colLayer2
    }

    contentItem: Item {
        anchors.fill: parent

        StyledImage {
            id: imageObject
            anchors.fill: parent
            width: root.rowHeight * (root.imageData?.aspect_ratio ?? 16 / 9)
            height: root.rowHeight
            fillMode: Image.PreserveAspectCrop
            // Qt's image loader doesn't send a User-Agent, which the CDN rejects,
            // so manualDownload loads the image via curl into the cache first.
            source: root.manualDownload ? (root.previewReady ? root.filePath : "") : root.displayUrl

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: root.rowHeight * (root.imageData?.aspect_ratio ?? 16 / 9)
                    height: root.rowHeight
                    radius: imageRadius
                }
            }
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: {
                root.showActions = true;
            }
        }

        RippleButton {
            id: menuButton
            anchors.top: parent.top
            anchors.right: parent.right
            property real buttonSize: 30
            anchors.margins: Math.max(root.imageRadius - buttonSize / 2, 8)
            implicitHeight: buttonSize
            implicitWidth: buttonSize

            buttonRadius: Appearance.rounding.full
            colBackground: Appearance.glass.card
            colBackgroundHover: Appearance.glass.controlHover
            colRipple: Appearance.glass.controlActive

            contentItem: MaterialSymbol {
                horizontalAlignment: Text.AlignHCenter
                iconSize: Appearance.font.pixelSize.large
                color: Appearance.m3colors.m3onSurface
                text: "more_vert"
            }

            onClicked: {
                root.showActions = !root.showActions
            }
        }

        Loader {
            id: contextMenuLoader
            active: root.showActions
            anchors.top: menuButton.bottom
            anchors.right: parent.right
            anchors.margins: 8

            sourceComponent: Item {
                width: contextMenu.width
                height: contextMenu.height

                StyledRectangularShadow {
                    target: contextMenu
                }
                Rectangle {
                    id: contextMenu
                    anchors.centerIn: parent
                    opacity: root.showActions ? 1 : 0
                    visible: opacity > 0
                    radius: Appearance.rounding.small
                    color: Appearance.glass.panelStrong
                    border.width: 1
                    border.color: Appearance.glass.border
                    implicitHeight: contextMenuColumnLayout.implicitHeight + radius * 2
                    implicitWidth: contextMenuColumnLayout.implicitWidth

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Appearance.animation.elementMoveFast.duration
                            easing.type: Appearance.animation.elementMoveFast.type
                            easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve
                        }
                    }

                    ColumnLayout {
                        id: contextMenuColumnLayout
                        anchors.centerIn: parent
                        spacing: 0

                        MenuButton {
                            id: openFileLinkButton
                            Layout.fillWidth: true
                            enabled: root.fullUrl.length > 0
                            buttonText: Translation.tr("Open original image")
                            onClicked: root.openOriginal()
                        }
                        MenuButton {
                            id: openPostButton
                            Layout.fillWidth: true
                            visible: root.postUrl.length > 0
                            buttonText: root.postActionLabel
                            enabled: root.postUrl.length > 0
                            onClicked: root.openPost()
                        }
                        MenuButton {
                            id: setBackgroundButton
                            Layout.fillWidth: true
                            enabled: root.fullUrl.length > 0
                            buttonText: Translation.tr("Set as background")
                            onClicked: root.setAsBackground()
                        }
                        MenuButton {
                            id: setTerminalImageButton
                            Layout.fillWidth: true
                            visible: !root.isVideo
                            enabled: root.fullUrl.length > 0
                            buttonText: Translation.tr("Set as terminal image")
                            onClicked: root.setAsTerminalImage()
                        }
                        MenuButton {
                            id: downloadButton
                            Layout.fillWidth: true
                            enabled: root.fullUrl.length > 0
                            buttonText: Translation.tr("Download original")
                            onClicked: {
                                root.showActions = false;
                                const targetPath = root.downloadPath;
                                const userAgent = root.downloadUserAgent
                                const userAgentHeader = userAgent ? ` -H 'User-Agent: ${StringUtils.shellSingleQuoteEscape(userAgent)}'` : ""
                                Quickshell.execDetached(["bash", "-c",
                                    `mkdir -p '${StringUtils.shellSingleQuoteEscape(targetPath)}' && curl -sSL '${StringUtils.shellSingleQuoteEscape(root.fullUrl)}'${userAgentHeader} -o '${StringUtils.shellSingleQuoteEscape(targetPath)}/${StringUtils.shellSingleQuoteEscape(root.fileName)}' && notify-send '${StringUtils.shellSingleQuoteEscape(Translation.tr("Download complete"))}' '${StringUtils.shellSingleQuoteEscape(targetPath)}/${StringUtils.shellSingleQuoteEscape(root.fileName)}' -a 'Shell'`
                                ])
                            }
                        }
                    }
                }
            }
        }
    }
}
