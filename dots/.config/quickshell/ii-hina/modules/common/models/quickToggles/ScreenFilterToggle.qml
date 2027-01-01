import QtQuick
import qs.services
import qs.modules.common

QuickToggleModel {
    name: Translation.tr("Screen filter")
    statusText: toggled ? ScreenFilter.current.name : ""
    icon: ScreenFilter.current.icon
    toggled: ScreenFilter.active !== ""
    mainAction: () => ScreenFilter.toggle()
    altAction: () => ScreenFilter.cycle()
    tooltipText: Translation.tr("Color filter for the whole screen | Right-click for the next one")
}
