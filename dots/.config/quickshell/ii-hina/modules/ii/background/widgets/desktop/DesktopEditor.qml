pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.modules.common
import qs.modules.common.widgets

/**
 * A small box to type in, since the desktop itself never takes the keyboard.
 */
LazyLoader {
    id: root
    property string title
    property string text
    property bool multiline: false
    signal saved(text: string)

    function open(text) {
        root.text = text;
        root.active = true;
    }

    PanelWindow {
        id: panel
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "quickshell:desktopEditor"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        function finish(keep) {
            const text = editor.text;
            root.active = false;
            if (keep) root.saved(text);
        }

        MouseArea { // Clicking away keeps what was typed
            anchors.fill: parent
            onClicked: panel.finish(true)
        }
        Rectangle {
            anchors.centerIn: parent
            width: 420
            height: column.implicitHeight + 32
            radius: Appearance.rounding.large
            color: Appearance.glass.panelStrong
            border.width: 1
            border.color: Appearance.glass.borderAccent
            MouseArea {
                anchors.fill: parent
            }
            ColumnLayout {
                id: column
                anchors {
                    left: parent.left
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    margins: 16
                }
                spacing: 10
                StyledText {
                    font.pixelSize: Appearance.font.pixelSize.large
                    color: Appearance.colors.colOnLayer0
                    text: root.title
                }
                StyledFlickable {
                    id: flick
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.multiline ? 220 : 46
                    contentHeight: editor.implicitHeight
                    clip: true
                    MaterialTextArea {
                        id: editor
                        width: flick.width
                        height: Math.max(implicitHeight, flick.height)
                        focus: true
                        text: root.text
                        Component.onCompleted: {
                            editor.forceActiveFocus();
                            editor.cursorPosition = editor.length;
                        }
                        Keys.onPressed: event => {
                            const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
                            if (event.key === Qt.Key_Escape) panel.finish(false);
                            else if (enter && (!root.multiline || (event.modifiers & Qt.ControlModifier))) panel.finish(true);
                            else return;
                            event.accepted = true;
                        }
                    }
                }
                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    DialogButton {
                        buttonText: Translation.tr("Cancel")
                        onClicked: panel.finish(false)
                    }
                    DialogButton {
                        buttonText: Translation.tr("Save")
                        onClicked: panel.finish(true)
                    }
                }
            }
        }
    }
}
