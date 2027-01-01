import qs.modules.common.models.quickToggles
import qs.modules.common.widgets
import QtQuick

QuickToggleButton {
    id: root
    readonly property QuickToggleModel model: ScreenFilterToggle {}
    toggled: root.model.toggled
    buttonIcon: root.model.icon
    altAction: root.model.altAction
    onClicked: root.model.mainAction()
    StyledToolTip {
        text: root.model.tooltipText
    }
}
