import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

QuickToggleModel {
    name: Translation.tr("Gooner mode")
    statusText: toggled ? Translation.tr("On") : Translation.tr("Off")
    toggled: GoonerMode.active
    icon: "seat_read"

    mainAction: () => {
        GoonerMode.toggle();
    }

    tooltipText: Translation.tr("Gooner mode: Do Not Disturb and mute all sound")
}
