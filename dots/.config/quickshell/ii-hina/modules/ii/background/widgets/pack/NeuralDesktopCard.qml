import QtQuick
import qs.modules.common
import qs.modules.ii.background.widgets.pack.lib
import qs.modules.ii.background.widgets.pack

// Desktop actions leave the card itself available for dragging and respect
// the canvas' edit and lock modes. The base shields the Settings preview.
NeuralCardWidget {
    id: root

    readonly property bool canAct: actionsEnabled && !editModeActive && !lockLookHere
    readonly property bool animate: live && !PackHost.reducedMotion
    readonly property bool lifted: animate && neuralCard.hovered && !neuralCard.hoveredButton
    neuralCard.enabled: !editModeActive && !lockLookHere
}
