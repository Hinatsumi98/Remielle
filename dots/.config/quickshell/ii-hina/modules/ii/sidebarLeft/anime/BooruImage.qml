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

Button {
    id: root
    property var imageData
    property var rowHeight
    property bool manualDownload: false
    property string previewDownloadPath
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
    readonly property string cacheFileName: ArtLibrary.fileName(root.displayUrl)
    readonly property string artist: ArtLibrary.artistName(root.imageData?.artist)
    readonly property bool favorite: ArtLibrary.isFavorite(root.imageData)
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

    // Without moving the mouse to the browser's window, which gets the focus a moment later
    function openInBrowser(url) {
        Quickshell.execDetached(["bash", "-c", `hyprctl eval 'hl.config({cursor = {no_warps = true}})'; xdg-open "$1"; sleep 1; hyprctl eval 'hl.config({cursor = {no_warps = false}})'`, "bash", String(url)]);
    }

    function openPost() {
        if (!root.postUrl || root.postUrl.length === 0) return;
        root.showActions = false;
        root.openInBrowser(root.postUrl);
    }

    function openOriginal() {
        if (!root.fullUrl || root.fullUrl.length === 0) return;
        root.showActions = false;
        root.openInBrowser(root.fullUrl);
    }

    function save(options) {
        root.showActions = false;
        ArtLibrary.save(root.imageData, options);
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

        RippleButton {
            id: favoriteButton
            anchors {
                top: parent.top
                left: parent.left
                margins: menuButton.anchors.margins
            }
            visible: root.favorite || root.hovered || favoriteButton.hovered
            implicitHeight: menuButton.buttonSize
            implicitWidth: menuButton.buttonSize
            buttonRadius: Appearance.rounding.full
            colBackground: Appearance.glass.card
            colBackgroundHover: Appearance.glass.controlHover
            colRipple: Appearance.glass.controlActive
            onClicked: ArtLibrary.toggleFavorite(root.imageData)

            contentItem: MaterialSymbol {
                horizontalAlignment: Text.AlignHCenter
                iconSize: Appearance.font.pixelSize.large
                fill: root.favorite ? 1 : 0
                color: root.favorite ? Appearance.colors.colPrimary : Appearance.m3colors.m3onSurface
                text: "favorite"
            }
        }

        // A popup, so the menu isn't cut off by the tile or covered by the next row
        Loader {
            anchors.fill: parent
            active: root.showActions
            sourceComponent: Popup {
                id: contextMenu
                x: parent.width - width - 8
                y: menuButton.y + menuButton.height + 4
                margins: 12
                padding: 0
                topPadding: Appearance.rounding.small
                bottomPadding: Appearance.rounding.small
                visible: true
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                onClosed: root.showActions = false

                enter: Transition {
                    NumberAnimation {
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: Appearance.animation.elementMoveFast.duration
                    }
                }

                background: Rectangle {
                    radius: Appearance.rounding.small
                    color: Appearance.glass.settingsMenu
                    border.width: 1
                    border.color: Appearance.glass.border

                    GlassSheen {
                        radius: parent.radius
                    }
                }

                contentItem: ColumnLayout {
                    spacing: 0

                    StyledText {
                        Layout.maximumWidth: 240
                        Layout.leftMargin: 14
                        Layout.rightMargin: 14
                        Layout.bottomMargin: 6
                        visible: root.artist.length > 0
                        text: Translation.tr("Art by %1").arg(root.artist)
                        elide: Text.ElideRight
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colOnLayer1
                    }
                    PalettePreview {
                        Layout.leftMargin: 14
                        Layout.rightMargin: 14
                        Layout.bottomMargin: 6
                        imagePath: root.showActions && root.previewReady ? root.filePath : ""
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        buttonText: root.favorite ? Translation.tr("Remove from favorites") : Translation.tr("Add to favorites")
                        onClicked: {
                            root.showActions = false;
                            ArtLibrary.toggleFavorite(root.imageData);
                        }
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        enabled: root.fullUrl.length > 0
                        buttonText: Translation.tr("Set as background")
                        onClicked: root.save({ apply: true })
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        visible: !root.isVideo
                        enabled: root.fullUrl.length > 0
                        buttonText: Translation.tr("Upscale and set as background")
                        onClicked: root.save({ apply: true, upscale: true })
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        visible: !root.isVideo
                        enabled: root.fullUrl.length > 0
                        buttonText: Translation.tr("Set as terminal image")
                        onClicked: root.setAsTerminalImage()
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        enabled: root.fullUrl.length > 0
                        buttonText: Translation.tr("Download original")
                        onClicked: root.save({})
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        enabled: root.fullUrl.length > 0
                        buttonText: Translation.tr("Open original image")
                        onClicked: root.openOriginal()
                    }
                    MenuButton {
                        Layout.fillWidth: true
                        visible: root.postUrl.length > 0
                        buttonText: root.postActionLabel
                        onClicked: root.openPost()
                    }
                }
            }
        }
    }
}
