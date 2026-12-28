pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.common.functions

Singleton {
    id: root
    property QtObject darkColors
    property QtObject lightColors
    property QtObject colors
    property QtObject radius
    property QtObject font
    property QtObject transition
    property string iconsPath: `${Directories.assetsPath}/icons/fluent`
    property bool dark: Appearance.m3colors.darkmode

    readonly property bool transparencyEnabled: Config.options.appearance.transparency.enable
    property real backgroundTransparency: transparencyEnabled ? 0.16 : 0
    property real panelBackgroundTransparency: transparencyEnabled ? 0.14 : 0
    property real panelLayerTransparency: root.dark ? 0.9 : 0.7
    property real contentTransparency: root.dark ? 0.87 : 0.5
    function applyBackgroundTransparency(col) {
        return ColorUtils.applyAlpha(col, 1 - root.backgroundTransparency)
    }
    function applyContentTransparency(col) {
        return ColorUtils.applyAlpha(col, 1 - root.contentTransparency)
    }
    // Both Waffle palettes follow the active Matugen palette and glass tokens.
    lightColors: QtObject {
        id: lightColors
        property color bgPanelBody: Appearance.glass.panel
        property color bgPanelSeparator: Appearance.glass.border
        property color bg0: Appearance.glass.bar
        property color bg0Border: Appearance.glass.borderSoft
        property color bg1Base: Appearance.glass.panel
        property color bg1: Appearance.glass.card
        property color bg1Hover: Appearance.glass.controlHover
        property color bg1Active: Appearance.glass.controlActive
        property color bg1Border: Appearance.glass.border
        property color bg2: Appearance.glass.control
        property color bg2Base: Appearance.glass.panelStrong
        property color bg2Hover: Appearance.glass.controlHover
        property color bg2Active: Appearance.glass.controlActive
        property color bg2Border: Appearance.glass.borderStrong
        property color subfg: Appearance.colors.colOnSurfaceVariant
        property color fg: Appearance.colors.colOnSurface
        property color fg1: Appearance.m3colors.m3onPrimaryContainer
        property color inactiveIcon: Appearance.m3colors.m3outline
        property color controlBgInactive: Appearance.m3colors.m3secondaryContainer
        property color controlBg: Appearance.m3colors.m3outline
        property color controlBgHover: Appearance.m3colors.m3onSurfaceVariant
        property color controlFg: Appearance.m3colors.m3surfaceContainerLowest
        property color accentUnfocused: Appearance.m3colors.m3outline
        property color link: Appearance.m3colors.m3primary
        property color inputBg: Appearance.glass.input
    }
    darkColors: QtObject {
        id: darkColors
        property color bgPanelBody: Appearance.glass.panel
        property color bgPanelSeparator: Appearance.glass.border
        property color bg0: Appearance.glass.bar
        property color bg0Border: Appearance.glass.borderSoft
        property color bg1Base: Appearance.glass.panel
        property color bg1: Appearance.glass.card
        property color bg1Hover: Appearance.glass.controlHover
        property color bg1Active: Appearance.glass.controlActive
        property color bg1Border: Appearance.glass.border
        property color bg2Base: Appearance.glass.panelStrong
        property color bg2: Appearance.glass.control
        property color bg2Hover: Appearance.glass.controlHover
        property color bg2Active: Appearance.glass.controlActive
        property color bg2Border: Appearance.glass.borderStrong
        property color subfg: Appearance.colors.colOnSurfaceVariant
        property color fg: Appearance.colors.colOnSurface
        property color fg1: Appearance.m3colors.m3onPrimaryContainer
        property color inactiveIcon: Appearance.m3colors.m3outline
        property color controlBgInactive: Appearance.m3colors.m3secondaryContainer
        property color controlBg: Appearance.m3colors.m3outline
        property color controlBgHover: Appearance.m3colors.m3onSurfaceVariant
        property color controlFg: Appearance.m3colors.m3surfaceContainerLowest
        property color accentUnfocused: Appearance.m3colors.m3outline
        property color link: Appearance.m3colors.m3primary
        property color inputBg: Appearance.glass.input
    }
    colors: QtObject {
        id: colors
        // Special
        property color shadow: Appearance.glass.shadow
        property color ambientShadow: Appearance.glass.borderStrong
        property color bgPanelFooterBase: Appearance.glass.panelDeep
        property color bgPanelFooterBackground: Appearance.glass.panelDeep
        property color bgPanelFooter: Appearance.glass.panelSoft
        property color bgPanelBodyBase: Appearance.glass.panel
        property color bgPanelBody: Appearance.glass.panel
        property color bgPanelSeparator: Appearance.glass.border
        // Layer 0
        property color bg0Base: Appearance.glass.bar
        property color bg0: Appearance.glass.bar
        property color bg0Border: Appearance.glass.borderSoft
        // Layer 1
        property color bg1Base: Appearance.glass.panel
        property color bg1: Appearance.glass.card
        property color bg1Hover: Appearance.glass.controlHover
        property color bg1Active: Appearance.glass.controlActive
        property color bg1Border: Appearance.glass.border
        // Layer 2
        property color bg2Base: Appearance.glass.panelStrong
        property color bg2: Appearance.glass.control
        property color bg2Hover: Appearance.glass.controlHover
        property color bg2Active: Appearance.glass.controlActive
        property color bg2Border: Appearance.glass.borderStrong
        // Foreground / Text
        property color subfg: root.dark ? root.darkColors.subfg : root.lightColors.subfg
        property color fg: root.dark ? root.darkColors.fg : root.lightColors.fg
        property color fg1: root.dark ? root.darkColors.fg1 : root.lightColors.fg1
        property color inactiveIcon: root.dark ? root.darkColors.inactiveIcon : root.lightColors.inactiveIcon
        property color link: root.dark ? root.darkColors.link : root.lightColors.link
        // Controls
        property color controlBgInactive: root.dark ? root.darkColors.controlBgInactive : root.lightColors.controlBgInactive
        property color controlBg: root.dark ? root.darkColors.controlBg : root.lightColors.controlBg
        property color controlBgHover: root.dark ? root.darkColors.controlBgHover : root.lightColors.controlBgHover
        property color controlFg: root.dark ? root.darkColors.controlFg : root.lightColors.controlFg
        property color inputBg: root.dark ? root.darkColors.inputBg : root.lightColors.inputBg
        property color danger: Appearance.colors.colError
        property color dangerActive: Appearance.colors.colErrorActive
        property color warning: Appearance.m3colors.m3tertiary
        // Accent
        property color accent: Appearance.colors.colPrimary
        property color accentHover: Appearance.colors.colPrimaryHover
        property color accentActive: Appearance.colors.colPrimaryActive
        property color accentUnfocused: root.dark ? root.darkColors.accentUnfocused : root.lightColors.accentUnfocused
        property color accentFg: Appearance.colors.colOnPrimary
        property color selection: Appearance.colors.colPrimaryContainer
        property color selectionFg: Appearance.colors.colOnPrimaryContainer
    }

    radius: QtObject {
        id: radius
        property int none: 0
        property int small: 2
        property int medium: 4
        property int large: 8
        property int xLarge: 12
    }

    font: QtObject {
        id: font
        property QtObject family: QtObject {
            property string ui: "Noto Sans"
        }
        property QtObject weight: QtObject { // Noto is not Segoe, so we might use slightly different weights
            property int thin: Font.Normal
            property int regular: Font.Medium
            property int strong: Font.DemiBold
            property int stronger: (Font.DemiBold + 2*Font.Bold) / 3
            property int strongest: Font.Bold
        }
        property QtObject pixelSize: QtObject {
            property real normal: 11
            property real large: 13
            property real larger: 15
            property real xlarger: 17
        }
        property QtObject variableAxes: QtObject {
            property var ui: ({
                "wdth": 25
            })
        }
    }

    transition: QtObject {
        id: transition

        property int velocity: 850

        property QtObject easing: QtObject {
            property QtObject bezierCurve: QtObject {
                readonly property list<real> easeInOut: [0.42,0.00,0.58,1.00,1,1]
                readonly property list<real> easeIn: [0,1,1,1,1,1]
                readonly property list<real> easeOut: [1,0,1,1,1,1]
            }
        }

        property Component color: Component {
            ColorAnimation {
                duration: 80
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeIn
            }
        }

        property Component opacity: Component {
            NumberAnimation {
                duration: 120
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeIn
            }
        }

        property Component resize: Component { // TODO: better curve needed
            NumberAnimation {
                duration: 200
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeIn
            }
        }

        property Component enter: Component {
            NumberAnimation {
                duration: 250
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeIn
            }
        }

        property Component exit: Component {
            NumberAnimation {
                duration: 250
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeOut
            }
        }

        property Component move: Component {
            NumberAnimation {
                duration: 170
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeInOut
            }
        }

        property Component rotate: Component {
            NumberAnimation {
                duration: 170
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeInOut
            }
        }

        property Component anchor: Component {
            AnchorAnimation {
                duration: 160
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeIn
            }
        }

        property Component longMovement: Component {
            NumberAnimation {
                duration: 1000
                easing.type: Easing.BezierSpline
                easing.bezierCurve: transition.easing.bezierCurve.easeIn
            }
        }

        property Component scroll: Component {
            NumberAnimation {
                duration: 250
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.0, 0.0, 0.25, 1.0, 1, 1]
            }
        }
    }
}
