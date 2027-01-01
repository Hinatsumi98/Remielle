pragma ComponentBehavior: Bound
import qs.modules.common
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * Downloads and picks what finds the character in the wallpaper.
 */
ColumnLayout {
    id: root
    spacing: 8
    Component.onCompleted: DepthEffect.check()

    StyledText {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        color: Appearance.colors.colSubtext
        text: Translation.tr("The character in your wallpaper stands in front of the clock. This needs a download of about 250 MB from GitHub and PyPI. After that, everything runs on your PC.")
    }
    ConfigSwitch {
        visible: DepthEffect.installed.length > 0
        buttonIcon: "check"
        text: Translation.tr("Show the character in front of the clock")
        checked: Config.options.background.depth.enable
        onCheckedChanged: {
            Config.options.background.depth.enable = checked;
        }
    }
    Repeater {
        model: DepthEffect.models
        delegate: RowLayout {
            id: row
            required property var modelData
            readonly property bool installed: DepthEffect.installed.includes(row.modelData.id)
            readonly property bool busy: DepthEffect.downloading === row.modelData.id
            readonly property bool used: row.installed && Config.options.background.depth.model === row.modelData.id
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                color: Appearance.colors.colOnLayer1
                text: [row.modelData.name, row.busy ? `${Math.round(DepthEffect.progress * 100)}%` : row.used ? Translation.tr("in use") : ""].filter(Boolean).join(" • ")
            }
            RippleButtonWithIcon {
                visible: row.installed && !row.used
                materialIcon: "check"
                mainText: Translation.tr("Use")
                onClicked: Config.options.background.depth.model = row.modelData.id
            }
            RippleButtonWithIcon {
                enabled: row.busy || DepthEffect.downloading === ""
                materialIcon: row.busy ? "close" : row.installed ? "delete" : "download"
                mainText: row.busy ? Translation.tr("Cancel") : row.installed ? Translation.tr("Remove") : Translation.tr("Download")
                onClicked: {
                    if (row.busy) DepthEffect.cancel();
                    else if (row.installed) DepthEffect.remove(row.modelData.id);
                    else DepthEffect.download(row.modelData.id);
                }
            }
        }
    }
    StyledText {
        Layout.fillWidth: true
        visible: DepthEffect.error !== ""
        wrapMode: Text.WordWrap
        color: Appearance.m3colors.m3error
        text: DepthEffect.error
    }
}
