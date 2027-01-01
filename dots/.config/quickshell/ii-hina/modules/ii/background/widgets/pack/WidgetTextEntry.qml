import QtQuick
import qs.services
import qs.modules.ii.background.widgets.desktop

/**
 * Types into a widget's field through a small box, since the desktop itself never takes the keyboard.
 */
Item {
    id: root
    required property Item field
    property string title: root.field?.placeholderText || Translation.tr("Type here")
    readonly property bool holding: editor.active
    visible: false

    function begin() {
        editor.open(root.field.text);
    }
    function end() {
        editor.active = false;
    }

    DesktopEditor {
        id: editor
        title: root.title
        onSaved: text => {
            root.field.text = text;
            if (root.field.textEdited) root.field.textEdited();
            if (root.field.accepted) root.field.accepted();
        }
    }
}
