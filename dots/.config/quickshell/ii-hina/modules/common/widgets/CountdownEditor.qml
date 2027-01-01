pragma ComponentBehavior: Bound
import qs.modules.common
import qs.services
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    spacing: 8

    function add() {
        if (!Countdowns.add(nameField.text, dateField.text, yearly.checked)) return;
        nameField.text = "";
        dateField.text = "";
    }

    Repeater {
        model: Config.options.countdowns.items
        delegate: RowLayout {
            id: row
            required property var modelData
            required property int index
            readonly property int days: Countdowns.daysUntil(row.modelData)
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                color: Appearance.colors.colOnLayer1
                text: row.modelData.name
            }
            StyledText {
                color: Appearance.colors.colSubtext
                text: [row.modelData.date, row.modelData.yearly ? Translation.tr("every year") : "",
                    row.days < 0 ? Translation.tr("over") : Countdowns.label(row.days)].filter(Boolean).join(" • ")
            }
            RippleButtonWithIcon {
                materialIcon: "delete"
                mainText: Translation.tr("Remove")
                onClicked: Countdowns.remove(row.index)
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        MaterialTextField {
            id: nameField
            Layout.fillWidth: true
            placeholderText: Translation.tr("Name, like Birthday")
            onAccepted: root.add()
        }
        MaterialTextField {
            id: dateField
            Layout.preferredWidth: 190
            placeholderText: Translation.tr("Date, like 2027-08-21")
            onAccepted: root.add()
        }
    }
    RowLayout {
        Layout.fillWidth: true
        ConfigSwitch {
            id: yearly
            buttonIcon: "event_repeat"
            text: Translation.tr("Repeat every year")
        }
        RippleButtonWithIcon {
            materialIcon: "add"
            mainText: Translation.tr("Add")
            enabled: nameField.text.trim().length > 0 && Countdowns.parse(dateField.text) !== null
            onClicked: root.add()
        }
    }
}
