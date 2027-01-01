import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack
import qs.modules.ii.background.widgets.pack.lib
import Quickshell

ContentPage {
    forceWidth: true
    baseWidth: 700

    ContentSection {
        icon: "dashboard_customize"
        title: Translation.tr("Arrange the desktop")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("Add, move, resize and change %1 widgets right on the screen. You can also right-click the desktop or press Super + Shift + W.").arg(PackCatalog.all.length + DesktopEdit.own.length)
        }
        RippleButtonWithIcon {
            materialIcon: "edit"
            mainText: Translation.tr("Start arranging")
            onClicked: Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "desktopEdit", "open"])
        }
        PackLook {
            Layout.fillWidth: true
        }
    }

    ContentSection {
        icon: "widgets"
        title: Translation.tr("Desktop widgets")

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 6
            rowSpacing: 6
            uniformCellWidths: true
            Repeater {
                model: DesktopWidgetCatalog.all
                delegate: ConfigSwitch {
                    required property var modelData
                    buttonIcon: modelData.icon
                    text: modelData.name
                    checked: Config.options.background.widgets[modelData.id].enable
                    onCheckedChanged: {
                        Config.options.background.widgets[modelData.id].enable = checked;
                    }
                }
            }
        }
        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("Drag them where you want them. Options for the ones you turn on are below, and so are the clock and weather.")
        }
    }

    ContentSection {
        visible: PackConfig.enabled.length > 0
        icon: "tune"
        title: Translation.tr("Added from the list")

        Repeater {
            model: PackConfig.kinds.filter((kind, i, kinds) => kinds.indexOf(kind) === i && PackCatalog.byId[kind])
            delegate: ContentSubsection {
                id: added
                required property string modelData
                Layout.fillWidth: true
                title: PackCatalog.byId[added.modelData].name
                PackOptions {
                    Layout.fillWidth: true
                    widgetId: added.modelData
                }
                RippleButtonWithIcon {
                    materialIcon: "delete"
                    mainText: Translation.tr("Remove")
                    onClicked: PackConfig.enabled.filter(id => PackConfig.kind(id) === added.modelData).forEach(id => PackConfig.turn(id, false))
                }
            }
        }
    }

    ContentSection {
        visible: sizeList.count > 0
        icon: "aspect_ratio"
        title: Translation.tr("Sizes")

        Repeater {
            id: sizeList
            model: DesktopWidgetCatalog.all.filter(widget => Config.options.background.widgets[widget.id].enable)
            delegate: ConfigSpinBox {
                required property var modelData
                icon: modelData.icon
                text: `${modelData.name} (%)`
                value: Config.options.background.widgets[modelData.id].zoom
                from: 50
                to: 250
                stepSize: 10
                onValueChanged: {
                    Config.options.background.widgets[modelData.id].zoom = value;
                }
            }
        }
    }

    ContentSection {
        id: settingsClock
        icon: "clock_loader_40"
        title: Translation.tr("Widget: Clock")

        function stylePresent(styleName) {
            if (!Config.options.background.widgets.clock.showOnlyWhenLocked && Config.options.background.widgets.clock.style === styleName) {
                return true;
            }
            if (Config.options.background.widgets.clock.styleLocked === styleName) {
                return true;
            }
            return false;
        }

        readonly property bool digitalPresent: stylePresent("digital")
        readonly property bool cookiePresent: stylePresent("cookie")

        ConfigRow {
            Layout.fillWidth: true

            ConfigSwitch {
                Layout.fillWidth: false
                buttonIcon: "check"
                text: Translation.tr("Enable")
                checked: Config.options.background.widgets.clock.enable
                onCheckedChanged: {
                    Config.options.background.widgets.clock.enable = checked;
                }
            }
            Item {
                Layout.fillWidth: true
            }
            ConfigSelectionArray {
                Layout.fillWidth: false
                currentValue: Config.options.background.widgets.clock.placementStrategy
                onSelected: newValue => {
                    Config.options.background.widgets.clock.placementStrategy = newValue;
                }
                options: [
                    {
                        displayName: Translation.tr("Draggable"),
                        icon: "drag_pan",
                        value: "free"
                    },
                    {
                        displayName: Translation.tr("Least busy"),
                        icon: "category",
                        value: "leastBusy"
                    },
                    {
                        displayName: Translation.tr("Most busy"),
                        icon: "shapes",
                        value: "mostBusy"
                    },
                ]
            }
        }

        ConfigSwitch {
            buttonIcon: "lock_clock"
            text: Translation.tr("Show only when locked")
            checked: Config.options.background.widgets.clock.showOnlyWhenLocked
            onCheckedChanged: {
                Config.options.background.widgets.clock.showOnlyWhenLocked = checked;
            }
        }

        ConfigRow {
            uniform: true
            ContentSubsection {
                visible: !Config.options.background.widgets.clock.showOnlyWhenLocked
                title: Translation.tr("Clock style")
                Layout.fillWidth: true
                ConfigSelectionArray {
                    currentValue: Config.options.background.widgets.clock.style
                    onSelected: newValue => {
                        Config.options.background.widgets.clock.style = newValue;
                    }
                    options: [
                        {
                            displayName: Translation.tr("Digital"),
                            icon: "timer_10",
                            value: "digital"
                        },
                        {
                            displayName: Translation.tr("Cookie"),
                            icon: "cookie",
                            value: "cookie"
                        }
                    ]
                }
            }

            ContentSubsection {
                title: Translation.tr("Clock style (locked)")
                Layout.fillWidth: true
                ConfigSelectionArray {
                    currentValue: Config.options.background.widgets.clock.styleLocked
                    onSelected: newValue => {
                        Config.options.background.widgets.clock.styleLocked = newValue;
                    }
                    options: [
                        {
                            displayName: Translation.tr("Digital"),
                            icon: "timer_10",
                            value: "digital"
                        },
                        {
                            displayName: Translation.tr("Cookie"),
                            icon: "cookie",
                            value: "cookie"
                        }
                    ]
                }
            }
        }

        ContentSubsection {
            visible: settingsClock.digitalPresent
            title: Translation.tr("Digital clock settings")
            tooltip: Translation.tr("Font width and roundness settings are only available for some fonts like Google Sans Flex")

            ConfigRow {
                uniform: true
                ConfigSwitch {
                    buttonIcon: "vertical_distribute"
                    text: Translation.tr("Vertical")
                    checked: Config.options.background.widgets.clock.digital.vertical
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.vertical = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "animation"
                    text: Translation.tr("Animate time change")
                    checked: Config.options.background.widgets.clock.digital.animateChange
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.animateChange = checked;
                    }
                }
            }

            ConfigRow {
                uniform: true

                ConfigSwitch {
                    buttonIcon: "date_range"
                    text: Translation.tr("Show date")
                    checked: Config.options.background.widgets.clock.digital.showDate
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.showDate = checked;
                    }
                }
                ConfigSwitch {
                    buttonIcon: "activity_zone"
                    text: Translation.tr("Use adaptive alignment")
                    checked: Config.options.background.widgets.clock.digital.adaptiveAlignment
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.digital.adaptiveAlignment = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Aligns the date and quote to left, center or right depending on its position on the screen.")
                    }
                }
            }

            MaterialTextArea {
                Layout.fillWidth: true
                placeholderText: Translation.tr("Font family")
                text: Config.options.background.widgets.clock.digital.font.family
                wrapMode: TextEdit.Wrap
                onTextChanged: {
                    Config.options.background.widgets.clock.digital.font.family = text;
                }
            }

            ConfigSlider {
                text: Translation.tr("Font weight")
                value: Config.options.background.widgets.clock.digital.font.weight
                usePercentTooltip: false
                buttonIcon: "format_bold"
                from: 1
                to: 1000
                stopIndicatorValues: [350]
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.weight = value;
                }
            }

            ConfigSlider {
                text: Translation.tr("Font size")
                value: Config.options.background.widgets.clock.digital.font.size
                usePercentTooltip: false
                buttonIcon: "format_size"
                from: 50
                to: 700
                stopIndicatorValues: [90]
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.size = value;
                }
            }

            ConfigSlider {
                text: Translation.tr("Font width")
                value: Config.options.background.widgets.clock.digital.font.width
                usePercentTooltip: false
                buttonIcon: "fit_width"
                from: 25
                to: 125
                stopIndicatorValues: [100]
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.width = value;
                }
            }
            ConfigSlider {
                text: Translation.tr("Font roundness")
                value: Config.options.background.widgets.clock.digital.font.roundness
                usePercentTooltip: false
                buttonIcon: "line_curve"
                from: 0
                to: 100
                onValueChanged: {
                    Config.options.background.widgets.clock.digital.font.roundness = value;
                }
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Cookie clock settings")

            ConfigSwitch {
                buttonIcon: "airwave"
                text: Translation.tr("Use old sine wave cookie implementation")
                checked: Config.options.background.widgets.clock.cookie.useSineCookie
                onCheckedChanged: {
                    Config.options.background.widgets.clock.cookie.useSineCookie = checked;
                }
                StyledToolTip {
                    text: Translation.tr("Looks a bit softer and more consistent with different number of sides,\nbut has less impressive morphing")
                }
            }

            ConfigSpinBox {
                icon: "add_triangle"
                text: Translation.tr("Sides")
                value: Config.options.background.widgets.clock.cookie.sides
                from: 0
                to: 40
                stepSize: 1
                onValueChanged: {
                    Config.options.background.widgets.clock.cookie.sides = value;
                }
            }

            ConfigSwitch {
                buttonIcon: "autoplay"
                text: Translation.tr("Constantly rotate")
                checked: Config.options.background.widgets.clock.cookie.constantlyRotate
                onCheckedChanged: {
                    Config.options.background.widgets.clock.cookie.constantlyRotate = checked;
                }
                StyledToolTip {
                    text: Translation.tr("Makes the clock always rotate. This is extremely expensive\n(expect 50% usage on Intel UHD Graphics) and thus impractical.")
                }
            }

            ConfigRow {
                uniform: true

                ConfigSwitch {
                    enabled: Config.options.background.widgets.clock.cookie.dialNumberStyle === "dots" || Config.options.background.widgets.clock.cookie.dialNumberStyle === "full"
                    buttonIcon: "brightness_7"
                    text: Translation.tr("Hour marks")
                    checked: Config.options.background.widgets.clock.cookie.hourMarks
                    onEnabledChanged: {
                        checked = Config.options.background.widgets.clock.cookie.hourMarks;
                    }
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.cookie.hourMarks = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Can only be turned on using the 'Dots' or 'Full' dial style for aesthetic reasons")
                    }
                }

                ConfigSwitch {
                    enabled: Config.options.background.widgets.clock.cookie.dialNumberStyle !== "numbers"
                    buttonIcon: "timer_10"
                    text: Translation.tr("Digits in the middle")
                    checked: Config.options.background.widgets.clock.cookie.timeIndicators
                    onEnabledChanged: {
                        checked = Config.options.background.widgets.clock.cookie.timeIndicators;
                    }
                    onCheckedChanged: {
                        Config.options.background.widgets.clock.cookie.timeIndicators = checked;
                    }
                    StyledToolTip {
                        text: Translation.tr("Can't be turned on when using 'Numbers' dial style for aesthetic reasons")
                    }
                }
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Dial style")
            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.dialNumberStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.dialNumberStyle = newValue;
                    if (newValue !== "dots" && newValue !== "full") {
                        Config.options.background.widgets.clock.cookie.hourMarks = false;
                    }
                    if (newValue === "numbers") {
                        Config.options.background.widgets.clock.cookie.timeIndicators = false;
                    }
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "none"
                    },
                    {
                        displayName: Translation.tr("Dots"),
                        icon: "graph_6",
                        value: "dots"
                    },
                    {
                        displayName: Translation.tr("Full"),
                        icon: "history_toggle_off",
                        value: "full"
                    },
                    {
                        displayName: Translation.tr("Numbers"),
                        icon: "counter_1",
                        value: "numbers"
                    }
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Hour hand")
            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.hourHandStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.hourHandStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "radio",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Hollow"),
                        icon: "circle",
                        value: "hollow"
                    },
                    {
                        displayName: Translation.tr("Fill"),
                        icon: "eraser_size_5",
                        value: "fill"
                    },
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Minute hand")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.minuteHandStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.minuteHandStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "radio",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Thin"),
                        icon: "line_end",
                        value: "thin"
                    },
                    {
                        displayName: Translation.tr("Medium"),
                        icon: "eraser_size_2",
                        value: "medium"
                    },
                    {
                        displayName: Translation.tr("Bold"),
                        icon: "eraser_size_4",
                        value: "bold"
                    },
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Second hand")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.secondHandStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.secondHandStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Classic"),
                        icon: "radio",
                        value: "classic"
                    },
                    {
                        displayName: Translation.tr("Line"),
                        icon: "line_end",
                        value: "line"
                    },
                    {
                        displayName: Translation.tr("Dot"),
                        icon: "adjust",
                        value: "dot"
                    },
                ]
            }
        }

        ContentSubsection {
            visible: settingsClock.cookiePresent
            title: Translation.tr("Date style")

            ConfigSelectionArray {
                currentValue: Config.options.background.widgets.clock.cookie.dateStyle
                onSelected: newValue => {
                    Config.options.background.widgets.clock.cookie.dateStyle = newValue;
                }
                options: [
                    {
                        displayName: "",
                        icon: "block",
                        value: "hide"
                    },
                    {
                        displayName: Translation.tr("Bubble"),
                        icon: "bubble_chart",
                        value: "bubble"
                    },
                    {
                        displayName: Translation.tr("Border"),
                        icon: "rotate_right",
                        value: "border"
                    },
                    {
                        displayName: Translation.tr("Rect"),
                        icon: "rectangle",
                        value: "rect"
                    }
                ]
            }
        }

        ContentSubsection {
            title: Translation.tr("Quote")

            ConfigSwitch {
                buttonIcon: "check"
                text: Translation.tr("Enable")
                checked: Config.options.background.widgets.clock.quote.enable
                onCheckedChanged: {
                    Config.options.background.widgets.clock.quote.enable = checked;
                }
            }
            MaterialTextArea {
                Layout.fillWidth: true
                placeholderText: Translation.tr("Quote")
                text: Config.options.background.widgets.clock.quote.text
                wrapMode: TextEdit.Wrap
                onTextChanged: {
                    Config.options.background.widgets.clock.quote.text = text;
                }
            }
        }
    }

    ContentSection {
        icon: "weather_mix"
        title: Translation.tr("Widget: Weather")

        ConfigRow {
            Layout.fillWidth: true

            ConfigSwitch {
                Layout.fillWidth: false
                buttonIcon: "check"
                text: Translation.tr("Enable")
                checked: Config.options.background.widgets.weather.enable
                onCheckedChanged: {
                    Config.options.background.widgets.weather.enable = checked;
                }
            }
            Item {
                Layout.fillWidth: true
            }
            ConfigSelectionArray {
                Layout.fillWidth: false
                currentValue: Config.options.background.widgets.weather.placementStrategy
                onSelected: newValue => {
                    Config.options.background.widgets.weather.placementStrategy = newValue;
                }
                options: [
                    {
                        displayName: Translation.tr("Draggable"),
                        icon: "drag_pan",
                        value: "free"
                    },
                    {
                        displayName: Translation.tr("Least busy"),
                        icon: "category",
                        value: "leastBusy"
                    },
                    {
                        displayName: Translation.tr("Most busy"),
                        icon: "shapes",
                        value: "mostBusy"
                    },
                ]
            }
        }
    }

    ContentSection {
        icon: "event_upcoming"
        title: Translation.tr("Countdowns")

        ConfigSwitch {
            buttonIcon: "toast"
            text: Translation.tr("Next one in the bar")
            checked: Config.options.countdowns.showInBar
            onCheckedChanged: {
                Config.options.countdowns.showInBar = checked;
            }
        }
        CountdownEditor {
            Layout.fillWidth: true
        }
    }

    ContentSection {
        visible: Config.options.background.widgets.worldclock.enable
        icon: "public"
        title: Translation.tr("World clock")

        MaterialTextField {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Time zones, like Europe/London, Asia/Tokyo")
            text: Config.options.background.widgets.worldclock.zones.join(", ")
            onEditingFinished: {
                Config.options.background.widgets.worldclock.zones = text.split(",").map(zone => zone.trim().replace(/ /g, "_")).filter(zone => /^[A-Za-z0-9_+\/-]+$/.test(zone));
            }
        }
    }

    ContentSection {
        visible: Config.options.background.widgets.photo.enable
        icon: "image"
        title: Translation.tr("Picture")

        RowLayout {
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideMiddle
                color: Appearance.colors.colSubtext
                text: Config.options.background.widgets.photo.image !== "" ? FileUtils.fileNameForPath(Config.options.background.widgets.photo.image) : Translation.tr("No picture chosen")
            }
            FilePickButton {
                mainText: Translation.tr("Choose picture")
                filter: "*.png *.webp *.jpg *.jpeg *.gif"
                onPicked: path => {
                    Config.options.background.widgets.photo.image = path;
                }
            }
        }
        ConfigSelectionArray {
            currentValue: Config.options.background.widgets.photo.frame
            onSelected: newValue => {
                Config.options.background.widgets.photo.frame = newValue;
            }
            options: [
                { displayName: Translation.tr("Rounded"), icon: "rounded_corner", value: "rounded" },
                { displayName: Translation.tr("Circle"), icon: "circle", value: "circle" },
                { displayName: Translation.tr("Instant photo"), icon: "photo_frame", value: "polaroid" },
                { displayName: Translation.tr("No frame (stickers)"), icon: "cut", value: "none" }
            ]
        }
        MaterialTextField {
            Layout.fillWidth: true
            visible: Config.options.background.widgets.photo.frame === "polaroid"
            placeholderText: Translation.tr("Caption")
            text: Config.options.background.widgets.photo.caption
            onEditingFinished: {
                Config.options.background.widgets.photo.caption = text;
            }
        }
    }

    ContentSection {
        visible: Config.options.background.widgets.text.enable
        icon: "title"
        title: Translation.tr("Your own text")

        MaterialTextField {
            Layout.fillWidth: true
            placeholderText: Translation.tr("Text")
            text: Config.options.background.widgets.text.text
            onEditingFinished: {
                Config.options.background.widgets.text.text = text;
            }
        }
        ConfigSwitch {
            buttonIcon: "rectangle"
            text: Translation.tr("On a card")
            checked: Config.options.background.widgets.text.card
            onCheckedChanged: {
                Config.options.background.widgets.text.card = checked;
            }
        }
    }

    ContentSection {
        visible: Config.options.background.widgets.lyrics.enable
        icon: "lyrics"
        title: Translation.tr("Lyrics")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Config.options.media.lyrics.enable
                ? Translation.tr("Shows up while music with synced lyrics plays. Drag it where you want it.")
                : Translation.tr("Lyrics are turned off. Turn them on in Services first.")
        }
    }

    ContentSection {
        visible: Config.options.background.widgets.companion.enable
        icon: "cruelty_free"
        title: Translation.tr("Companion")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("Sways to music and speaks up when the battery is low or a timer ends. Click to say hi, drag to move.")
        }
        ConfigSpinBox {
            icon: "aspect_ratio"
            text: Translation.tr("Size")
            value: Config.options.background.widgets.companion.size
            from: 80
            to: 600
            stepSize: 20
            onValueChanged: {
                Config.options.background.widgets.companion.size = value;
            }
        }
        RowLayout {
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideMiddle
                color: Appearance.colors.colSubtext
                text: Config.options.background.widgets.companion.image.length > 0
                    ? FileUtils.fileNameForPath(Config.options.background.widgets.companion.image) : Translation.tr("Default picture")
            }
            RippleButtonWithIcon {
                visible: Config.options.background.widgets.companion.image.length > 0
                materialIcon: "restart_alt"
                mainText: Translation.tr("Use default")
                onClicked: {
                    Config.options.background.widgets.companion.image = "";
                }
            }
            FilePickButton {
                mainText: Translation.tr("Choose image")
                filter: "*.png *.webp *.jpg *.jpeg"
                onPicked: path => {
                    Config.options.background.widgets.companion.image = path;
                }
            }
        }
        CompanionSettings {
            Layout.fillWidth: true
        }
    }
}
