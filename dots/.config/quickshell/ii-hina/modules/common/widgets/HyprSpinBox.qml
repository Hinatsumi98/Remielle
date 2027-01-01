import qs.services
import QtQuick

/**
 * A number for a Hyprland option, see HyprlandConfig.choose(). "factor" is for options like 0.08, shown as 8.
 */
ConfigSpinBox {
    id: root
    required property string key
    property int factor: 1
    readonly property var current: HyprlandConfig.values[root.key]
    readonly property bool known: root.current !== undefined
    property bool syncing: true // Only the person's own changes are written
    enabled: root.known
    onCurrentChanged: root.sync()
    Component.onCompleted: root.sync()
    onValueChanged: {
        if (!root.syncing && root.known && root.value !== Math.round(root.current * root.factor)) HyprlandConfig.choose(root.key, root.value / root.factor);
    }

    function sync() {
        root.syncing = true;
        if (root.current !== undefined) root.value = Math.max(root.from, Math.min(root.to, Math.round(root.current * root.factor)));
        root.syncing = root.current === undefined;
    }
}
