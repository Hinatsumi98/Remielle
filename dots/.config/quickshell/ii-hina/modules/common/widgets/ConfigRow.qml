import QtQuick
import QtQuick.Layouts

RowLayout {
    property bool uniform: false
    Layout.fillWidth: true
    spacing: 10
    uniformCellSizes: uniform
}
