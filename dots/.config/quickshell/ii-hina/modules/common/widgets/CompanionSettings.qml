pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.functions
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * What the companion talks about, custom lines, and pictures for each mood.
 */
ColumnLayout {
    id: root
    readonly property var options: Config.options.background.widgets.companion
    spacing: 10

    ConfigRow {
        uniform: true
        ConfigSwitch {
            buttonIcon: "waving_hand"
            text: Translation.tr("Greetings")
            checked: root.options.greet
            onCheckedChanged: root.options.greet = checked
        }
        ConfigSwitch {
            buttonIcon: "event_note"
            text: Translation.tr("Events")
            checked: root.options.events
            onCheckedChanged: root.options.events = checked
        }
        ConfigSwitch {
            buttonIcon: "download_done"
            text: Translation.tr("Downloads")
            checked: root.options.downloads
            onCheckedChanged: root.options.downloads = checked
        }
    }
    MaterialTextArea {
        Layout.fillWidth: true
        placeholderText: Translation.tr("Lines to say when clicked, one per line (empty for the clock's quote)")
        text: root.options.lines.join("\n")
        onEditingFinished: root.options.lines = text.split("\n").map(line => line.trim()).filter(Boolean)
    }
    Repeater {
        model: [
            { key: "imageHappy", name: Translation.tr("Picture while music plays") },
            { key: "imageSleepy", name: Translation.tr("Picture at night") },
            { key: "imageWorried", name: Translation.tr("Picture with low battery") }
        ]
        delegate: RowLayout {
            id: row
            required property var modelData
            readonly property string path: root.options[row.modelData.key]
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideMiddle
                color: Appearance.colors.colSubtext
                text: `${row.modelData.name}: ${row.path ? FileUtils.fileNameForPath(row.path) : Translation.tr("same as always")}`
            }
            RippleButtonWithIcon {
                visible: row.path !== ""
                materialIcon: "close"
                mainText: Translation.tr("Remove")
                onClicked: root.options[row.modelData.key] = ""
            }
            FilePickButton {
                mainText: Translation.tr("Choose image")
                filter: "*.png *.webp *.jpg *.jpeg"
                onPicked: path => root.options[row.modelData.key] = path
            }
        }
    }
}
