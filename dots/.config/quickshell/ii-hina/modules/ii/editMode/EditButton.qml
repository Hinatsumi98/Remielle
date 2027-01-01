import QtQuick
import qs.modules.common
import qs.modules.common.widgets

/** A round toolbar button with a tooltip. */
IconToolbarButton {
    id: root
    property string about: ""
    opacity: root.enabled ? 1 : 0.35
    StyledToolTip {
        text: root.about
    }
}
