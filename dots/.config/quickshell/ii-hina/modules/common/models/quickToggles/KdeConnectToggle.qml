import QtQuick
import qs.services

QuickToggleModel {
    name: Translation.tr("Phone")
    icon: KdeConnect.activeDevice ? "smartphone" : "phonelink_off"
    available: KdeConnect.installed
    toggled: KdeConnect.activeDevice !== null
    statusText: KdeConnect.activeDevice
        ? `${KdeConnect.batteryText(KdeConnect.activeDevice)} • ${KdeConnect.activeDevice.name}`
        : Translation.tr("Not connected")
    tooltipText: Translation.tr("KDE Connect: battery, notifications and file sending")
    hasMenu: true
    mainAction: () => {
        KdeConnect.refresh();
    }
}
