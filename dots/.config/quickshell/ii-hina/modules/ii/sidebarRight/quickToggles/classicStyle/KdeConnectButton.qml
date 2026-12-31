import qs.modules.common.widgets
import qs.modules.common.models.quickToggles
import QtQuick

QuickToggleButton {
    id: root
    signal openMenu()
    readonly property KdeConnectToggle model: KdeConnectToggle {}

    toggled: root.model.toggled
    buttonIcon: root.model.icon
    onClicked: root.openMenu()
    altAction: () => root.openMenu()

    StyledToolTip {
        text: `${root.model.name}: ${root.model.statusText}`
    }
}
