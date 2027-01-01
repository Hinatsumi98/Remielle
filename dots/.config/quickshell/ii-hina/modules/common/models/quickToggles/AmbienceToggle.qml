import QtQuick
import qs.services
import qs.modules.common

QuickToggleModel {
    readonly property var options: Config.options.background.ambience
    readonly property var styles: ["sakura", "leaves", "snow", "bubbles", "fireflies"]
    name: Translation.tr("Petals")
    statusText: toggled ? ({
        sakura: Translation.tr("Sakura"), leaves: Translation.tr("Leaves"), snow: Translation.tr("Snow"),
        bubbles: Translation.tr("Bubbles"), fireflies: Translation.tr("Fireflies")
    })[options.style] ?? "" : ""
    icon: "local_florist"
    toggled: options.enable
    mainAction: () => options.enable = !options.enable
    altAction: () => {
        if (options.enable) options.style = styles[(styles.indexOf(options.style) + 1) % styles.length];
        options.enable = true;
    }
    tooltipText: Translation.tr("Petals, snow and more on the desktop | Right-click for the next style")
}
