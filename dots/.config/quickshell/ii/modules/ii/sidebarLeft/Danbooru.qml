import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.sidebarLeft.anime
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell

/**
 * Danbooru results for the single fixed Remielle Dan search.
 * There is no custom tag input, provider picker or NSFW toggle.
 */
Item {
    id: danbooruRoot
    property real padding: 4

    readonly property var responses: Booru.responses
    property string previewDownloadPath: Directories.booruPreviews
    property string downloadPath: Directories.booruDownloads

    Component.onCompleted: {
        if (Booru.responses.length === 0) {
            Booru.makeRequest(1);
        }
    }

    function reload() {
        Booru.reload();
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: danbooruRoot.padding
        }
        spacing: danbooruRoot.padding

        Rectangle { // Fixed query bar
            Layout.fillWidth: true
            implicitHeight: queryRow.implicitHeight + 10
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer2

            RowLayout {
                id: queryRow
                anchors {
                    fill: parent
                    leftMargin: 8
                    rightMargin: 4
                }
                spacing: 6

                MaterialSymbol {
                    text: "search"
                    iconSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colPrimary
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Booru.fixedQuery
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer2
                }

                RippleButton {
                    id: refreshButton
                    implicitWidth: 30
                    implicitHeight: 30
                    buttonRadius: Appearance.rounding.full
                    enabled: Booru.runningRequests === 0
                    colBackground: Appearance.colors.colLayer2
                    colBackgroundHover: Appearance.colors.colLayer2Hover
                    colRipple: Appearance.colors.colLayer2Active

                    contentItem: MaterialSymbol {
                        anchors.centerIn: parent
                        horizontalAlignment: Text.AlignHCenter
                        iconSize: Appearance.font.pixelSize.normal
                        color: refreshButton.enabled ? Appearance.colors.colOnLayer2 : Appearance.colors.colOnLayer2Disabled
                        text: "refresh"
                    }

                    onClicked: Booru.reload()
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: booruResponseListView.width
                    height: booruResponseListView.height
                    radius: Appearance.rounding.small
                }
            }

            ScrollEdgeFade {
                z: 1
                target: booruResponseListView
                vertical: true
            }

            StyledListView { // Danbooru response pages
                id: booruResponseListView
                z: 0
                anchors.fill: parent
                spacing: 10
                clip: true

                touchpadScrollFactor: Config.options.interactions.scrolling.touchpadScrollFactor * 1.4
                mouseScrollFactor: Config.options.interactions.scrolling.mouseScrollFactor * 1.4

                model: ScriptModel {
                    values: danbooruRoot.responses
                }
                delegate: BooruResponse {
                    required property var modelData
                    responseData: modelData
                    previewDownloadPath: danbooruRoot.previewDownloadPath
                    downloadPath: danbooruRoot.downloadPath
                    onNextPageRequested: (page) => Booru.makeRequest(page)
                }
            }

            PagePlaceholder {
                id: placeholderItem
                z: 2
                shown: Booru.responses.length === 0 && Booru.runningRequests === 0
                icon: "bookmark_heart"
                title: Translation.tr("Danbooru")
                description: Booru.fixedQuery
                shape: MaterialShape.Shape.Bun
            }

            ScrollToBottomButton {
                z: 3
                target: booruResponseListView
            }

            MaterialLoadingIndicator {
                id: loadingIndicator
                z: 4
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: 20
                }
                loading: Booru.runningRequests > 0
                visible: loading
            }
        }
    }
}
