import qs.modules.common
import qs.modules.common.functions
import qs.services
import QtQuick
import QtQuick.Layouts

/**
 * Picks a wallpaper, or none ("Don't change").
 */
RowLayout {
    id: root
    property string path: ""
    signal chosen(path: string)

    StyledText {
        Layout.fillWidth: true
        elide: Text.ElideMiddle
        color: Appearance.colors.colSubtext
        text: root.path ? FileUtils.fileNameForPath(root.path) : Translation.tr("Don't change")
    }
    RippleButtonWithIcon {
        visible: root.path !== ""
        materialIcon: "close"
        mainText: Translation.tr("Don't change")
        onClicked: root.chosen("")
    }
    RippleButtonWithIcon {
        materialIcon: "wallpaper"
        mainText: Translation.tr("Use current")
        onClicked: root.chosen(FileUtils.trimFileProtocol(Config.options.background.wallpaperPath))
    }
    FilePickButton {
        filter: "*.png *.jpg *.jpeg *.webp *.avif *.bmp"
        onPicked: path => root.chosen(path)
    }
}
