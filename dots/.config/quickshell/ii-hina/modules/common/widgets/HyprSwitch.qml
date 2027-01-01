import qs.services
import QtQuick

/**
 * A switch for a Hyprland option, see HyprlandConfig.choose().
 */
ConfigSwitch {
    id: root
    required property string key
    property var on: true
    property var off: false
    readonly property var current: HyprlandConfig.values[root.key]
    enabled: root.current !== undefined
    checked: false
    onCurrentChanged: root.checked = root.current === root.on
    Component.onCompleted: root.checked = root.current === root.on
    onClicked: HyprlandConfig.choose(root.key, root.checked ? root.on : root.off)
}
