pragma ComponentBehavior: Bound
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell

WindowDialog {
    id: root
    backgroundHeight: 600

    WindowDialogTitle {
        text: Translation.tr("Phones")
    }
    WindowDialogSeparator {}

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        StyledText {
            anchors.centerIn: parent
            width: parent.width
            visible: KdeConnect.devices.length === 0
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: Appearance.colors.colSubtext
            text: KdeConnect.running
                ? Translation.tr("No paired phone. Install KDE Connect on your phone, then pair it from Details.")
                : Translation.tr("KDE Connect isn't running. Open Details to start it.")
        }

        StyledListView {
            anchors.fill: parent
            clip: true
            spacing: 16
            animateAppearance: false
            model: ScriptModel {
                values: KdeConnect.devices
                objectProp: "id"
            }
            delegate: KdeConnectDevice {
                required property var modelData
                device: modelData
                width: ListView.view?.width ?? 0
            }
        }
    }

    WindowDialogSeparator {}
    WindowDialogButtonRow {
        DialogButton {
            buttonText: Translation.tr("Details")
            onClicked: {
                KdeConnect.openApp();
                GlobalStates.sidebarRightOpen = false;
            }
        }
        Item {
            Layout.fillWidth: true
        }
        DialogButton {
            buttonText: Translation.tr("Done")
            onClicked: root.dismiss()
        }
    }
}
