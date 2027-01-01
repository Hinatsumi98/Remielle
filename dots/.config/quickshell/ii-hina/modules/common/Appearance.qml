import QtQuick
import Quickshell
import Quickshell.Io
import qs.modules.common.functions
pragma Singleton
pragma ComponentBehavior: Bound

Singleton {
    id: root
    property QtObject m3colors
    property QtObject animation
    property QtObject animationCurves
    property QtObject colors
    property QtObject glass
    property QtObject rounding
    property QtObject font
    property QtObject sizes
    property string syntaxHighlightingTheme
    property var matugenPalette: ({})

    function paletteColor(role, fallback) {
        const value = root.matugenPalette[role]
        return typeof value === "string" && value.length > 0 ? value : fallback
    }

    FileView {
        id: matugenPaletteView
        path: `${FileUtils.trimFileProtocol(Directories.config)}/matugen/generated/palette.json`
        watchChanges: true
        onLoaded: {
            try {
                root.matugenPalette = JSON.parse(matugenPaletteView.text())
            } catch (error) {
                console.warn("[Appearance] Failed to read Matugen palette:", error)
            }
        }
        onFileChanged: paletteReloadTimer.restart()
    }

    Timer {
        id: paletteReloadTimer
        interval: 100
        repeat: false
        onTriggered: matugenPaletteView.reload()
    }

    Component.onCompleted: matugenPaletteView.reload()

    // The static values below are fallbacks; Matugen updates the active palette on wallpaper changes.
    property real autoBackgroundTransparency: 0.07
    property real autoContentTransparency: 0.9
    property real backgroundTransparency: Config?.options.appearance.transparency.enable ? Config?.options.appearance.transparency.automatic ? autoBackgroundTransparency : Config?.options.appearance.transparency.backgroundTransparency : 0
    property real contentTransparency: Config?.options.appearance.transparency.automatic ? autoContentTransparency : Config?.options.appearance.transparency.contentTransparency
    // Central opacity driver for the glass surfaces. It still respects the existing
    // transparency settings while keeping panels translucent enough for blur.
    property bool moreReadable: Config?.options.appearance.transparency.moreReadable ?? false
    // Least opacity of any glass surface, only used by the "more readable" mode
    // Dark text on light glass needs more behind it
    property real glassFloor: root.moreReadable ? 0.8 : m3colors.darkmode ? 0 : 0.6
    property real glassBaseOpacity: {
        const transparency = Config?.options.appearance.transparency
        const opacity = !transparency?.enable ? 0.72
            : transparency.automatic ? 0.50
            : Math.max(0.4, Math.min(0.95, transparency.glassOpacity)) // Hyprland doesn't blur surfaces below 0.35
        return Math.max(opacity, root.moreReadable ? 0.88 : m3colors.darkmode ? 0 : 0.72)
    }

    readonly property real textScale: Math.max(0.9, Math.min(1.25, Config?.options.appearance.textScale ?? 1))
    readonly property real motion: Config?.options.appearance.reduceMotion ? 0 : 1 // Animation durations are multiplied by this

    m3colors: QtObject {
        property bool darkmode: (root.matugenPalette?.mode ?? "dark") !== "light"
        property bool transparent: false
        property color m3background: root.paletteColor("background", "#0b0a12")
        property color m3onBackground: root.paletteColor("on_background", "#efeaf2")
        property color m3surface: root.paletteColor("surface", "#0b0a12")
        property color m3surfaceDim: root.paletteColor("surface_dim", "#0b0a12")
        property color m3surfaceBright: root.paletteColor("surface_bright", "#2e3d5c")
        property color m3surfaceContainerLowest: root.paletteColor("surface_container_lowest", "#060509")
        property color m3surfaceContainerLow: root.paletteColor("surface_container_low", "#100e18")
        property color m3surfaceContainer: root.paletteColor("surface_container", "#16141f")
        property color m3surfaceContainerHigh: root.paletteColor("surface_container_high", "#1d1a28")
        property color m3surfaceContainerHighest: root.paletteColor("surface_container_highest", "#262233")
        property color m3onSurface: root.paletteColor("on_surface", "#efeaf2")
        property color m3surfaceVariant: root.paletteColor("surface_variant", "#2e3a54")
        property color m3onSurfaceVariant: root.paletteColor("on_surface_variant", "#b0c0d9")
        property color m3inverseSurface: root.paletteColor("inverse_surface", "#efeaf2")
        property color m3inverseOnSurface: root.paletteColor("inverse_on_surface", "#0b0a12")
        property color m3outline: root.paletteColor("outline", "#8b8494")
        property color m3outlineVariant: root.paletteColor("outline_variant", "#2e3a54")
        property color m3shadow: root.paletteColor("shadow", "#000000")
        property color m3scrim: root.paletteColor("scrim", "#000000")
        property color m3surfaceTint: root.paletteColor("surface_tint", "#ee9fbe")
        property color m3primary: root.paletteColor("primary", "#ee9fbe")
        property color m3onPrimary: root.paletteColor("on_primary", "#06243d")
        property color m3primaryContainer: root.paletteColor("primary_container", "#4e2438")
        property color m3onPrimaryContainer: root.paletteColor("on_primary_container", "#d6eeff")
        property color m3inversePrimary: root.paletteColor("inverse_primary", "#2c628f")
        property color m3secondary: root.paletteColor("secondary", "#c9c6d8")
        property color m3onSecondary: root.paletteColor("on_secondary", "#1b2a42")
        property color m3secondaryContainer: root.paletteColor("secondary_container", "#2a3b59")
        property color m3onSecondaryContainer: root.paletteColor("on_secondary_container", "#dce7fa")
        property color m3tertiary: root.paletteColor("tertiary", "#ab9be0")
        property color m3onTertiary: root.paletteColor("on_tertiary", "#341b45")
        property color m3tertiaryContainer: root.paletteColor("tertiary_container", "#432659")
        property color m3onTertiaryContainer: root.paletteColor("on_tertiary_container", "#f1dcff")
        property color m3error: root.paletteColor("error", "#ff5c77")
        property color m3onError: root.paletteColor("on_error", "#590016")
        property color m3errorContainer: root.paletteColor("error_container", "#6e1b31")
        property color m3onErrorContainer: root.paletteColor("on_error_container", "#ffd9df")
        property color m3primaryFixed: root.paletteColor("primary_fixed", "#cfeaff")
        property color m3primaryFixedDim: root.paletteColor("primary_fixed_dim", "#ee9fbe")
        property color m3onPrimaryFixed: root.paletteColor("on_primary_fixed", "#041b2e")
        property color m3onPrimaryFixedVariant: root.paletteColor("on_primary_fixed_variant", "#1c4f78")
        property color m3secondaryFixed: root.paletteColor("secondary_fixed", "#d8e4fa")
        property color m3secondaryFixedDim: root.paletteColor("secondary_fixed_dim", "#c9c6d8")
        property color m3onSecondaryFixed: root.paletteColor("on_secondary_fixed", "#0e1a2e")
        property color m3onSecondaryFixedVariant: root.paletteColor("on_secondary_fixed_variant", "#364a6b")
        property color m3tertiaryFixed: root.paletteColor("tertiary_fixed", "#eedbff")
        property color m3tertiaryFixedDim: root.paletteColor("tertiary_fixed_dim", "#ab9be0")
        property color m3onTertiaryFixed: root.paletteColor("on_tertiary_fixed", "#210d30")
        property color m3onTertiaryFixedVariant: root.paletteColor("on_tertiary_fixed_variant", "#55346e")
        property color m3success: root.paletteColor("success", "#8ee3d4")
        property color m3onSuccess: root.paletteColor("on_success", "#07332c")
        property color m3successContainer: root.paletteColor("success_container", "#174d44")
        property color m3onSuccessContainer: root.paletteColor("on_success_container", "#c7f7ee")
        property color term0: root.paletteColor("term0", "#0b0a12")
        property color term1: root.paletteColor("term1", "#e05a73")
        property color term2: root.paletteColor("term2", "#72c9b8")
        property color term3: root.paletteColor("term3", "#dec28b")
        property color term4: root.paletteColor("term4", "#78b9f5")
        property color term5: root.paletteColor("term5", "#ab9be0")
        property color term6: root.paletteColor("term6", "#89e0f0")
        property color term7: root.paletteColor("term7", "#d9e6f5")
        property color term8: root.paletteColor("term8", "#485978")
        property color term9: root.paletteColor("term9", "#ff7a93")
        property color term10: root.paletteColor("term10", "#92e6d5")
        property color term11: root.paletteColor("term11", "#f2daa8")
        property color term12: root.paletteColor("term12", "#ee9fbe")
        property color term13: root.paletteColor("term13", "#d8b8f2")
        property color term14: root.paletteColor("term14", "#b0f0ff")
        property color term15: root.paletteColor("term15", "#f2f8ff")
    }

    // Shared frosted-glass design tokens. Every fill/border is derived from the
    // active Matugen palette; static fallbacks live only in m3colors above.
    glass: QtObject {
        // Liquid-glass tokens: a dark frosted tint lets the Matugen wallpaper show
        // through while lighter inner surfaces, thin luminous rims, and a top sheen
        // keep text readable over busy backgrounds.
        property color tint: ColorUtils.mix(m3colors.m3background, m3colors.m3surfaceContainer, 0.62)
        property color tintRaised: ColorUtils.mix(m3colors.m3background, m3colors.m3surfaceContainerHigh, 0.55)
        property color tintLow: ColorUtils.mix(m3colors.m3background, m3colors.m3surfaceContainerLow, 0.65)
        property color panel: ColorUtils.applyAlpha(ColorUtils.mix(tint, m3colors.m3primary, 0.94), root.glassBaseOpacity)
        property color panelTop: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tint, m3colors.m3onSurface, 0.90), m3colors.m3primary, 0.94), Math.min(1, root.glassBaseOpacity + 0.05))
        property color panelBottom: ColorUtils.applyAlpha(ColorUtils.mix(tint, m3colors.m3background, 0.85), root.glassBaseOpacity)
        property color panelStrong: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.95), m3colors.m3primary, 0.93), Math.min(1, root.glassBaseOpacity + 0.08))
        property color panelSoft: ColorUtils.applyAlpha(ColorUtils.mix(tintLow, m3colors.m3primary, 0.95), Math.max(0.34, root.glassBaseOpacity - 0.12, root.glassFloor))
        property color panelDeep: ColorUtils.applyAlpha(tint, Math.max(0.42, root.glassBaseOpacity - 0.04, root.glassFloor))
        property color bar: ColorUtils.applyAlpha(ColorUtils.mix(tint, m3colors.m3primary, 0.92), Math.max(0.58, root.glassBaseOpacity - 0.02, root.glassFloor))
        property color card: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintLow, m3colors.m3onSurface, 0.88), m3colors.m3primary, 0.94), Math.max(0.54, root.glassBaseOpacity + 0.02, root.glassFloor))
        property color control: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.88), m3colors.m3primary, 0.92), Math.max(0.54, root.glassBaseOpacity - 0.02, root.glassFloor))
        property color controlHover: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.80), m3colors.m3primary, 0.93), Math.min(1, root.glassBaseOpacity + 0.02))
        property color controlActive: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.74), m3colors.m3primary, 0.93), Math.min(1, root.glassBaseOpacity + 0.06))
        property color input: ColorUtils.applyAlpha(ColorUtils.mix(tintLow, m3colors.m3background, 0.75), Math.max(0.46, root.glassBaseOpacity - 0.10, root.glassFloor))
        property color toolbar: ColorUtils.applyAlpha(ColorUtils.mix(tintRaised, m3colors.m3primary, 0.94), Math.min(1, root.glassBaseOpacity + 0.02))
        // Tinted glass for selected and accented surfaces
        property real accentOpacity: Math.min(1, root.glassBaseOpacity + 0.24)
        property color tooltip: ColorUtils.applyAlpha(m3colors.m3surfaceContainerHighest, 0.92)
        property color scrim: ColorUtils.applyAlpha(m3colors.m3scrim, 0.48)
        property color border: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3outlineVariant, m3colors.m3onSurface, 0.35), 0.38)
        property color borderSoft: ColorUtils.applyAlpha(m3colors.m3outlineVariant, 0.42)
        property color borderStrong: ColorUtils.applyAlpha(m3colors.m3onSurface, 0.36)
        property color borderAccent: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3primary, m3colors.m3onSurface, 0.50), 0.46)
        property color highlight: ColorUtils.applyAlpha(shine, 0.13)
        property color sheen: ColorUtils.applyAlpha(shine, 0.15)
        property color sheenSoft: ColorUtils.applyAlpha(shine, 0.04)
        property color shade: ColorUtils.applyAlpha(m3colors.m3background, 0.18)
        property color topSheen: ColorUtils.applyAlpha(shine, 0.38)
        property color shadow: ColorUtils.applyAlpha(m3colors.m3shadow, m3colors.darkmode ? 0.50 : 0.25)
        property color glow: ColorUtils.applyAlpha(m3colors.m3primary, 0.20)
        // Reflections stay bright in light mode
        property color shine: m3colors.darkmode ? m3colors.m3onSurface : m3colors.m3surfaceContainerLowest
        property int borderWidth: 1

        // Layered liquid-glass surfaces used by the settings app.
        property color settingsPaneTop: ColorUtils.applyAlpha(ColorUtils.mix(tintRaised, m3colors.m3primary, 0.96), Math.max(0.20, root.glassBaseOpacity * 0.42, root.glassFloor))
        property color settingsPane: ColorUtils.applyAlpha(ColorUtils.mix(tint, m3colors.m3primary, 0.97), Math.max(0.16, root.glassBaseOpacity * 0.34, root.glassFloor))
        property color settingsPaneBottom: ColorUtils.applyAlpha(ColorUtils.mix(tintLow, m3colors.m3background, 0.90), Math.max(0.18, root.glassBaseOpacity * 0.38, root.glassFloor))
        property color settingsCardTop: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.935), m3colors.m3primary, 0.94), Math.max(0.34, root.glassBaseOpacity * 0.82, root.glassFloor))
        property color settingsCard: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.95), m3colors.m3primary, 0.95), Math.max(0.30, root.glassBaseOpacity * 0.76, root.glassFloor))
        property color settingsCardBottom: ColorUtils.applyAlpha(ColorUtils.mix(tint, m3colors.m3background, 0.86), Math.max(0.26, root.glassBaseOpacity * 0.68, root.glassFloor))
        property color settingsMenu: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.95), m3colors.m3primary, 0.95), Math.min(1, root.glassBaseOpacity + 0.40))
        property color settingsInsetStrong: ColorUtils.applyAlpha(ColorUtils.mix(tintLow, m3colors.m3primary, 0.97), Math.max(0.24, root.glassBaseOpacity * 0.50, root.glassFloor))
        property color settingsInset: ColorUtils.applyAlpha(ColorUtils.mix(tintLow, m3colors.m3background, 0.82), Math.max(0.20, root.glassBaseOpacity * 0.42, root.glassFloor))
        property color settingsTile: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.925), m3colors.m3primary, 0.95), Math.max(0.24, root.glassBaseOpacity * 0.55, root.glassFloor))
        property color settingsTileHover: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.88), m3colors.m3primary, 0.94), Math.max(0.28, root.glassBaseOpacity * 0.62, root.glassFloor))
        property color settingsTileActive: ColorUtils.applyAlpha(ColorUtils.mix(ColorUtils.mix(tintRaised, m3colors.m3onSurface, 0.84), m3colors.m3primary, 0.93), Math.max(0.32, root.glassBaseOpacity * 0.70, root.glassFloor))
        property color settingsTileSelected: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3primaryContainer, m3colors.m3primary, 0.88), Math.max(0.30, root.glassBaseOpacity * 0.66, root.glassFloor))
        property color settingsTileSelectedHover: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3primaryContainer, m3colors.m3primary, 0.82), Math.max(0.34, root.glassBaseOpacity * 0.74, root.glassFloor))
        property color settingsBorder: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3primary, m3colors.m3onSurface, 0.72), 0.30)
        property color settingsBorderSoft: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3outlineVariant, m3colors.m3onSurface, 0.30), 0.30)
        property color settingsBorderStrong: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3primary, m3colors.m3onSurface, 0.55), 0.46)
        property color settingsGlow: ColorUtils.applyAlpha(m3colors.m3primary, 0.13)
        property color settingsGlowSoft: ColorUtils.applyAlpha(m3colors.m3tertiary, 0.08)
    }

    colors: QtObject {
        property color colSubtext: root.moreReadable || !m3colors.darkmode ? m3colors.m3onSurfaceVariant : ColorUtils.mix(m3colors.m3onSurfaceVariant, m3colors.m3outline, 0.7)
        // Layer 0
        property color colLayer0Base: ColorUtils.mix(m3colors.m3background, m3colors.m3primary, Config.options.appearance.extraBackgroundTint ? 0.99 : 1)
        property color colLayer0: root.glass.panel
        property color colOnLayer0: m3colors.m3onBackground
        property color colLayer0Hover: root.glass.panelStrong
        property color colLayer0Active: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHigh, m3colors.m3onSurface, 0.86), Math.min(1, root.glassBaseOpacity + 0.12))
        property color colLayer0Border: root.glass.borderAccent
        // Layer 1
        property color colLayer1Base: m3colors.m3surfaceContainerLow
        property color colLayer1: root.glass.card
        property color colOnLayer1: m3colors.m3onSurfaceVariant;
        property color colOnLayer1Inactive: ColorUtils.mix(colOnLayer1, colLayer1Base, 0.55);
        property color colLayer1Hover: root.glass.controlHover
        property color colLayer1Active: root.glass.controlActive
        // Layer 2
        property color colLayer2Base: m3colors.m3surfaceContainer
        property color colLayer2: root.glass.control
        property color colLayer2Hover: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainer, m3colors.m3onSurface, 0.91), Math.min(1, root.glassBaseOpacity + 0.02))
        property color colLayer2Active: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainer, m3colors.m3onSurface, 0.84), Math.min(1, root.glassBaseOpacity + 0.08))
        property color colLayer2Disabled: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainer, m3colors.m3background, 0.65), Math.max(0.3, root.glassBaseOpacity - 0.12, root.glassFloor))
        property color colOnLayer2: m3colors.m3onSurface;
        property color colOnLayer2Disabled: ColorUtils.mix(colOnLayer2, m3colors.m3background, 0.4);
        // Layer 3
        property color colLayer3Base: m3colors.m3surfaceContainerHigh
        property color colLayer3: root.glass.panelStrong
        property color colLayer3Hover: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHigh, m3colors.m3onSurface, 0.90), Math.min(1, root.glassBaseOpacity + 0.1))
        property color colLayer3Active: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHigh, m3colors.m3onSurface, 0.83), Math.min(1, root.glassBaseOpacity + 0.14))
        property color colOnLayer3: m3colors.m3onSurface;
        // Layer 4
        property color colLayer4Base: m3colors.m3surfaceContainerHighest
        property color colLayer4: ColorUtils.applyAlpha(m3colors.m3surfaceContainerHighest, Math.min(1, root.glassBaseOpacity + 0.02))
        property color colLayer4Hover: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHighest, m3colors.m3onSurface, 0.90), Math.min(1, root.glassBaseOpacity + 0.08))
        property color colLayer4Active: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHighest, m3colors.m3onSurface, 0.83), Math.min(1, root.glassBaseOpacity + 0.12))
        property color colOnLayer4: m3colors.m3onSurface;
        // Primary
        property color colPrimary: m3colors.m3primary
        property color colOnPrimary: m3colors.m3onPrimary
        property color colPrimaryHover: ColorUtils.mix(colors.colPrimary, colLayer1Hover, 0.87)
        property color colPrimaryActive: ColorUtils.mix(colors.colPrimary, colLayer1Active, 0.7)
        property color colPrimaryContainer: ColorUtils.applyAlpha(m3colors.m3primaryContainer, root.glass.accentOpacity)
        property color colPrimaryContainerHover: ColorUtils.mix(colors.colPrimaryContainer, colors.colOnPrimaryContainer, 0.9)
        property color colPrimaryContainerActive: ColorUtils.mix(colors.colPrimaryContainer, colors.colOnPrimaryContainer, 0.8)
        property color colOnPrimaryContainer: m3colors.m3onPrimaryContainer
        // Secondary
        property color colSecondary: m3colors.m3secondary
        property color colSecondaryHover: ColorUtils.mix(m3colors.m3secondary, colLayer1Hover, 0.85)
        property color colSecondaryActive: ColorUtils.mix(m3colors.m3secondary, colLayer1Active, 0.4)
        property color colOnSecondary: m3colors.m3onSecondary
        property color colSecondaryContainer: ColorUtils.applyAlpha(m3colors.m3secondaryContainer, root.glass.accentOpacity)
        property color colSecondaryContainerHover: ColorUtils.mix(colSecondaryContainer, m3colors.m3onSecondaryContainer, 0.90)
        property color colSecondaryContainerActive: ColorUtils.mix(colSecondaryContainer, m3colors.m3onSecondaryContainer, 0.54)
        property color colOnSecondaryContainer: m3colors.m3onSecondaryContainer
        // Tertiary
        property color colTertiary: m3colors.m3tertiary
        property color colTertiaryHover: ColorUtils.mix(m3colors.m3tertiary, colLayer1Hover, 0.85)
        property color colTertiaryActive: ColorUtils.mix(m3colors.m3tertiary, colLayer1Active, 0.4)
        property color colTertiaryContainer: ColorUtils.applyAlpha(m3colors.m3tertiaryContainer, root.glass.accentOpacity)
        property color colTertiaryContainerHover: ColorUtils.mix(colTertiaryContainer, m3colors.m3onTertiaryContainer, 0.90)
        property color colTertiaryContainerActive: ColorUtils.mix(colTertiaryContainer, colLayer1Active, 0.54)
        property color colOnTertiary: m3colors.m3onTertiary
        property color colOnTertiaryContainer: m3colors.m3onTertiaryContainer
        // Surface
        property color colBackgroundSurfaceContainer: root.glass.panel
        property color colSurfaceContainerLow: root.glass.card
        property color colSurfaceContainer: root.glass.control
        property color colSurfaceContainerHigh: root.glass.panelStrong
        property color colSurfaceContainerHighest: ColorUtils.applyAlpha(m3colors.m3surfaceContainerHighest, Math.min(1, root.glassBaseOpacity + 0.06))
        property color colSurfaceContainerHighestHover: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHighest, m3colors.m3onSurface, 0.90), Math.min(1, root.glassBaseOpacity + 0.10))
        property color colSurfaceContainerHighestActive: ColorUtils.applyAlpha(ColorUtils.mix(m3colors.m3surfaceContainerHighest, m3colors.m3onSurface, 0.80), Math.min(1, root.glassBaseOpacity + 0.14))
        property color colOnSurface: m3colors.m3onSurface
        property color colOnSurfaceVariant: m3colors.m3onSurfaceVariant
        // Misc
        property color colTooltip: root.glass.tooltip
        property color colOnTooltip: m3colors.m3onSurface
        property color colScrim: root.glass.scrim
        property color colShadow: root.glass.shadow
        property color colOutline: m3colors.m3outline
        property color colOutlineVariant: m3colors.m3outlineVariant
        property color colError: m3colors.m3error
        property color colErrorHover: ColorUtils.mix(m3colors.m3error, colLayer1Hover, 0.85)
        property color colErrorActive: ColorUtils.mix(m3colors.m3error, colLayer1Active, 0.7)
        property color colOnError: m3colors.m3onError
        property color colErrorContainer: m3colors.m3errorContainer
        property color colErrorContainerHover: ColorUtils.mix(m3colors.m3errorContainer, m3colors.m3onErrorContainer, 0.90)
        property color colErrorContainerActive: ColorUtils.mix(m3colors.m3errorContainer, m3colors.m3onErrorContainer, 0.70)
        property color colOnErrorContainer: m3colors.m3onErrorContainer
    }

    rounding: QtObject {
        property int unsharpen: 2
        property int unsharpenmore: 6
        property int verysmall: 8
        property int small: 12
        property int normal: 17
        property int large: 23
        property int verylarge: 30
        property int full: 9999
        property int screenRounding: large
        property int windowRounding: 18
    }

    font: QtObject {
        property QtObject family: QtObject {
            property string main: Config.options.appearance.fonts.main
            property string numbers: Config.options.appearance.fonts.numbers
            property string title: Config.options.appearance.fonts.title
            property string iconMaterial: "Material Symbols Rounded"
            property string iconNerd: Config.options.appearance.fonts.iconNerd
            property string monospace: Config.options.appearance.fonts.monospace
            property string reading: Config.options.appearance.fonts.reading
            property string expressive: Config.options.appearance.fonts.expressive
        }
        property QtObject variableAxes: QtObject {
            property var main: ({
                "wght": 450,
                "wdth": 100,
            })
            property var numbers: ({
                "wght": 450,
            })
            property var title: ({ // Slightly bold weight for title
                "wght": 550, // Weight (Lowered to compensate for increased grade)
            })
        }
        property QtObject pixelSize: QtObject {
            property int smallest: Math.round(10 * root.textScale)
            property int smaller: Math.round(12 * root.textScale)
            property int smallie: Math.round(13 * root.textScale)
            property int small: Math.round(15 * root.textScale)
            property int normal: Math.round(16 * root.textScale)
            property int large: Math.round(17 * root.textScale)
            property int larger: Math.round(19 * root.textScale)
            property int huge: Math.round(22 * root.textScale)
            property int hugeass: Math.round(23 * root.textScale)
            property int title: huge
        }
    }

    animationCurves: QtObject {
        readonly property list<real> expressiveFastSpatial: [0.42, 1.67, 0.21, 0.90, 1, 1] // Default, 350ms
        readonly property list<real> expressiveDefaultSpatial: [0.38, 1.21, 0.22, 1.00, 1, 1] // Default, 500ms
        readonly property list<real> expressiveSlowSpatial: [0.39, 1.29, 0.35, 0.98, 1, 1] // Default, 650ms
        readonly property list<real> expressiveEffects: [0.34, 0.80, 0.34, 1.00, 1, 1] // Default, 200ms
        readonly property list<real> emphasized: [0.05, 0, 2 / 15, 0.06, 1 / 6, 0.4, 5 / 24, 0.82, 0.25, 1, 1, 1]
        readonly property list<real> emphasizedFirstHalf: [0.05, 0, 2 / 15, 0.06, 1 / 6, 0.4, 5 / 24, 0.82]
        readonly property list<real> emphasizedLastHalf: [5 / 24, 0.82, 0.25, 1, 1, 1]
        readonly property list<real> emphasizedAccel: [0.3, 0, 0.8, 0.15, 1, 1]
        readonly property list<real> emphasizedDecel: [0.05, 0.7, 0.1, 1, 1, 1]
        readonly property list<real> standard: [0.2, 0, 0, 1, 1, 1]
        readonly property list<real> standardAccel: [0.3, 0, 1, 1, 1, 1]
        readonly property list<real> standardDecel: [0, 0, 0, 1, 1, 1]
        readonly property real expressiveFastSpatialDuration: 350 * root.motion
        readonly property real expressiveDefaultSpatialDuration: 500 * root.motion
        readonly property real expressiveSlowSpatialDuration: 650 * root.motion
        readonly property real expressiveEffectsDuration: 200 * root.motion
    }

    animation: QtObject {
        property QtObject elementMove: QtObject {
            property int duration: animationCurves.expressiveDefaultSpatialDuration
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveDefaultSpatial
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMove.duration
                    easing.type: root.animation.elementMove.type
                    easing.bezierCurve: root.animation.elementMove.bezierCurve
                }
            }
        }

        property QtObject elementMoveSmall: QtObject {
            property int duration: animationCurves.expressiveFastSpatialDuration
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveFastSpatial
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMoveSmall.duration
                    easing.type: root.animation.elementMoveSmall.type
                    easing.bezierCurve: root.animation.elementMoveSmall.bezierCurve
                }
            }
        }

        property QtObject elementMoveEnter: QtObject {
            property int duration: 400 * root.motion
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasizedDecel
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementMoveEnter.duration
                    easing.type: root.animation.elementMoveEnter.type
                    easing.bezierCurve: root.animation.elementMoveEnter.bezierCurve
                }
            }
        }

        property QtObject elementMoveExit: QtObject {
            property int duration: 200 * root.motion
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasizedAccel
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementMoveExit.duration
                    easing.type: root.animation.elementMoveExit.type
                    easing.bezierCurve: root.animation.elementMoveExit.bezierCurve
                }
            }
        }

        property QtObject elementMoveFast: QtObject {
            property int duration: animationCurves.expressiveEffectsDuration
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveEffects
            property int velocity: 850
            property Component colorAnimation: Component { ColorAnimation {
                duration: root.animation.elementMoveFast.duration
                easing.type: root.animation.elementMoveFast.type
                easing.bezierCurve: root.animation.elementMoveFast.bezierCurve
            }}
            property Component numberAnimation: Component { NumberAnimation {
                alwaysRunToEnd: true
                duration: root.animation.elementMoveFast.duration
                easing.type: root.animation.elementMoveFast.type
                easing.bezierCurve: root.animation.elementMoveFast.bezierCurve
            }}
        }

        property QtObject elementResize: QtObject {
            property int duration: 300 * root.motion
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasized
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementResize.duration
                    easing.type: root.animation.elementResize.type
                    easing.bezierCurve: root.animation.elementResize.bezierCurve
                }
            }
        }

        property QtObject clickBounce: QtObject {
            property int duration: 400 * root.motion
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveDefaultSpatial
            property int velocity: 850
            property Component numberAnimation: Component { NumberAnimation {
                alwaysRunToEnd: true
                duration: root.animation.clickBounce.duration
                easing.type: root.animation.clickBounce.type
                easing.bezierCurve: root.animation.clickBounce.bezierCurve
            }}
        }
        
        property QtObject scroll: QtObject {
            property int duration: 200 * root.motion
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: root.animationCurves.standardDecel
        }

        property QtObject menuDecel: QtObject {
            property int duration: 350 * root.motion
            property int type: Easing.OutExpo
        }
    }

    sizes: QtObject {
        property real baseBarHeight: 40
        property real barHeight: Config.options.bar.cornerStyle === 1 ? 
            (baseBarHeight + root.sizes.hyprlandGapsOut * 2) : baseBarHeight
        property real barCenterSideModuleWidth: Config.options?.bar.verbose ? 360 : 140
        property real barCenterSideModuleWidthShortened: 280
        property real barCenterSideModuleWidthHellaShortened: 190
        property real barShortenScreenWidthThreshold: 1200 // Shorten if screen width is at most this value
        property real barHellaShortenScreenWidthThreshold: 1000 // Shorten even more...
        property real elevationMargin: 10
        property real fabShadowRadius: 5
        property real fabHoveredShadowRadius: 7
        property real hyprlandGapsOut: 5
        property real mediaControlsWidth: 440
        property real mediaControlsHeight: 160
        property real notificationPopupWidth: 410
        property real osdWidth: 180
        property real searchWidthCollapsed: 210
        property real searchWidth: 360
        property real sidebarWidth: 460
        property real sidebarWidthExtended: 750
        property real baseVerticalBarWidth: 46
        property real verticalBarWidth: Config.options.bar.cornerStyle === 1 ? 
            (baseVerticalBarWidth + root.sizes.hyprlandGapsOut * 2) : baseVerticalBarWidth
        property real wallpaperSelectorWidth: 1200
        property real wallpaperSelectorHeight: 690
        property real wallpaperSelectorItemMargins: 8
        property real wallpaperSelectorItemPadding: 6
    }

    syntaxHighlightingTheme: root.m3colors.darkmode ? "Monokai" : "ayu Light"
}
