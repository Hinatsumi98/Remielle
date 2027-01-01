import QtQuick
import qs
import qs.services
import qs.modules.common
import Quickshell

QuickToggleModel {
    name: Translation.tr("Screenshots")
    hasStatusText: false
    icon: "photo_library"
    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "screenshots", "toggle"]);
    }
    tooltipText: Translation.tr("Recent saved screenshots")
}
