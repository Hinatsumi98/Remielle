pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    id: root
    configEntryName: "batteries"
    readonly property var devices: UPower.devices.values.filter(device => device.ready && device.percentage > 0 && device.type !== UPowerDeviceType.LinePower)
    implicitWidth: 270
    implicitHeight: column.implicitHeight + 32

    function icon(type) {
        return {
            [UPowerDeviceType.Battery]: "laptop_windows", [UPowerDeviceType.Mouse]: "mouse", [UPowerDeviceType.Keyboard]: "keyboard",
            [UPowerDeviceType.Phone]: "smartphone", [UPowerDeviceType.Tablet]: "tablet", [UPowerDeviceType.GamingInput]: "stadia_controller",
            [UPowerDeviceType.Headset]: "headset_mic", [UPowerDeviceType.Headphones]: "headphones", [UPowerDeviceType.Speakers]: "speaker",
            [UPowerDeviceType.Pen]: "stylus", [UPowerDeviceType.Touchpad]: "trackpad_input"
        }[type] ?? "battery_horiz_075";
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: 12
        Repeater {
            model: root.devices
            delegate: RowLayout {
                id: row
                required property var modelData
                readonly property bool charging: row.modelData.state === UPowerDeviceState.Charging
                Layout.fillWidth: true
                spacing: 10
                MaterialSymbol {
                    renderType: Text.QtRendering
                    text: root.icon(row.modelData.type)
                    iconSize: 24
                    color: Appearance.colors.colPrimary
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    RowLayout {
                        WidgetText {
                            Layout.fillWidth: true
                            text: row.modelData.isLaptopBattery ? Translation.tr("This PC") : row.modelData.model || Translation.tr("Device")
                        }
                        WidgetText {
                            color: Appearance.colors.colSubtext
                            text: `${row.charging ? "⚡ " : ""}${Math.round(row.modelData.percentage * 100)}%`
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 6
                        radius: 3
                        color: Appearance.colors.colSecondaryContainer
                        Rectangle {
                            width: parent.width * row.modelData.percentage
                            height: parent.height
                            radius: 3
                            color: row.modelData.percentage <= 0.15 && !row.charging ? Appearance.m3colors.m3error : Appearance.colors.colPrimary
                        }
                    }
                }
            }
        }
        WidgetText {
            Layout.fillWidth: true
            visible: root.devices.length === 0
            wrapMode: Text.Wrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("No devices with a battery are connected")
        }
    }
}
