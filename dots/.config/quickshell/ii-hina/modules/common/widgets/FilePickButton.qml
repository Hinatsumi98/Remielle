import qs.modules.common
import qs.services
import QtQuick
import Quickshell.Io

/**
 * Opens a file picker and returns the chosen path.
 */
RippleButtonWithIcon {
    id: root
    property string filter: "*"
    signal picked(path: string)

    materialIcon: "folder_open"
    mainText: Translation.tr("Choose file")
    enabled: !picker.running
    onClicked: picker.running = true

    Process {
        id: picker
        command: ["bash", "-c", 'kdialog --getopenfilename "$HOME" "$1"', "bash", root.filter]
        stdout: StdioCollector {
            onStreamFinished: {
                const path = text.replace(/\n$/, "");
                if (path.length > 0) root.picked(path);
            }
        }
    }
}
