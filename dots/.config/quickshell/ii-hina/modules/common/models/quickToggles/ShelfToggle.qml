import QtQuick
import qs
import qs.services
import qs.modules.common
import Quickshell

QuickToggleModel {
    name: Translation.tr("File shelf")
    hasStatusText: false
    icon: "shelves"
    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        Quickshell.execDetached(["qs", "-p", Quickshell.shellPath(""), "ipc", "call", "shelf", "toggle"]);
    }
    tooltipText: Translation.tr("Put files aside to drag somewhere else")
}
