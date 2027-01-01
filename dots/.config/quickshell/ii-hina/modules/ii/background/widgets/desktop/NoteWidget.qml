import QtQuick
import qs.services
import qs.modules.common
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "note"
    implicitWidth: 260
    implicitHeight: Math.max(120, title.implicitHeight + label.implicitHeight + 46)

    WidgetText {
        id: title
        font.pixelSize: Appearance.font.pixelSize.large
        text: Translation.tr("Note")
    }
    WidgetIconButton {
        anchors {
            right: parent.right
            verticalCenter: title.verticalCenter
        }
        symbol: "edit"
        hint: Translation.tr("Edit")
        onClicked: editor.open(root.configEntry.text)
    }
    WidgetText {
        id: label
        anchors {
            top: title.bottom
            left: parent.left
            right: parent.right
            topMargin: 10
        }
        maximumLineCount: 18
        wrapMode: Text.Wrap
        color: root.configEntry.text === "" ? Appearance.colors.colSubtext : Appearance.colors.colOnLayer0
        text: root.configEntry.text || Translation.tr("Click the pencil to write something")
    }
    DesktopEditor {
        id: editor
        title: Translation.tr("Note")
        multiline: true
        onSaved: text => root.configEntry.text = text
    }
}
