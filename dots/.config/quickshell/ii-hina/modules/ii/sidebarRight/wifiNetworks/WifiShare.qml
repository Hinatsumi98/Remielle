import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

/**
 * A QR code that lets a phone join the current network.
 */
Item {
    id: root
    property var result: null

    Process {
        running: true
        command: ["bash", Quickshell.shellPath("scripts/network/wifi-qr.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.result = JSON.parse(text);
                } catch (error) {
                    root.result = { error: Translation.tr("Couldn't make the code") };
                }
            }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 14

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            visible: !!root.result?.qr
            implicitWidth: 250
            implicitHeight: 250
            radius: Appearance.rounding.normal
            color: "#ffffff" // Cameras need the contrast
            Image {
                anchors.fill: parent
                anchors.margins: 10
                smooth: false
                cache: false
                fillMode: Image.PreserveAspectFit
                source: root.result?.qr ? `data:image/png;base64,${root.result.qr}` : ""
            }
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            color: Appearance.colors.colOnSurface
            text: !root.result ? Translation.tr("Loading...") : root.result.error ?? root.result.ssid
        }
        StyledText {
            Layout.fillWidth: true
            visible: !!root.result?.qr
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
            text: Translation.tr("Scan to join. The code contains the password.")
        }
    }
}
