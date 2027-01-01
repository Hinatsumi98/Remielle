pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.pack.lib
import "lib/options.js" as Options

/**
 * Everything one widget of the pack can change, made from defaults.js and options.js.
 */
ColumnLayout {
    id: root
    required property string widgetId
    readonly property var info: PackCatalog.byId[PackConfig.kind(root.widgetId)] ?? null
    readonly property string name: root.info?.options ?? root.info?.id ?? ""
    readonly property var names: {
        const all = PackConfig.defaults(root.name), names = [];
        for (const key in all) {
            if (root.info?.unused?.includes(key)) continue;
            const value = all[key];
            if (value !== null && typeof value === "object" && !Array.isArray(value)) names.push(...Object.keys(value).map(inner => `${key}.${inner}`));
            else names.push(key);
        }
        return names.filter(name => Options.values[name] !== undefined);
    }
    signal aboutToChange // Before every change, so that it can be undone
    spacing: 4

    function read(option) {
        return option.split(".").reduce((value, part) => value?.[part], PackConfig.widgets[root.name]);
    }
    function write(option, value) {
        if (root.read(option) === value) return;
        root.aboutToChange();
        PackConfig.set(root.name, option, value);
    }

    Repeater {
        model: root.names
        delegate: Loader {
            id: row
            required property string modelData
            readonly property var info: Options.values[row.modelData]
            readonly property var value: root.read(row.modelData)
            Layout.fillWidth: true
            sourceComponent: row.info.choices ? choice : row.info.image ? picture : row.info.text ? line : typeof row.value === "boolean" ? toggle : number

            Component {
                id: toggle
                ConfigSwitch {
                    text: Translation.tr(row.info.label)
                    checked: row.value === true
                    onCheckedChanged: root.write(row.modelData, checked)
                }
            }
            Component {
                id: number
                RowLayout {
                    spacing: 10
                    StyledText {
                        Layout.leftMargin: 12
                        Layout.preferredWidth: 150
                        text: Translation.tr(row.info.label)
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer1
                        wrapMode: Text.WordWrap
                    }
                    StyledSlider {
                        Layout.fillWidth: true
                        configuration: StyledSlider.Configuration.XS
                        from: row.info.from
                        to: row.info.to
                        stepSize: row.info.step
                        snapMode: StyledSlider.SnapAlways
                        stopIndicatorValues: []
                        value: row.value ?? row.info.from
                        tooltipContent: row.info.step < 1 ? value.toFixed(2) : Math.round(value)
                        onPressedChanged: if (!pressed) root.write(row.modelData, row.info.step < 1 ? Math.round(value * 100) / 100 : Math.round(value))
                    }
                }
            }
            Component {
                id: choice
                RowLayout {
                    spacing: 10
                    StyledText {
                        Layout.leftMargin: 12
                        Layout.preferredWidth: 150
                        text: Translation.tr(row.info.label)
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer1
                        wrapMode: Text.WordWrap
                    }
                    StyledComboBox {
                        Layout.fillWidth: true
                        textRole: "label"
                        model: row.info.choices.map(([value, label]) => ({ value: value, label: Translation.tr(label) }))
                        currentIndex: Math.max(0, row.info.choices.findIndex(([value]) => value === row.value))
                        onActivated: index => root.write(row.modelData, row.info.choices[index][0])
                    }
                }
            }
            Component {
                id: line
                MaterialTextField {
                    placeholderText: Translation.tr(row.info.label)
                    text: String(row.value ?? "")
                    onEditingFinished: root.write(row.modelData, text)
                }
            }
            Component {
                id: picture
                RowLayout {
                    spacing: 6
                    FilePickButton {
                        Layout.fillWidth: true
                        filter: "*.png *.jpg *.jpeg *.webp *.gif *.avif"
                        mainText: Translation.tr("Choose a picture")
                        onPicked: path => {
                            root.aboutToChange();
                            PackConfig.updateWidgetImagePath(root.widgetId, path);
                        }
                    }
                    RippleButtonWithIcon {
                        materialIcon: "close"
                        mainText: Translation.tr("None")
                        onClicked: {
                            root.aboutToChange();
                            PackConfig.updateWidgetImagePath(root.widgetId, "");
                        }
                    }
                }
            }
        }
    }
    StyledText {
        visible: PackCatalog.forecast.includes(root.info?.id ?? "")
        Layout.fillWidth: true
        Layout.leftMargin: 12
        wrapMode: Text.WordWrap
        text: Translation.tr("While this is on, the forecast for your city comes from Open-Meteo.")
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
    }
    StyledText {
        visible: ["wellbeing_screen_ring", "wellbeing_limits", "wellbeing_day"].includes(root.info?.id ?? "") && !Config.options.screenTime.enable
        Layout.fillWidth: true
        Layout.leftMargin: 12
        wrapMode: Text.WordWrap
        text: Translation.tr("Turn on \"Count time per app\" in Settings → Interface to see your screen time here.")
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
    }
    StyledText {
        visible: PackCatalog.phone.includes(root.info?.id ?? "")
        Layout.fillWidth: true
        Layout.leftMargin: 12
        wrapMode: Text.WordWrap
        text: Translation.tr("Needs KDE Connect and a paired phone. Showing the phone's screen also needs scrcpy, adb and USB debugging.")
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
    }
    StyledText {
        visible: root.names.length === 0
        Layout.fillWidth: true
        Layout.leftMargin: 12
        text: Translation.tr("This one has nothing to change.")
        color: Appearance.colors.colSubtext
    }
}
