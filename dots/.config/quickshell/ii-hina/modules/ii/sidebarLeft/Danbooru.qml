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
 * Danbooru results for the active theme. ratio:16/9 ~rating:g ~rating:s are
 * always fixed; extra tags can be added and looked up through Danbooru's tag API.
 */
Item {
    id: danbooruRoot
    property real padding: 4

    readonly property var responses: Booru.responses
    property string previewDownloadPath: Directories.booruPreviews
    property string downloadPath: Directories.booruDownloads

    function commitExtraTags() {
        Booru.setExtraTagsText(extraInput.text, true);
        suggestionTimer.stop();
        Booru.clearTagSuggestions();
        extraInput.focus = false;
    }

    function syncExtraInput() {
        const joined = Booru.extraTags.join(" ");
        if (extraInput.text !== joined) extraInput.text = joined;
    }

    Component.onCompleted: {
        if (Booru.responses.length === 0) {
            Booru.makeRequest(1);
        }
    }

    Connections {
        target: Booru
        function onExtraTagsChanged() {
            danbooruRoot.syncExtraInput();
        }
    }

    Timer {
        id: suggestionTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (extraInput.activeFocus) Booru.loadTagSuggestions(extraInput.text);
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

        Rectangle { // Fixed + custom query bar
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

        Rectangle { // Extra Danbooru tags input
            Layout.fillWidth: true
            implicitHeight: tagInputRow.implicitHeight + 10
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer2

            RowLayout {
                id: tagInputRow
                anchors {
                    fill: parent
                    leftMargin: 8
                    rightMargin: 4
                }
                spacing: 6

                MaterialSymbol {
                    text: "tag"
                    iconSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colPrimary
                }

                StyledTextInput {
                    id: extraInput
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    clip: true
                    text: Booru.extraTags.join(" ")
                    color: Appearance.colors.colOnLayer2
                    selectionColor: Appearance.colors.colSecondaryContainer
                    selectedTextColor: Appearance.m3colors.m3onSecondaryContainer
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    onTextEdited: suggestionTimer.restart()
                    onActiveFocusChanged: {
                        if (activeFocus) {
                            if (text.trim().length > 0) suggestionTimer.restart();
                            else Booru.loadTagSuggestions("");
                        } else {
                            suggestionTimer.stop();
                        }
                    }
                    Keys.onReturnPressed: (event) => {
                        danbooruRoot.commitExtraTags();
                        event.accepted = true;
                    }
                    Keys.onEnterPressed: (event) => {
                        danbooruRoot.commitExtraTags();
                        event.accepted = true;
                    }
                }

                RippleButton {
                    id: applyTagsButton
                    implicitWidth: 30
                    implicitHeight: 30
                    buttonRadius: Appearance.rounding.full
                    colBackground: Appearance.colors.colLayer2
                    colBackgroundHover: Appearance.colors.colLayer2Hover
                    colRipple: Appearance.colors.colLayer2Active

                    contentItem: MaterialSymbol {
                        anchors.centerIn: parent
                        horizontalAlignment: Text.AlignHCenter
                        iconSize: Appearance.font.pixelSize.normal
                        color: Appearance.colors.colOnLayer2
                        text: "check"
                    }

                    onClicked: danbooruRoot.commitExtraTags()
                }
            }
        }

        Flow { // Applied extra tag chips
            Layout.fillWidth: true
            visible: Booru.extraTags.length > 0
            spacing: 6

            Repeater {
                model: Booru.extraTags
                delegate: Rectangle {
                    id: tagChip
                    required property string modelData
                    implicitWidth: chipRow.implicitWidth + 12
                    implicitHeight: 26
                    radius: Appearance.rounding.full
                    color: Appearance.colors.colSecondaryContainer

                    RowLayout {
                        id: chipRow
                        anchors.centerIn: parent
                        spacing: 2

                        StyledText {
                            text: tagChip.modelData
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnSecondaryContainer
                        }

                        MaterialSymbol {
                            text: "close"
                            iconSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnSecondaryContainer

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Booru.removeExtraTag(tagChip.modelData);
                                    danbooruRoot.syncExtraInput();
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle { // Danbooru tag suggestions
            id: suggestionPanel
            Layout.fillWidth: true
            visible: Booru.loadingTagSuggestions || Booru.tagSuggestions.length > 0
            implicitHeight: suggestionColumn.implicitHeight + 10
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer1

            ColumnLayout {
                id: suggestionColumn
                anchors {
                    fill: parent
                    margins: 5
                }
                spacing: 2

                StyledText {
                    visible: Booru.loadingTagSuggestions
                    Layout.fillWidth: true
                    text: Translation.tr("Searching Danbooru tags…")
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer1Inactive
                }

                Repeater {
                    model: ScriptModel {
                        values: Booru.tagSuggestions.slice(0, 6)
                    }
                    delegate: RippleButton {
                        id: suggestionButton
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 30
                        buttonRadius: Appearance.rounding.small
                        colBackground: Appearance.colors.colLayer1
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        colRipple: Appearance.colors.colLayer1Active

                        contentItem: RowLayout {
                            spacing: 6

                            MaterialSymbol {
                                text: "add"
                                iconSize: Appearance.font.pixelSize.smaller
                                color: Appearance.colors.colPrimary
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: suggestionButton.modelData.name
                                elide: Text.ElideRight
                                font.pixelSize: Appearance.font.pixelSize.smaller
                                color: Appearance.colors.colOnLayer1
                            }

                            StyledText {
                                text: suggestionButton.modelData.category_name
                                font.pixelSize: Appearance.font.pixelSize.smallest
                                color: Appearance.colors.colOnLayer1Inactive
                            }

                            StyledText {
                                text: String(suggestionButton.modelData.post_count)
                                font.pixelSize: Appearance.font.pixelSize.smallest
                                color: Appearance.colors.colOnLayer1Inactive
                            }
                        }

                        onClicked: {
                            Booru.addExtraTag(suggestionButton.modelData.name);
                            danbooruRoot.syncExtraInput();
                            Booru.clearTagSuggestions();
                        }
                    }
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
