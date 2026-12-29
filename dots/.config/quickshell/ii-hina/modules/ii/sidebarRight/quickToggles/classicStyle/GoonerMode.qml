import qs.modules.common
import qs.modules.common.widgets
import qs.services

QuickToggleButton {
    id: root
    toggled: GoonerMode.active
    buttonIcon: "seat_read"
    onClicked: GoonerMode.toggle()

    StyledToolTip {
        text: Translation.tr("Gooner mode: Do Not Disturb and mute all sound")
    }
}
