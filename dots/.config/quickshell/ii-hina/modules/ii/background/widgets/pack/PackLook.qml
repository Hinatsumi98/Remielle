pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack.lib

/**
 * How all widgets of the pack look, and how they behave when they're moved.
 */
ColumnLayout {
    id: root
    readonly property var pack: Config.options.background.pack
    spacing: 8

    StyledText {
        text: Translation.tr("Colors")
        color: Appearance.colors.colSubtext
    }
    ConfigSelectionArray {
        currentValue: root.pack.colors
        onSelected: value => root.pack.colors = value
        options: Object.keys(WidgetColorScheme.schemeNames).map(id => ({ value: id, displayName: WidgetColorScheme.schemeNames[id] }))
    }
    StyledText {
        Layout.topMargin: 8
        text: Translation.tr("Background: %1%").arg(root.pack.opacity)
        color: Appearance.colors.colSubtext
    }
    StyledSlider {
        configuration: StyledSlider.Configuration.S
        from: 20
        to: 100
        stepSize: 5
        value: root.pack.opacity
        usePercentTooltip: false
        onMoved: root.pack.opacity = Math.round(value)
    }
    ConfigSwitch {
        Layout.topMargin: 8
        buttonIcon: "ev_shadow"
        text: Translation.tr("Shadows")
        checked: root.pack.shadows
        onCheckedChanged: root.pack.shadows = checked
    }
    ConfigSwitch {
        buttonIcon: "grid_on"
        text: Translation.tr("Line them up on a grid")
        checked: Config.options.background.widgetsSnap
        onCheckedChanged: Config.options.background.widgetsSnap = checked
    }
    ConfigSwitch {
        buttonIcon: "lock"
        text: Translation.tr("Only move them while arranging")
        checked: Config.options.background.widgetsLocked
        onCheckedChanged: Config.options.background.widgetsLocked = checked
    }
    ConfigSwitch {
        buttonIcon: "right_click"
        text: Translation.tr("Right-click the desktop to arrange")
        checked: Config.options.background.editOnRightClick
        onCheckedChanged: Config.options.background.editOnRightClick = checked
    }
}
