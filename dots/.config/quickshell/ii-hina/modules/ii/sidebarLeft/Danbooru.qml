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
 * Danbooru results for the active theme. Any query can be searched with free-form
 * tags (with autocomplete from Danbooru's tag API); type /api in the tag input to
 * connect an account and raise the search tag limit.
 */
Item {
    id: danbooruRoot
    property real padding: 4

    readonly property var responses: danbooruRoot.showFavorites ? ArtLibrary.favoritePages(["Danbooru"]) : Booru.responses
    readonly property bool apiMode: ApiKeys.hasCommand(extraInput.text)
    property string apiPreviousText: ""
    property string previewDownloadPath: Directories.booruPreviews
    property bool showFavorites: false
    property bool showHiddenTags: false

    function commitExtraTags() {
        if (ApiKeys.hasCommand(extraInput.text)) {
            danbooruRoot.submitApiCommand();
            return;
        }
        Booru.setExtraTagsText(extraInput.text, true);
        suggestionTimer.stop();
        Booru.clearTagSuggestions();
        extraInput.focus = false;
    }

    function submitApiCommand() {
        const text = extraInput.text;
        if (!ApiKeys.hasCommand(text)) return;
        suggestionTimer.stop();
        Booru.clearTagSuggestions();
        const restored = danbooruRoot.apiPreviousText.length > 0
            ? danbooruRoot.apiPreviousText
            : Booru.extraTags.join(" ");
        danbooruRoot.apiPreviousText = "";
        extraInput.text = restored;
        ApiKeys.runCommand(text);
    }

    function startApiCommand() {
        if (danbooruRoot.apiMode) {
            extraInput.forceActiveFocus();
            return;
        }
        danbooruRoot.apiPreviousText = extraInput.text;
        ApiKeys.clearMessage();
        extraInput.text = "/api ";
        Booru.clearTagSuggestions();
        suggestionTimer.stop();
        extraInput.forceActiveFocus();
    }

    function cancelApiCommand() {
        const restored = danbooruRoot.apiPreviousText.length > 0
            ? danbooruRoot.apiPreviousText
            : Booru.extraTags.join(" ");
        danbooruRoot.apiPreviousText = "";
        extraInput.text = restored;
        ApiKeys.clearMessage();
    }

    function syncExtraInput() {
        if (danbooruRoot.apiMode) return;
        const joined = Booru.extraTags.join(" ");
        if (extraInput.text !== joined) extraInput.text = joined;
    }

    Component.onCompleted: {
        if (Booru.responses.length === 0 && Booru.runningRequests === 0 && Booru.pendingPage <= 0) {
            Booru.makeRequest(1);
        }
    }

    Connections {
        target: Booru
        function onExtraTagsChanged() {
            danbooruRoot.syncExtraInput();
        }
        function onRequestGenerationChanged() { // A new search was started
            danbooruRoot.showFavorites = false;
        }
    }

    Timer {
        id: suggestionTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (extraInput.activeFocus && !danbooruRoot.apiMode) Booru.loadTagSuggestions(extraInput.text);
        }
    }

    function reload() {
        Booru.reload();
    }

    component ToggleChip: RippleButton {
        id: chip
        property string label
        property bool active: false

        implicitWidth: chipText.implicitWidth + 16
        implicitHeight: 24
        padding: 0
        buttonRadius: Appearance.rounding.full
        colBackground: chip.active ? Appearance.colors.colSecondaryContainer : Appearance.colors.colLayer2
        colBackgroundHover: chip.active ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colLayer2Hover
        colRipple: chip.active ? Appearance.colors.colSecondaryContainerActive : Appearance.colors.colLayer2Active

        contentItem: StyledText {
            id: chipText
            horizontalAlignment: Text.AlignHCenter // contentItem is stretched to the button, so centerIn has no effect
            text: chip.label
            font.pixelSize: Appearance.font.pixelSize.smallest
            color: chip.active ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer2
        }
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: danbooruRoot.padding
        }
        spacing: danbooruRoot.padding

        Rectangle { // Current query summary bar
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
                spacing: 4

                MaterialSymbol {
                    text: "search"
                    iconSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colPrimary
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Booru.effectiveQueryString.length > 0 ? Booru.effectiveQueryString : Translation.tr("All posts")
                    elide: Text.ElideRight
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer2
                }

                ApiInputBoxIndicator {
                    visible: ApiKeys.danbooruConnected
                    icon: "key"
                    text: ApiKeys.danbooruLogin
                    tooltipText: Translation.tr("Danbooru account connected. Type /api clear to disconnect.")
                }

                ApiCommandButton {
                    buttonText: "/api"
                    onClicked: danbooruRoot.startApiCommand()
                    StyledToolTip {
                        text: Translation.tr("Connect a Danbooru account (raises tag limit)")
                    }
                }

                SidebarIconButton {
                    iconName: "bookmark_add"
                    tooltip: Translation.tr("Save this search")
                    enabled: Booru.extraTags.length > 0
                    onClicked: ArtLibrary.saveSearch(Booru.providerName, Booru.searchName(), Booru.searchState())
                }

                SidebarIconButton {
                    iconName: "visibility_off"
                    tooltip: Translation.tr("Hidden tags")
                    toggled: danbooruRoot.showHiddenTags
                    onClicked: danbooruRoot.showHiddenTags = !danbooruRoot.showHiddenTags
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

        Flow { // Danbooru rating filter
            Layout.fillWidth: true
            spacing: 6

            ToggleChip {
                id: sfwFilterChip
                label: Translation.tr("SFW")
                active: !Booru.nsfwFilter
                onClicked: Booru.setNsfwFilter(false)
                StyledToolTip {
                    text: Booru.ratingGate
                        ? Translation.tr("General rating only (rating:g)")
                        : Translation.tr("General and Safe ratings only (rating:g,s)")
                }
            }
            ToggleChip {
                id: nsfwFilterChip
                label: Translation.tr("NSFW")
                active: Booru.nsfwFilter
                onClicked: Booru.setNsfwFilter(true)
                StyledToolTip {
                    text: Translation.tr("Show all ratings (g, s, q, e)")
                }
            }
            ToggleChip {
                label: Translation.tr("Favorites")
                active: danbooruRoot.showFavorites
                onClicked: danbooruRoot.showFavorites = !danbooruRoot.showFavorites
            }
        }

        SavedSearches {
            Layout.fillWidth: true
            service: Booru
        }

        HiddenTagsPanel {
            Layout.fillWidth: true
            visible: danbooruRoot.showHiddenTags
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

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: extraInput.implicitHeight

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        visible: extraInput.text.length === 0
                        text: Translation.tr("Add tags or /api …")
                        elide: Text.ElideRight
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colSubtext
                    }

                    StyledTextInput {
                        id: extraInput
                        anchors.fill: parent
                        clip: true
                        verticalAlignment: TextInput.AlignVCenter
                        text: Booru.extraTags.join(" ")
                        color: Appearance.colors.colOnLayer2
                        selectionColor: Appearance.colors.colSecondaryContainer
                        selectedTextColor: Appearance.m3colors.m3onSecondaryContainer
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        onTextEdited: {
                            if (ApiKeys.hasCommand(text)) {
                                suggestionTimer.stop();
                                Booru.clearTagSuggestions();
                            } else {
                                suggestionTimer.restart();
                            }
                        }
                        onActiveFocusChanged: {
                            if (activeFocus) {
                                if (ApiKeys.hasCommand(text)) {
                                    suggestionTimer.stop();
                                    Booru.clearTagSuggestions();
                                } else if (text.trim().length > 0) {
                                    suggestionTimer.restart();
                                } else {
                                    Booru.loadTagSuggestions("");
                                }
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
                        Keys.onEscapePressed: (event) => {
                            if (danbooruRoot.apiMode) danbooruRoot.cancelApiCommand();
                            event.accepted = true;
                        }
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
                        text: danbooruRoot.apiMode ? "key" : "check"
                    }

                    onClicked: danbooruRoot.commitExtraTags()
                }
            }
        }

        ApiCommandPanel {
            Layout.fillWidth: true
            visible: danbooruRoot.apiMode || ApiKeys.message.length > 0
        }

        Flow { // Applied extra tag chips
            Layout.fillWidth: true
            visible: Booru.extraTags.length > 0 && !danbooruRoot.apiMode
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
            visible: !danbooruRoot.apiMode && (Booru.loadingTagSuggestions || Booru.tagSuggestions.length > 0)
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
                    providerName: danbooruRoot.showFavorites ? Translation.tr("Favorites") : Booru.providerName
                    onNextPageRequested: (page) => Booru.makeRequest(page)
                }
            }

            PagePlaceholder {
                id: placeholderItem
                z: 2
                shown: danbooruRoot.responses.length === 0 && (danbooruRoot.showFavorites || Booru.runningRequests === 0)
                icon: danbooruRoot.showFavorites ? "favorite" : "bookmark_heart"
                title: danbooruRoot.showFavorites ? Translation.tr("No favorites yet") : Translation.tr("Danbooru")
                description: danbooruRoot.showFavorites ? Translation.tr("Use the heart on an image to keep it here") : Booru.effectiveQueryString.length > 0 ? Booru.effectiveQueryString : Translation.tr("Search Danbooru tags or type /api to connect")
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
                loading: Booru.runningRequests > 0 && !danbooruRoot.showFavorites
                visible: loading
            }
        }
    }
}
