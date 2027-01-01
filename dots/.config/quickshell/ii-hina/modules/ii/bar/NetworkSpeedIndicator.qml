import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    implicitWidth: 42
    implicitHeight: column.implicitHeight

    Column {
        id: column
        anchors.centerIn: parent
        width: parent.width
        Repeater {
            model: [`↓ ${NetworkSpeed.text(NetworkSpeed.down)}`, `↑ ${NetworkSpeed.text(NetworkSpeed.up)}`]
            delegate: StyledText {
                required property string modelData
                width: column.width
                horizontalAlignment: Text.AlignRight
                font.pixelSize: Appearance.font.pixelSize.smallest
                color: Appearance.colors.colOnLayer1
                text: modelData
            }
        }
    }
}
