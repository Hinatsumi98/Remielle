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
 * Wallpaper search for the active theme. Supports Wallhaven (default) and
 * Konachan modes with provider-specific toggleable filters.
 */
Item {
    id: wallpaperRoot
    property real padding: 4

    readonly property string mode: Config.options?.sidebar?.wallpaper?.mode === "konachan" ? "konachan" : "wallhaven"
    readonly property var activeService: wallpaperRoot.mode === "konachan" ? Konachan : Wallhaven
    readonly property var responses: wallpaperRoot.showFavorites
        ? ArtLibrary.favoritePages(["Wallhaven", "Konachan"])
        : wallpaperRoot.activeService.responses
    readonly property bool activeFiltersActive: wallpaperRoot.activeService.filtersActive
    readonly property string activePostActionLabel: wallpaperRoot.mode === "konachan"
        ? Translation.tr("Open Konachan page")
        : Translation.tr("Open Wallhaven page")
    readonly property string activeEmptyDescription: wallpaperRoot.activeService.query.length > 0
        ? wallpaperRoot.activeService.query
        : (wallpaperRoot.mode === "konachan"
            ? Translation.tr("Search Konachan tags")
            : Translation.tr("Search Wallhaven wallpapers"))
    readonly property bool filterPanelVisible: wallpaperRoot.filtersExpanded
    property bool filtersExpanded: false
    property string previewDownloadPath: Directories.booruPreviews
    property bool showFavorites: false

    readonly property var minResolutionOptions: [
        { "label": Translation.tr("720p"), "value": "1280x720" },
        { "label": Translation.tr("1080p"), "value": "1920x1080" },
        { "label": Translation.tr("1440p"), "value": "2560x1440" },
        { "label": Translation.tr("4K"), "value": "3840x2160" },
        { "label": Translation.tr("Ultrawide"), "value": "3440x1440" }
    ]
    readonly property var wallhavenSortingOptions: [
        { "label": Translation.tr("Relevance"), "value": "relevance" },
        { "label": Translation.tr("Random"), "value": "random" },
        { "label": Translation.tr("Date added"), "value": "date_added" },
        { "label": Translation.tr("Views"), "value": "views" },
        { "label": Translation.tr("Favorites"), "value": "favorites" },
        { "label": Translation.tr("Toplist"), "value": "toplist" }
    ]
    readonly property var wallhavenTopRangeOptions: [
        { "label": Translation.tr("Day"), "value": "1d" },
        { "label": Translation.tr("3 days"), "value": "3d" },
        { "label": Translation.tr("Week"), "value": "1w" },
        { "label": Translation.tr("Month"), "value": "1M" },
        { "label": Translation.tr("3 months"), "value": "3M" },
        { "label": Translation.tr("6 months"), "value": "6M" },
        { "label": Translation.tr("Year"), "value": "1y" }
    ]
    readonly property var konachanRatingOptions: [
        { "label": Translation.tr("All"), "value": "all" },
        { "label": Translation.tr("Safe"), "value": "safe" },
        { "label": Translation.tr("Questionable"), "value": "questionable" },
        { "label": Translation.tr("Explicit"), "value": "explicit" }
    ]
    readonly property var konachanSortingOptions: [
        { "label": Translation.tr("Newest"), "value": "date_desc" },
        { "label": Translation.tr("Oldest"), "value": "date_asc" },
        { "label": Translation.tr("Top score"), "value": "score_desc" },
        { "label": Translation.tr("Low score"), "value": "score_asc" },
        { "label": Translation.tr("Random"), "value": "random" }
    ]
    readonly property var konachanMinScoreOptions: [10, 50, 100, 250, 500, 1000]

    function serviceForMode(mode) {
        return mode === "konachan" ? Konachan : Wallhaven;
    }

    function ensureLoaded(service) {
        if (service.responses.length === 0 && service.runningRequests === 0 && service.pendingPage <= 0) {
            service.makeRequest(1);
        }
    }

    function switchMode(nextMode) {
        if (nextMode !== "wallhaven" && nextMode !== "konachan") return;
        wallpaperRoot.showFavorites = false;
        if (wallpaperRoot.mode === nextMode) return;
        queryTimer.stop();
        Config.options.sidebar.wallpaper.mode = nextMode;
        const service = wallpaperRoot.serviceForMode(nextMode);
        queryInput.text = service.query;
        wallpaperRoot.ensureLoaded(service);
    }

    function commitQuery() {
        queryTimer.stop();
        wallpaperRoot.activeService.setQuery(queryInput.text);
        queryInput.focus = false;
    }

    Component.onCompleted: {
        queryInput.text = wallpaperRoot.activeService.query;
        wallpaperRoot.ensureLoaded(wallpaperRoot.activeService);
    }

    Connections {
        target: wallpaperRoot.activeService
        function onRequestGenerationChanged() { // A new search was started
            wallpaperRoot.showFavorites = false;
        }
        function onQueryChanged() {
            if (queryInput.text !== wallpaperRoot.activeService.query) {
                queryInput.text = wallpaperRoot.activeService.query;
            }
        }
    }

    Timer {
        id: queryTimer
        interval: 450
        repeat: false
        onTriggered: {
            wallpaperRoot.activeService.setQuery(queryInput.text);
        }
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

    component FilterLabel: StyledText {
        Layout.fillWidth: true
        font.pixelSize: Appearance.font.pixelSize.smallest
        color: Appearance.colors.colOnLayer1Inactive
    }

    ColumnLayout {
        anchors {
            fill: parent
            margins: wallpaperRoot.padding
        }
        spacing: wallpaperRoot.padding

        RowLayout { // Wallpaper provider mode switcher
            Layout.fillWidth: true
            spacing: wallpaperRoot.padding

            ToggleChip {
                Layout.fillWidth: true
                label: Translation.tr("Wallhaven")
                active: wallpaperRoot.mode === "wallhaven" && !wallpaperRoot.showFavorites
                onClicked: wallpaperRoot.switchMode("wallhaven")
            }
            ToggleChip {
                Layout.fillWidth: true
                label: Translation.tr("Konachan")
                active: wallpaperRoot.mode === "konachan" && !wallpaperRoot.showFavorites
                onClicked: wallpaperRoot.switchMode("konachan")
            }
            ToggleChip {
                Layout.fillWidth: true
                label: Translation.tr("Favorites")
                active: wallpaperRoot.showFavorites
                onClicked: wallpaperRoot.showFavorites = !wallpaperRoot.showFavorites
            }
        }

        Rectangle { // Search query bar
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

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: queryInput.implicitHeight

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        visible: queryInput.text.length === 0
                        text: wallpaperRoot.mode === "konachan"
                            ? Translation.tr("Search Konachan tags…")
                            : Translation.tr("Search Wallhaven wallpapers…")
                        elide: Text.ElideRight
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colSubtext
                    }

                    StyledTextInput {
                        id: queryInput
                        anchors.fill: parent
                        clip: true
                        verticalAlignment: TextInput.AlignVCenter
                        color: Appearance.colors.colOnLayer2
                        selectionColor: Appearance.colors.colSecondaryContainer
                        selectedTextColor: Appearance.m3colors.m3onSecondaryContainer
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        onTextEdited: {
                            queryTimer.restart();
                        }
                        onActiveFocusChanged: {
                            if (!activeFocus) {
                                queryTimer.stop();
                                wallpaperRoot.activeService.setQuery(text);
                            }
                        }
                        Keys.onReturnPressed: (event) => {
                            wallpaperRoot.commitQuery();
                            event.accepted = true;
                        }
                        Keys.onEnterPressed: (event) => {
                            wallpaperRoot.commitQuery();
                            event.accepted = true;
                        }
                    }
                }

                SidebarIconButton {
                    iconName: "bookmark_add"
                    tooltip: Translation.tr("Save this search")
                    enabled: wallpaperRoot.activeService.query.length > 0 || wallpaperRoot.activeFiltersActive
                    onClicked: {
                        const service = wallpaperRoot.activeService;
                        ArtLibrary.saveSearch(service.providerName, service.searchName(), service.searchState());
                    }
                }

                RippleButton {
                    id: filterButton
                    implicitWidth: 30
                    implicitHeight: 30
                    buttonRadius: Appearance.rounding.full
                    toggled: wallpaperRoot.filtersExpanded
                    colBackground: Appearance.colors.colLayer2
                    colBackgroundHover: Appearance.colors.colLayer2Hover
                    colRipple: Appearance.colors.colLayer2Active
                    colBackgroundToggled: Appearance.colors.colSecondaryContainer
                    colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                    colRippleToggled: Appearance.colors.colSecondaryContainerActive

                    contentItem: MaterialSymbol {
                        anchors.centerIn: parent
                        horizontalAlignment: Text.AlignHCenter
                        iconSize: Appearance.font.pixelSize.normal
                        color: filterButton.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer2
                        text: "tune"
                    }

                    onClicked: wallpaperRoot.filtersExpanded = !wallpaperRoot.filtersExpanded

                    Rectangle {
                        visible: wallpaperRoot.activeFiltersActive
                        anchors {
                            top: parent.top
                            right: parent.right
                            topMargin: 3
                            rightMargin: 3
                        }
                        implicitWidth: 7
                        implicitHeight: 7
                        radius: 3.5
                        color: Appearance.colors.colPrimary
                    }

                    StyledToolTip {
                        text: Translation.tr("Toggle %1 filters").arg(wallpaperRoot.activeService.providerName)
                    }
                }

                RippleButton {
                    id: refreshButton
                    implicitWidth: 30
                    implicitHeight: 30
                    buttonRadius: Appearance.rounding.full
                    enabled: wallpaperRoot.activeService.runningRequests === 0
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

                    onClicked: wallpaperRoot.activeService.reload()
                }
            }
        }

        SavedSearches {
            Layout.fillWidth: true
            service: wallpaperRoot.activeService
        }

        Rectangle { // Collapsible provider filters
            id: filterPanel
            Layout.fillWidth: true
            visible: wallpaperRoot.filterPanelVisible
            implicitHeight: Math.min(filterFlickable.contentHeight + 10, 360)
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer1
            clip: true

            Flickable {
                id: filterFlickable
                anchors {
                    fill: parent
                    margins: 5
                }
                contentWidth: width
                contentHeight: filterColumn.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: filterColumn
                    width: filterFlickable.width
                    spacing: 5

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        StyledText {
                            Layout.fillWidth: true
                            text: Translation.tr("%1 filters").arg(wallpaperRoot.activeService.providerName)
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnLayer1
                        }

                        RippleButton {
                            visible: wallpaperRoot.activeFiltersActive
                            implicitWidth: resetChipText.implicitWidth + 12
                            implicitHeight: 22
                            padding: 0
                            buttonRadius: Appearance.rounding.small
                            colBackground: Appearance.colors.colLayer2
                            colBackgroundHover: Appearance.colors.colLayer2Hover
                            colRipple: Appearance.colors.colLayer2Active
                            contentItem: StyledText {
                                id: resetChipText
                                horizontalAlignment: Text.AlignHCenter
                                text: Translation.tr("Reset")
                                font.pixelSize: Appearance.font.pixelSize.smallest
                                color: Appearance.colors.colOnLayer2
                            }
                            onClicked: wallpaperRoot.activeService.resetFilters()
                        }

                        RippleButton {
                            implicitWidth: 22
                            implicitHeight: 22
                            padding: 0
                            buttonRadius: Appearance.rounding.full
                            colBackground: Appearance.colors.colLayer1
                            colBackgroundHover: Appearance.colors.colLayer1Hover
                            colRipple: Appearance.colors.colLayer1Active
                            contentItem: MaterialSymbol {
                                anchors.centerIn: parent
                                iconSize: Appearance.font.pixelSize.smaller
                                color: Appearance.colors.colOnLayer1
                                text: "close"
                            }
                            onClicked: wallpaperRoot.filtersExpanded = false
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: wallpaperRoot.mode === "wallhaven"
                        spacing: 5

                        FilterLabel { text: Translation.tr("Categories") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("General")
                                active: Wallhaven.categoryGeneral
                                onClicked: Wallhaven.toggleCategory("general")
                            }
                            ToggleChip {
                                label: Translation.tr("Anime")
                                active: Wallhaven.categoryAnime
                                onClicked: Wallhaven.toggleCategory("anime")
                            }
                            ToggleChip {
                                label: Translation.tr("People")
                                active: Wallhaven.categoryPeople
                                onClicked: Wallhaven.toggleCategory("people")
                            }
                        }

                        FilterLabel { text: Translation.tr("Purity") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("SFW")
                                active: Wallhaven.puritySfw
                                onClicked: Wallhaven.togglePurity("sfw")
                            }
                            ToggleChip {
                                label: Translation.tr("Sketchy")
                                active: Wallhaven.puritySketchy
                                onClicked: Wallhaven.togglePurity("sketchy")
                            }
                            ToggleChip {
                                label: Translation.tr("NSFW")
                                active: Wallhaven.purityNsfw
                                onClicked: Wallhaven.togglePurity("nsfw")
                            }
                        }
                        StyledText {
                            Layout.fillWidth: true
                            visible: Wallhaven.purityNsfw
                            text: Translation.tr("Wallhaven needs its own API key for NSFW results.")
                            wrapMode: Text.WordWrap
                            font.pixelSize: Appearance.font.pixelSize.smallest
                            color: Appearance.colors.colError
                        }

                        FilterLabel { text: Translation.tr("Sorting") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            Repeater {
                                model: wallpaperRoot.wallhavenSortingOptions
                                delegate: ToggleChip {
                                    required property var modelData
                                    label: modelData.label
                                    active: Wallhaven.sorting === modelData.value
                                    onClicked: Wallhaven.setSorting(modelData.value)
                                }
                            }
                        }

                        FilterLabel {
                            visible: Wallhaven.sorting === "toplist"
                            text: Translation.tr("Toplist range")
                        }
                        Flow {
                            Layout.fillWidth: true
                            visible: Wallhaven.sorting === "toplist"
                            spacing: 4
                            Repeater {
                                model: wallpaperRoot.wallhavenTopRangeOptions
                                delegate: ToggleChip {
                                    required property var modelData
                                    label: modelData.label
                                    active: Wallhaven.topRange === modelData.value
                                    onClicked: Wallhaven.setTopRange(modelData.value)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Order") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("Descending")
                                active: Wallhaven.order === "desc"
                                onClicked: Wallhaven.setOrder("desc")
                            }
                            ToggleChip {
                                label: Translation.tr("Ascending")
                                active: Wallhaven.order === "asc"
                                onClicked: Wallhaven.setOrder("asc")
                            }
                        }

                        FilterLabel { text: Translation.tr("Aspect ratio") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            Repeater {
                                model: Wallhaven.ratioOptions
                                delegate: ToggleChip {
                                    required property string modelData
                                    label: modelData.replace("x", ":")
                                    active: Wallhaven.ratios.includes(modelData)
                                    onClicked: Wallhaven.toggleRatio(modelData)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Minimum resolution") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("Any")
                                active: Wallhaven.atleast.length === 0
                                onClicked: {
                                    if (Wallhaven.atleast.length > 0) Wallhaven.setAtleast("");
                                }
                            }
                            Repeater {
                                model: wallpaperRoot.minResolutionOptions
                                delegate: ToggleChip {
                                    required property var modelData
                                    label: modelData.label
                                    active: Wallhaven.atleast === modelData.value
                                    onClicked: Wallhaven.setAtleast(modelData.value)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Exact resolution") }
                        Flow {
                            Layout.fillWidth: true
                            visible: Wallhaven.resolutions.length > 0
                            spacing: 4
                            Repeater {
                                model: Wallhaven.resolutions
                                delegate: ToggleChip {
                                    required property string modelData
                                    label: modelData
                                    active: true
                                    onClicked: Wallhaven.toggleResolution(modelData)
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Appearance.rounding.small
                                color: Appearance.colors.colLayer2

                                StyledText {
                                    anchors {
                                        left: parent.left
                                        verticalCenter: parent.verticalCenter
                                        leftMargin: 8
                                    }
                                    visible: resolutionInput.text.length === 0
                                    text: Translation.tr("WxH, e.g. 1920x1080")
                                    font.pixelSize: Appearance.font.pixelSize.smallest
                                    color: Appearance.colors.colSubtext
                                }

                                StyledTextInput {
                                    id: resolutionInput
                                    anchors {
                                        fill: parent
                                        leftMargin: 8
                                        rightMargin: 8
                                    }
                                    verticalAlignment: TextInput.AlignVCenter
                                    clip: true
                                    color: Appearance.colors.colOnLayer2
                                    selectionColor: Appearance.colors.colSecondaryContainer
                                    selectedTextColor: Appearance.m3colors.m3onSecondaryContainer
                                    font.pixelSize: Appearance.font.pixelSize.smallest
                                    Keys.onReturnPressed: (event) => {
                                        if (Wallhaven.addResolution(resolutionInput.text)) resolutionInput.text = "";
                                        event.accepted = true;
                                    }
                                    Keys.onEnterPressed: (event) => {
                                        if (Wallhaven.addResolution(resolutionInput.text)) resolutionInput.text = "";
                                        event.accepted = true;
                                    }
                                }
                            }

                            RippleButton {
                                implicitWidth: 28
                                implicitHeight: 28
                                buttonRadius: Appearance.rounding.full
                                colBackground: Appearance.colors.colLayer2
                                colBackgroundHover: Appearance.colors.colLayer2Hover
                                colRipple: Appearance.colors.colLayer2Active
                                contentItem: MaterialSymbol {
                                    anchors.centerIn: parent
                                    iconSize: Appearance.font.pixelSize.smaller
                                    color: Appearance.colors.colOnLayer2
                                    text: "add"
                                }
                                onClicked: {
                                    if (Wallhaven.addResolution(resolutionInput.text)) resolutionInput.text = "";
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Colors") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 5
                            Repeater {
                                model: Wallhaven.colorOptions
                                delegate: Rectangle {
                                    id: colorSwatch
                                    required property string modelData
                                    readonly property bool selected: Wallhaven.colors.includes(modelData)
                                    implicitWidth: 20
                                    implicitHeight: 20
                                    radius: width / 2
                                    color: selected ? Appearance.colors.colPrimary : "transparent"

                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        radius: width / 2
                                        color: `#${colorSwatch.modelData}`
                                        border.width: 1
                                        border.color: Appearance.colors.colOutlineVariant
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Wallhaven.toggleColor(colorSwatch.modelData)
                                    }
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: wallpaperRoot.mode === "konachan"
                        spacing: 5

                        FilterLabel { text: Translation.tr("Rating") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            Repeater {
                                model: wallpaperRoot.konachanRatingOptions
                                delegate: ToggleChip {
                                    required property var modelData
                                    label: modelData.label
                                    active: Konachan.rating === modelData.value
                                    onClicked: Konachan.setRating(modelData.value)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Sorting") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            Repeater {
                                model: wallpaperRoot.konachanSortingOptions
                                delegate: ToggleChip {
                                    required property var modelData
                                    label: modelData.label
                                    active: Konachan.sorting === modelData.value
                                    onClicked: Konachan.setSorting(modelData.value)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Minimum score") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("Any")
                                active: Konachan.minScore === 0
                                onClicked: Konachan.setMinScore(0)
                            }
                            Repeater {
                                model: wallpaperRoot.konachanMinScoreOptions
                                delegate: ToggleChip {
                                    required property int modelData
                                    label: `${modelData}+`
                                    active: Konachan.minScore === modelData
                                    onClicked: Konachan.setMinScore(modelData)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Minimum resolution") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("Any")
                                active: Konachan.minResolution.length === 0
                                onClicked: {
                                    if (Konachan.minResolution.length > 0) Konachan.setMinResolution("");
                                }
                            }
                            Repeater {
                                model: wallpaperRoot.minResolutionOptions
                                delegate: ToggleChip {
                                    required property var modelData
                                    label: modelData.label
                                    active: Konachan.minResolution === modelData.value
                                    onClicked: Konachan.setMinResolution(modelData.value)
                                }
                            }
                        }

                        FilterLabel { text: Translation.tr("Aspect ratio") }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 4
                            ToggleChip {
                                label: Translation.tr("Any")
                                active: Konachan.ratio.length === 0
                                onClicked: {
                                    if (Konachan.ratio.length > 0) Konachan.setRatio("");
                                }
                            }
                            Repeater {
                                model: Konachan.ratioOptions
                                delegate: ToggleChip {
                                    required property string modelData
                                    label: modelData.replace("x", ":")
                                    active: Konachan.ratio === modelData
                                    onClicked: Konachan.setRatio(modelData)
                                }
                            }
                        }
                    }
                }
            }

            ScrollEdgeFade {
                target: filterFlickable
                vertical: true
                color: Appearance.colors.colLayer1
            }
        }

        Item { // Wallpaper results
            Layout.fillWidth: true
            Layout.fillHeight: true

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: wallpaperResponseListView.width
                    height: wallpaperResponseListView.height
                    radius: Appearance.rounding.small
                }
            }

            ScrollEdgeFade {
                z: 1
                target: wallpaperResponseListView
                vertical: true
            }

            StyledListView {
                id: wallpaperResponseListView
                z: 0
                anchors.fill: parent
                spacing: 10
                clip: true

                touchpadScrollFactor: Config.options.interactions.scrolling.touchpadScrollFactor * 1.4
                mouseScrollFactor: Config.options.interactions.scrolling.mouseScrollFactor * 1.4

                model: ScriptModel {
                    values: wallpaperRoot.responses
                }
                delegate: BooruResponse {
                    required property var modelData
                    responseData: modelData
                    providerName: wallpaperRoot.showFavorites ? Translation.tr("Favorites") : wallpaperRoot.activeService.providerName
                    postActionLabel: wallpaperRoot.showFavorites ? Translation.tr("Open source page") : wallpaperRoot.activePostActionLabel
                    downloadUserAgent: wallpaperRoot.activeService.userAgent
                    preferPreviewForDisplay: true
                    previewDownloadPath: wallpaperRoot.previewDownloadPath
                    onNextPageRequested: (page) => wallpaperRoot.activeService.makeRequest(page)
                }
            }

            PagePlaceholder {
                id: placeholderItem
                z: 2
                shown: wallpaperRoot.responses.length === 0 && (wallpaperRoot.showFavorites || wallpaperRoot.activeService.runningRequests === 0)
                icon: wallpaperRoot.showFavorites ? "favorite" : "wallpaper"
                title: wallpaperRoot.showFavorites ? Translation.tr("No favorites yet") : Translation.tr("Wallpaper")
                description: wallpaperRoot.showFavorites ? Translation.tr("Use the heart on an image to keep it here") : wallpaperRoot.activeEmptyDescription
                shape: MaterialShape.Shape.Bun
            }

            ScrollToBottomButton {
                z: 3
                target: wallpaperResponseListView
            }

            MaterialLoadingIndicator {
                id: loadingIndicator
                z: 4
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: 20
                }
                loading: wallpaperRoot.activeService.runningRequests > 0 && !wallpaperRoot.showFavorites
                visible: loading
            }
        }
    }
}
