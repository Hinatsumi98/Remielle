.pragma library
// How each option is shown; the same name means the same thing in every widget
const values = {
    "accentTitle": {
        "label": "Accent title"
    },
    "accentWord": {
        "label": "Accent weekday"
    },
    "artShape": {
        "label": "Art shape",
        "choices": [
            [
                "Circle",
                "Circle"
            ],
            [
                "Square",
                "Square"
            ],
            [
                "Slanted",
                "Slanted"
            ],
            [
                "Arch",
                "Arch"
            ],
            [
                "Arrow",
                "Arrow"
            ],
            [
                "Pill",
                "Pill"
            ],
            [
                "Diamond",
                "Diamond"
            ],
            [
                "Pentagon",
                "Pentagon"
            ],
            [
                "Gem",
                "Gem"
            ],
            [
                "VerySunny",
                "Very sunny"
            ],
            [
                "Sunny",
                "Sunny"
            ],
            [
                "Cookie4Sided",
                "Cookie 4 sided"
            ],
            [
                "Cookie6Sided",
                "Cookie 6 sided"
            ],
            [
                "Cookie7Sided",
                "Cookie 7 sided"
            ],
            [
                "Cookie9Sided",
                "Cookie 9 sided"
            ],
            [
                "Cookie12Sided",
                "Cookie 12 sided"
            ],
            [
                "Clover4Leaf",
                "Clover 4 leaf"
            ],
            [
                "Clover8Leaf",
                "Clover 8 leaf"
            ],
            [
                "SoftBurst",
                "Soft burst"
            ],
            [
                "Flower",
                "Flower"
            ],
            [
                "Puffy",
                "Puffy"
            ],
            [
                "PuffyDiamond",
                "Puffy diamond"
            ],
            [
                "Heart",
                "Heart"
            ]
        ]
    },
    "artistChip": {
        "label": "Artist chip"
    },
    "aspectRatio": {
        "label": "Aspect ratio",
        "choices": [
            [
                "0.5x2",
                "0.5x2"
            ],
            [
                "2x1",
                "2x1"
            ],
            [
                "3x1",
                "3x1"
            ],
            [
                "4x1",
                "4x1"
            ],
            [
                "1x0.5",
                "1x0.5 (Compact pill)"
            ],
            [
                "2x0.5",
                "2x0.5 (Standard pill)"
            ]
        ]
    },
    "backgroundShape": {
        "label": "Background shape",
        "choices": [
            [
                "Circle",
                "Circle"
            ],
            [
                "Square",
                "Square"
            ],
            [
                "Cookie12Sided",
                "Cookie12Sided"
            ],
            [
                "Cookie6Sided",
                "Cookie 6"
            ],
            [
                "Cookie9Sided",
                "Cookie 9"
            ],
            [
                "Sunny",
                "Sunny"
            ],
            [
                "SoftBurst",
                "Soft burst"
            ],
            [
                "Flower",
                "Flower"
            ],
            [
                "Puffy",
                "Puffy"
            ],
            [
                "Clover8Leaf",
                "Clover"
            ]
        ]
    },
    "backgroundStyle": {
        "label": "Background style",
        "choices": [
            [
                "transparent",
                "Transparent"
            ],
            [
                "shape",
                "Shape"
            ],
            [
                "cookie",
                "Cookie"
            ],
            [
                "sine",
                "Sine"
            ],
            [
                "none",
                "None"
            ],
            [
                "translucent",
                "Translucent"
            ],
            [
                "solid",
                "Solid"
            ]
        ]
    },
    "blackBackground": {
        "label": "Black background"
    },
    "blurStrength": {
        "label": "Control band blur",
        "from": 0.0,
        "to": 100.0,
        "step": 5.0
    },
    "boldFont": {
        "label": "Bold font"
    },
    "bottomComplication": {
        "label": "Bottom complication",
        "choices": [
            [
                "calendar",
                "Calendar next event"
            ],
            [
                "todo",
                "To-do list"
            ],
            [
                "media",
                "Active media status"
            ],
            [
                "water",
                "Water reminder goal"
            ],
            [
                "none",
                "None"
            ]
        ]
    },
    "bottomSubDialContent": {
        "label": "Bottom complication",
        "choices": [
            [
                "battery",
                "Battery"
            ],
            [
                "weather_temp",
                "Weather"
            ],
            [
                "none",
                "None"
            ]
        ]
    },
    "breakEveryMinutes": {
        "label": "Break every (minutes)",
        "from": 10.0,
        "to": 180.0,
        "step": 5.0
    },
    "clockFontVariant": {
        "label": "Clock font variant",
        "choices": [
            [
                "ultralight",
                "Ultralight"
            ],
            [
                "thin",
                "Thin"
            ],
            [
                "light",
                "Light"
            ],
            [
                "regular",
                "Regular"
            ],
            [
                "medium",
                "Medium"
            ],
            [
                "semibold",
                "Semibold"
            ],
            [
                "bold",
                "Bold"
            ],
            [
                "heavy",
                "Heavy"
            ],
            [
                "black",
                "Black"
            ]
        ]
    },
    "constantlyRotate": {
        "label": "Constantly rotate"
    },
    "dailyGoal": {
        "label": "Glasses per day",
        "from": 1.0,
        "to": 12.0,
        "step": 1.0
    },
    "dateFontVariant": {
        "label": "Date font variant",
        "choices": [
            [
                "ultralight",
                "Ultralight"
            ],
            [
                "thin",
                "Thin"
            ],
            [
                "light",
                "Light"
            ],
            [
                "regular",
                "Regular"
            ],
            [
                "medium",
                "Medium"
            ],
            [
                "semibold",
                "Semibold"
            ],
            [
                "bold",
                "Bold"
            ],
            [
                "heavy",
                "Heavy"
            ],
            [
                "black",
                "Black"
            ]
        ]
    },
    "dateInClock": {
        "label": "Date in clock"
    },
    "dateSpacing": {
        "label": "Date spacing",
        "from": -40.0,
        "to": 60.0,
        "step": 1.0
    },
    "dateStyle": {
        "label": "Date style",
        "choices": [
            [
                "hide",
                "None"
            ],
            [
                "bubble",
                "Bubble"
            ],
            [
                "rect",
                "Rectangle"
            ],
            [
                "border",
                "Border"
            ]
        ]
    },
    "dayShape": {
        "label": "Day shape",
        "choices": [
            [
                "Circle",
                "Circle"
            ],
            [
                "Square",
                "Square"
            ],
            [
                "Slanted",
                "Slanted"
            ],
            [
                "Arch",
                "Arch"
            ],
            [
                "Arrow",
                "Arrow"
            ],
            [
                "Pill",
                "Pill"
            ],
            [
                "Diamond",
                "Diamond"
            ],
            [
                "Pentagon",
                "Pentagon"
            ],
            [
                "Gem",
                "Gem"
            ],
            [
                "VerySunny",
                "Very sunny"
            ],
            [
                "Sunny",
                "Sunny"
            ],
            [
                "Cookie4Sided",
                "Cookie 4 sided"
            ],
            [
                "Cookie6Sided",
                "Cookie 6 sided"
            ],
            [
                "Cookie7Sided",
                "Cookie 7 sided"
            ],
            [
                "Cookie9Sided",
                "Cookie 9 sided"
            ],
            [
                "Cookie12Sided",
                "Cookie 12 sided"
            ],
            [
                "Clover4Leaf",
                "Clover 4 leaf"
            ],
            [
                "Clover8Leaf",
                "Clover 8 leaf"
            ],
            [
                "SoftBurst",
                "Soft burst"
            ],
            [
                "Flower",
                "Flower"
            ],
            [
                "Puffy",
                "Puffy"
            ],
            [
                "PuffyDiamond",
                "Puffy diamond"
            ],
            [
                "Heart",
                "Heart"
            ]
        ]
    },
    "dialMarginOffset": {
        "label": "Dial rings margin offset (%)",
        "from": -10.0,
        "to": 20.0,
        "step": 1.0
    },
    "dialNumberStyle": {
        "label": "Dial style",
        "choices": [
            [
                "none",
                "None"
            ],
            [
                "dots",
                "Dots"
            ],
            [
                "shapes",
                "Shapes"
            ],
            [
                "numbers",
                "Numbers"
            ],
            [
                "full",
                "Lines"
            ]
        ]
    },
    "dialStyle": {
        "label": "Dial style",
        "choices": [
            [
                "concentric",
                "Concentric"
            ],
            [
                "outer_only",
                "Outer only"
            ],
            [
                "inner_only",
                "Inner only"
            ],
            [
                "full_pixel3",
                "Pixel watch 3 dial"
            ],
            [
                "full_dense",
                "Full dense"
            ],
            [
                "minimal_arc",
                "Minimal arc"
            ],
            [
                "dots",
                "Dots"
            ],
            [
                "numbers",
                "Numbers (3-6-9-12)"
            ],
            [
                "full",
                "Full ticks"
            ],
            [
                "shapes",
                "Material shapes"
            ],
            [
                "none",
                "None"
            ]
        ]
    },
    "dimPastDays": {
        "label": "Fade past days"
    },
    "disableAnimationOnLock": {
        "label": "Disable clock animation on lock"
    },
    "dynamicAlbumColors": {
        "label": "Dynamic album colors"
    },
    "enableBackgroundPattern": {
        "label": "Enable background dotted pattern"
    },
    "enableCpu": {
        "label": "Processor"
    },
    "enableDisk": {
        "label": "Disk"
    },
    "enableGlassReflection": {
        "label": "Enable glass reflection"
    },
    "enableRam": {
        "label": "Memory"
    },
    "expressiveColors": {
        "label": "Stronger colors"
    },
    "filled": {
        "label": "Filled"
    },
    "fontSize": {
        "label": "Quote font size",
        "from": 10.0,
        "to": 32.0,
        "step": 1.0
    },
    "frameStyle": {
        "label": "Frame style",
        "choices": [
            [
                "none",
                "None"
            ],
            [
                "ring_thin",
                "Thin ring"
            ],
            [
                "ring_thick",
                "Thick ring"
            ],
            [
                "dot_ring",
                "Dot ring"
            ]
        ]
    },
    "glow.brightness": {
        "label": "Brightness",
        "from": 0.0,
        "to": 100.0,
        "step": 5.0
    },
    "glow.enable": {
        "label": "Enable glow"
    },
    "halfSize": {
        "label": "Half height"
    },
    "heavyFirst": {
        "label": "Heavy first"
    },
    "heavyTop": {
        "label": "Heavy on top"
    },
    "hideAllButtons": {
        "label": "Hide all controls"
    },
    "hourFontRound": {
        "label": "Hour roundness",
        "from": 0.0,
        "to": 100.0,
        "step": 5.0
    },
    "hourFontWeight": {
        "label": "Hour font weight",
        "from": 100.0,
        "to": 900.0,
        "step": 100.0
    },
    "hourFontWidth": {
        "label": "Hour width",
        "from": 50.0,
        "to": 150.0,
        "step": 5.0
    },
    "hourHandStyle": {
        "label": "Hour hand style",
        "choices": [
            [
                "fill",
                "Fill"
            ],
            [
                "hollow",
                "Hollow"
            ],
            [
                "classic",
                "Classic"
            ],
            [
                "hide",
                "Hide"
            ]
        ]
    },
    "hourMarks": {
        "label": "Hour marks"
    },
    "hourPixelSize": {
        "label": "Hour font size (% of base)",
        "from": 10.0,
        "to": 80.0,
        "step": 1.0
    },
    "imagePath": {
        "label": "Picture",
        "image": true
    },
    "intervalHours": {
        "label": "Reminder interval (hours)",
        "from": 1.0,
        "to": 12.0,
        "step": 1.0
    },
    "italicHeadline": {
        "label": "Italic headline"
    },
    "layout": {
        "label": "Layout",
        "choices": [
            [
                "horizontal",
                "Horizontal"
            ],
            [
                "vertical",
                "Vertical"
            ],
            [
                "list",
                "List"
            ],
            [
                "grid",
                "Grid pages"
            ],
            [
                "classic",
                "Classic"
            ],
            [
                "neural",
                "Neural expressive"
            ]
        ]
    },
    "leftComplication": {
        "label": "Left complication",
        "choices": [
            [
                "weather",
                "Weather info"
            ],
            [
                "battery",
                "Laptop battery"
            ],
            [
                "phone_battery",
                "Phone battery"
            ],
            [
                "bluetooth_battery",
                "Bluetooth battery"
            ],
            [
                "water_reminder",
                "Water drink counter"
            ],
            [
                "cpu_usage",
                "CPU usage"
            ],
            [
                "memory_usage",
                "RAM memory usage"
            ],
            [
                "none",
                "None"
            ]
        ]
    },
    "materialShape": {
        "label": "Material shape",
        "choices": [
            [
                "Circle",
                "Circle"
            ],
            [
                "Square",
                "Square"
            ],
            [
                "Slanted",
                "Slanted"
            ],
            [
                "Arch",
                "Arch"
            ],
            [
                "Arrow",
                "Arrow"
            ],
            [
                "Pill",
                "Pill"
            ],
            [
                "Diamond",
                "Diamond"
            ],
            [
                "Pentagon",
                "Pentagon"
            ],
            [
                "Gem",
                "Gem"
            ],
            [
                "VerySunny",
                "Very sunny"
            ],
            [
                "Sunny",
                "Sunny"
            ],
            [
                "Cookie4Sided",
                "Cookie 4 sided"
            ],
            [
                "Cookie6Sided",
                "Cookie 6 sided"
            ],
            [
                "Cookie7Sided",
                "Cookie 7 sided"
            ],
            [
                "Cookie9Sided",
                "Cookie 9 sided"
            ],
            [
                "Cookie12Sided",
                "Cookie 12 sided"
            ],
            [
                "Clover4Leaf",
                "Clover 4 leaf"
            ],
            [
                "Clover8Leaf",
                "Clover 8 leaf"
            ],
            [
                "SoftBurst",
                "Soft burst"
            ],
            [
                "Flower",
                "Flower"
            ],
            [
                "Puffy",
                "Puffy"
            ],
            [
                "PuffyDiamond",
                "Puffy diamond"
            ],
            [
                "Heart",
                "Heart"
            ]
        ]
    },
    "maxEventsPerDay": {
        "label": "Events per day",
        "from": 1.0,
        "to": 3.0,
        "step": 1.0
    },
    "minuteHandStyle": {
        "label": "Minute hand style",
        "choices": [
            [
                "thin",
                "Thin"
            ],
            [
                "medium",
                "Medium"
            ],
            [
                "bold",
                "Bold"
            ],
            [
                "classic",
                "Classic"
            ],
            [
                "hide",
                "Hide"
            ]
        ]
    },
    "minutePillLeftMargin": {
        "label": "Minute pill position x (%)",
        "from": 20.0,
        "to": 90.0,
        "step": 1.0
    },
    "minuteStyle": {
        "label": "Minute pill style",
        "choices": [
            [
                "pill_horizontal",
                "Horizontal"
            ],
            [
                "pill_round",
                "Round"
            ],
            [
                "text_only",
                "Text only"
            ],
            [
                "hide",
                "Hide"
            ]
        ]
    },
    "monochrome": {
        "label": "Monochrome"
    },
    "morphArt": {
        "label": "Morph cover"
    },
    "orientation": {
        "label": "Orientation",
        "choices": [
            [
                "horizontal",
                "Columns"
            ],
            [
                "vertical",
                "Rows"
            ]
        ]
    },
    "progressShape": {
        "label": "Progress shape",
        "choices": [
            [
                "Circle",
                "Circle"
            ],
            [
                "Square",
                "Square"
            ],
            [
                "Slanted",
                "Slanted"
            ],
            [
                "Arch",
                "Arch"
            ],
            [
                "Arrow",
                "Arrow"
            ],
            [
                "Pill",
                "Pill"
            ],
            [
                "Diamond",
                "Diamond"
            ],
            [
                "Pentagon",
                "Pentagon"
            ],
            [
                "Gem",
                "Gem"
            ],
            [
                "VerySunny",
                "Very sunny"
            ],
            [
                "Sunny",
                "Sunny"
            ],
            [
                "Cookie4Sided",
                "Cookie 4 sided"
            ],
            [
                "Cookie6Sided",
                "Cookie 6 sided"
            ],
            [
                "Cookie7Sided",
                "Cookie 7 sided"
            ],
            [
                "Cookie9Sided",
                "Cookie 9 sided"
            ],
            [
                "Cookie12Sided",
                "Cookie 12 sided"
            ],
            [
                "Clover4Leaf",
                "Clover 4 leaf"
            ],
            [
                "Clover8Leaf",
                "Clover 8 leaf"
            ],
            [
                "SoftBurst",
                "Soft burst"
            ],
            [
                "Flower",
                "Flower"
            ],
            [
                "Puffy",
                "Puffy"
            ],
            [
                "PuffyDiamond",
                "Puffy diamond"
            ],
            [
                "Heart",
                "Heart"
            ]
        ]
    },
    "quoteEnable": {
        "label": "Quote"
    },
    "quoteText": {
        "label": "Your quote",
        "text": true
    },
    "reminderText": {
        "label": "Reminder text",
        "text": true
    },
    "rightComplication": {
        "label": "Right complication",
        "choices": [
            [
                "weather",
                "Weather info"
            ],
            [
                "battery",
                "Laptop battery"
            ],
            [
                "phone_battery",
                "Phone battery"
            ],
            [
                "bluetooth_battery",
                "Bluetooth battery"
            ],
            [
                "water_reminder",
                "Water drink counter"
            ],
            [
                "cpu_usage",
                "CPU usage"
            ],
            [
                "memory_usage",
                "RAM memory usage"
            ],
            [
                "none",
                "None"
            ]
        ]
    },
    "romanNumerals": {
        "label": "Roman numerals"
    },
    "rotateAlbumArt": {
        "label": "Rotate album art"
    },
    "secondHandStyle": {
        "label": "Second hand style",
        "choices": [
            [
                "line",
                "Line"
            ],
            [
                "dot",
                "Dot"
            ],
            [
                "classic",
                "Classic"
            ],
            [
                "hide",
                "Hide"
            ]
        ]
    },
    "showAmPmChip": {
        "label": "Show AM/PM chip (12-Hour mode)"
    },
    "showArc24h": {
        "label": "Show 24h progress arc"
    },
    "showArtist": {
        "label": "Show artist"
    },
    "showBackground": {
        "label": "Background"
    },
    "showBatteryPill": {
        "label": "Show battery pill"
    },
    "showBedtimeIcon": {
        "label": "Show bedtime icon"
    },
    "showBezelRing": {
        "label": "Show bezel ring"
    },
    "showCity": {
        "label": "Show city"
    },
    "showDate": {
        "label": "Show date"
    },
    "showDateComplication": {
        "label": "Show date complication"
    },
    "showDayPill": {
        "label": "Day pill"
    },
    "showDayRing": {
        "label": "Day ring"
    },
    "showDetail": {
        "label": "Details"
    },
    "showDetails": {
        "label": "Used and total"
    },
    "showDevicePill": {
        "label": "Show audio device pill"
    },
    "showDial": {
        "label": "Show dial"
    },
    "showDigitalTimePill": {
        "label": "Show digital time pill"
    },
    "showDistroLogo": {
        "label": "Show distro logo"
    },
    "showDots": {
        "label": "Dots or numbers behind"
    },
    "showEventDots": {
        "label": "Event dots"
    },
    "showEvents": {
        "label": "Show events"
    },
    "showHourHand": {
        "label": "Hour bubble"
    },
    "showHourMarks": {
        "label": "Show inner hour marks"
    },
    "showHourSubDial": {
        "label": "Show hour sub-Dial"
    },
    "showHourText": {
        "label": "Show hour text"
    },
    "showInnerNumbers": {
        "label": "Show inner numbers (05-55)"
    },
    "showKdeConnect": {
        "label": "Phone connection"
    },
    "showLabels": {
        "label": "Labels"
    },
    "showMinuteBubble": {
        "label": "Minute bubble"
    },
    "showMinuteDot": {
        "label": "Show minute dot on ring"
    },
    "showMinuteHand": {
        "label": "Show minute hand"
    },
    "showMinutes": {
        "label": "Minutes moon"
    },
    "showMonthPill": {
        "label": "Month pill"
    },
    "showMonthRing": {
        "label": "Month ring"
    },
    "showNextButton": {
        "label": "Show next button"
    },
    "showNextEvent": {
        "label": "Next event"
    },
    "showNumberRing": {
        "label": "Show number ring (12, 3, 6, 9)"
    },
    "showNumerals": {
        "label": "Hour numerals"
    },
    "showOrnament": {
        "label": "Ornament"
    },
    "showOtherMonths": {
        "label": "Other months' days"
    },
    "showOuterNumbers": {
        "label": "Show outer numbers (00-58)"
    },
    "showOverlay": {
        "label": "Text on the picture"
    },
    "showPartOfDay": {
        "label": "Part of the day"
    },
    "showPlayLabel": {
        "label": "Play label"
    },
    "showPlayerChip": {
        "label": "Player tag"
    },
    "showPosition": {
        "label": "Position in the list"
    },
    "showPrevButton": {
        "label": "Show previous button"
    },
    "showPreviousToggle": {
        "label": "Show previous toggle"
    },
    "showProgress": {
        "label": "Today's progress"
    },
    "showProgressSlider": {
        "label": "Show progress slider"
    },
    "showSecondHand": {
        "label": "Show second hand"
    },
    "showSeconds": {
        "label": "Show seconds"
    },
    "showShape": {
        "label": "Shape behind the day"
    },
    "showSunsetComplication": {
        "label": "Show sunset gauge"
    },
    "showSunsetDial": {
        "label": "Show sunset sub-Dial (Top)"
    },
    "showTickMarks": {
        "label": "Show tick marks"
    },
    "showTicks": {
        "label": "Show minute track"
    },
    "showTimeInfo": {
        "label": "Show time info"
    },
    "showTimes": {
        "label": "Times"
    },
    "showTopLabel": {
        "label": "Show 'TIME' top header"
    },
    "showWeek": {
        "label": "Show week"
    },
    "showWeekNumber": {
        "label": "Week number"
    },
    "showWeekPill": {
        "label": "Weekday pill"
    },
    "showWeekRing": {
        "label": "Weekday ring"
    },
    "showWeekShapes": {
        "label": "Week as shapes"
    },
    "sides": {
        "label": "Sides",
        "from": 3.0,
        "to": 24.0,
        "step": 1.0
    },
    "size": {
        "label": "Font size",
        "from": 160.0,
        "to": 420.0,
        "step": 10.0
    },
    "style": {
        "label": "Visual style",
        "choices": [
            [
                "default",
                "Default"
            ],
            [
                "expressive",
                "Expressive"
            ],
            [
                "neural",
                "Neural"
            ],
            [
                "outline",
                "Outline"
            ],
            [
                "solid",
                "Solid"
            ],
            [
                "dot",
                "Dot"
            ],
            [
                "gnome",
                "Gnome like"
            ],
            [
                "real-gnome",
                "Real gnome"
            ],
            [
                "soft-focus",
                "Soft focus"
            ],
            [
                "camera-push",
                "Camera push"
            ],
            [
                "depth",
                "Depth"
            ],
            [
                "card-lift",
                "Card lift"
            ],
            [
                "desaturate",
                "Desaturate"
            ],
            [
                "directional",
                "Directional"
            ],
            [
                "material-shape",
                "Material shape"
            ],
            [
                "horizon",
                "Horizon"
            ],
            [
                "tessera",
                "Tessera"
            ],
            [
                "sculpt",
                "Sculpt"
            ],
            [
                "segments",
                "Segments"
            ],
            [
                "ring",
                "Ring"
            ],
            [
                "tonal",
                "Tonal"
            ],
            [
                "static",
                "Static"
            ],
            [
                "scroller",
                "Scroller"
            ],
            [
                "material",
                "Material 3"
            ],
            [
                "orbs",
                "Orbs"
            ],
            [
                "relief",
                "Relief"
            ],
            [
                "classic",
                "Classic"
            ],
            [
                "windows11",
                "Windows 11"
            ],
            [
                "android16",
                "Android 16"
            ],
            [
                "oneui",
                "One UI"
            ],
            [
                "comfortable",
                "Comfortable"
            ],
            [
                "compact",
                "Compact"
            ]
        ]
    },
    "subdialMarginOffset": {
        "label": "Sub-Dials margin offset (%)",
        "from": -10.0,
        "to": 20.0,
        "step": 1.0
    },
    "textShadow": {
        "label": "Text shadow"
    },
    "timeIndicators": {
        "label": "Digits in the middle"
    },
    "tintArtCover": {
        "label": "Tint art cover"
    },
    "use24h": {
        "label": "Use 24-Hour format"
    },
    "useAccentColor": {
        "label": "Accent color on the hours"
    },
    "useAlbumColors": {
        "label": "Use album colors"
    },
    "useAltColors": {
        "label": "Use card background colors"
    },
    "useBlackBg": {
        "label": "Black background"
    },
    "useSchemeBackground": {
        "label": "Use color scheme background"
    },
    "visualizer.blur": {
        "label": "Blur",
        "from": 0.0,
        "to": 50.0,
        "step": 1.0
    },
    "visualizer.enable": {
        "label": "Enable visualizer"
    },
    "visualizer.opacity": {
        "label": "Opacity",
        "from": 0,
        "to": 1,
        "step": 0.05
    },
    "visualizer.smoothing": {
        "label": "Smoothing",
        "from": 1.0,
        "to": 20.0,
        "step": 1.0
    },
    "wavyRing": {
        "label": "Wavy ring"
    },
    "weightFollowsMinutes": {
        "label": "Minutes weigh the hour"
    },
    "widthFollowsHour": {
        "label": "Width follows the hour"
    }
};
