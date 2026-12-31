import qs.modules.common.models.quickToggles
import QtQuick

AndroidQuickToggleButton {
    id: root

    toggleModel: KdeConnectToggle {}
    mainAction: () => root.openMenu()
}
