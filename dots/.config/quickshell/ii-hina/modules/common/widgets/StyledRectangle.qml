import QtQuick
import qs.modules.common as C

// This is to enable future fancy styles for rectangles. Some ideas:
// - normal rounded rect
// - osk.sh
// - 3d
// i hope i actually get to this and not shrimply forget
// aaaaa i realized for this to work i would have to make this for shapes in general not just rects
Rectangle {
    enum ContentLayer { Background, Pane, Group, Subgroup, Control }
    property var contentLayer: StyledRectangle.ContentLayer.Pane // To appropriately add effects like shadows/3d-ization

    color: switch(contentLayer) {
        case StyledRectangle.ContentLayer.Background: C.Appearance.glass.panel;
        case StyledRectangle.ContentLayer.Pane: C.Appearance.glass.card;
        case StyledRectangle.ContentLayer.Group: C.Appearance.glass.control;
        case StyledRectangle.ContentLayer.Subgroup: C.Appearance.glass.panelStrong;
        case StyledRectangle.ContentLayer.Control: C.Appearance.glass.controlHover;
        default: C.Appearance.glass.card;
    }
    border.width: C.Appearance.glass.borderWidth
    border.color: C.Appearance.glass.border

    GlassSheen {
        anchors.fill: parent
        radius: parent.radius
    }
}
