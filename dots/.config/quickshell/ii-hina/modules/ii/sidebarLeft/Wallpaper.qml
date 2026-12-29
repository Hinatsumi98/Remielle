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
 * Wallhaven wallpaper results for the active theme.
 * Every Wallhaven search filter is toggleable.
 */
Item {
    id: wallpaperRoot
    property real padding: 4

    readonly property var responses: Wallhaven.responses
    readonly property bool filterPanelVisible: wallpaperRoot.filtersExpanded
    property bool filtersExpanded: false
    property string previewDownloadPath: Directories.booruPreviews
    property string downloadPath: Directories.booruDownloads

    readonly property var minResolutionOptions: [
        { "label": Translation.tr("720p"), "value": "1280x720" },
        { "label": Translation.tr("1080p"), "value": "1920x1080" },
        { "label": Translation.tr("1440p"), "value": "2560x1440" },
        { "label": Translation.tr("4K"), "value": "3840x2160" },
        { "label": Translation.tr("Ultrawide"), "value": "3440x1440" }
    ]
    readonly property var sortingOptions: [
        { "label": Translation.tr("Relevance"), "value": "relevance" },
        { "label": Translation.tr("Random"), "value": "random" },
        { "label": Translation.tr("Date added"), "value": "date_added" },
        { "label": Translation.tr("Views"), "value": "views" },
        { "label": Translation.tr("Favorites"), "value": "favorites" },
        { "label": Translation.tr("Toplist"), "value": "toplist" }
    ]
    readonly property var topRangeOptions: [
        { "label": Translation.tr("Day"), "value": "1d" },
        { "label": Translation.tr("3 days"), "value": "3d" },
        { "label": Translation.tr("Week"), "value": "1w" },
        { "label": Translation.tr("Month"), "value": "1M" },
        { "label": Translation.tr("3 months"), "value": "3M" },
        { "label": Translation.tr("6 months"), "value": "6M" },
        { "label": Translation.tr("Year"), "value": "1y" }
    ]

    function commitQuery() {
        queryTimer.stop();
        Wallhaven.setQuery(queryInput.text);
        queryInput.focus = false;
    }

    Component.onCompleted: {
        queryInput.text = Wallhaven.query;
        if (Wallhaven.responses.length === 0 && Wallhaven.runningRequests === 0 && Wallhaven.pendingPage <= 0) {
            Wallhaven.makeRequest(1);
        }
    }

    Connections {
        target: Wallhaven
        function onQueryChanged() {
            if (queryInput.text !== Wallhaven.query) {
                queryInput.text = Wallhaven.query;
            }
        }
    }

    Timer {
        id: queryTimer
        interval: 450
        repeat: false
        onTriggered: {
            Wallhaven.setQuery(queryInput.text);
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
            anchors.centerIn: parent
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
                        text: Translation.tr("Search Wallhaven wallpapers…")
                        elide: Text.ElideRight
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colOnLayer2Disabled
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
                                Wallhaven.setQuery(text);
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
                        visible: Wallhaven.filtersActive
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
                        text: Translation.tr("Toggle Wallhaven filters")
                    }
                }

                RippleButton {
                    id: refreshButton
                    implicitWidth: 30
                    implicitHeight: 30
                    buttonRadius: Appearance.rounding.full
                    enabled: Wallhaven.runningRequests === 0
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

                    onClicked: Wallhaven.reload()
                }
            }
        }

        Rectangle { // Collapsible Wallhaven filters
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
                            text: Translation.tr("Wallhaven filters")
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnLayer1
                        }

                        RippleButton {
                            visible: Wallhaven.filtersActive
                            implicitWidth: resetChipText.implicitWidth + 12
                            implicitHeight: 22
                            padding: 0
                            buttonRadius: Appearance.rounding.small
                            colBackground: Appearance.colors.colLayer2
                            colBackgroundHover: Appearance.colors.colLayer2Hover
                            colRipple: Appearance.colors.colLayer2Active
                            contentItem: StyledText {
                                id: resetChipText
                                anchors.centerIn: parent
                                text: Translation.tr("Reset")
                                font.pixelSize: Appearance.font.pixelSize.smallest
                                color: Appearance.colors.colOnLayer2
                            }
                            onClicked: Wallhaven.resetFilters()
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
                            model: wallpaperRoot.sortingOptions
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
                            model: wallpaperRoot.topRangeOptions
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
                                color: Appearance.colors.colOnLayer2Disabled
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
            }

            ScrollEdgeFade {
                target: filterFlickable
                vertical: true
                color: Appearance.colors.colLayer1
            }
        }

        Item { // Wallhaven results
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
                    providerName: Wallhaven.providerName
                    postActionLabel: Translation.tr("Open Wallhaven page")
                    downloadUserAgent: Wallhaven.userAgent
                    preferPreviewForDisplay: true
                    previewDownloadPath: wallpaperRoot.previewDownloadPath
                    downloadPath: wallpaperRoot.downloadPath
                    onNextPageRequested: (page) => Wallhaven.makeRequest(page)
                }
            }

            PagePlaceholder {
                id: placeholderItem
                z: 2
                shown: Wallhaven.responses.length === 0 && Wallhaven.runningRequests === 0
                icon: "wallpaper"
                title: Translation.tr("Wallpaper")
                description: Wallhaven.query.length > 0
                    ? Wallhaven.query
                    : Translation.tr("Search Wallhaven wallpapers")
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
                loading: Wallhaven.runningRequests > 0
                visible: loading
            }
        }
    }
}
