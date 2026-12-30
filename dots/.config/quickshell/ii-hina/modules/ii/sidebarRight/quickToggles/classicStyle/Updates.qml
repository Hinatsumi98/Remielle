import qs.modules.common
import qs.modules.common.widgets
import qs.services

QuickToggleButton {
    id: root
    toggled: Updates.installing || Updates.count > 0
    buttonIcon: (Updates.checking || Updates.installing) ? "sync" : (Updates.count > 0 ? "system_update" : "update")
    onClicked: Updates.checkAndUpdate(true)

    StyledToolTip {
        text: Updates.message !== "" ? Updates.message : Translation.tr("Updates")
    }
}
