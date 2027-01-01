pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "todo"
    readonly property var open: Todo.list.map((item, index) => ({ text: item.content, index: index, done: item.done })).filter(item => !item.done)
    implicitWidth: 280
    implicitHeight: column.implicitHeight + 32

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            WidgetText {
                Layout.fillWidth: true
                font.pixelSize: Appearance.font.pixelSize.large
                text: Translation.tr("To-do")
            }
            WidgetIconButton {
                symbol: "add"
                hint: Translation.tr("Add a task")
                onClicked: editor.open("")
            }
        }
        Repeater {
            model: root.open.slice(0, 6)
            delegate: RowLayout {
                id: row
                required property var modelData
                Layout.fillWidth: true
                spacing: 8
                WidgetIconButton {
                    implicitWidth: 26
                    implicitHeight: 26
                    symbol: "radio_button_unchecked"
                    hint: Translation.tr("Done")
                    onClicked: Todo.markDone(row.modelData.index)
                }
                WidgetText {
                    Layout.fillWidth: true
                    maximumLineCount: 2
                    wrapMode: Text.Wrap
                    text: row.modelData.text
                }
            }
        }
        WidgetText {
            Layout.fillWidth: true
            visible: text !== ""
            color: Appearance.colors.colSubtext
            text: root.open.length === 0 ? Translation.tr("Nothing left to do") : root.open.length > 6 ? Translation.tr("%1 more").arg(root.open.length - 6) : ""
        }
    }
    DesktopEditor {
        id: editor
        title: Translation.tr("Add a task")
        onSaved: text => {
            if (text.trim() !== "") Todo.addTask(text.trim());
        }
    }
}
