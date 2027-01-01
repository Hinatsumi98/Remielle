pragma ComponentBehavior: Bound
import qs.modules.common
import qs.services
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    spacing: 8

    Component.onCompleted: CalendarEvents.active = true

    Repeater {
        model: CalendarEvents.sources
        delegate: RowLayout {
            id: row
            required property string modelData
            readonly property var result: CalendarEvents.results[row.modelData] ?? null
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideMiddle
                color: Appearance.colors.colOnLayer1
                text: CalendarEvents.sourceName(row.modelData)
            }
            StyledText {
                color: row.result?.error ? Appearance.m3colors.m3error : Appearance.colors.colSubtext
                text: !row.result ? Translation.tr("Loading...") : row.result.error || Translation.tr("%1 events").arg(row.result.events.length)
            }
            RippleButtonWithIcon {
                materialIcon: "delete"
                mainText: Translation.tr("Remove")
                onClicked: CalendarEvents.remove(row.modelData)
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        MaterialTextField {
            id: linkField
            Layout.fillWidth: true
            echoMode: activeFocus ? TextInput.Normal : TextInput.Password
            placeholderText: Translation.tr("Calendar link (https or webcal, .ics)")
            onAccepted: addButton.clicked()
        }
        RippleButtonWithIcon {
            id: addButton
            materialIcon: "add"
            mainText: Translation.tr("Add")
            enabled: /^(https?|webcals?):\/\/\S+$/i.test(linkField.text.trim())
            onClicked: {
                if (!addButton.enabled) return;
                CalendarEvents.add(linkField.text);
                linkField.text = "";
            }
        }
        FilePickButton {
            filter: "*.ics"
            onPicked: path => CalendarEvents.add(path)
        }
    }
}
