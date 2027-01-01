import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

import qs.modules.ii.sidebarRight.quickToggles.classicStyle

AbstractQuickPanel {
    id: root
    Layout.alignment: Qt.AlignHCenter
    implicitWidth: buttonGroup.implicitWidth
    implicitHeight: buttonGroup.implicitHeight
    color: "transparent"

    ButtonGroup {
        id: buttonGroup
        spacing: 5
        padding: 5
        color: Appearance.colors.colLayer1

        NetworkToggle {
            visible: QuickToggleCatalog.isEnabled("network")
            altAction: () => {
                root.openWifiDialog();
            }
        }
        BluetoothToggle {
            visible: QuickToggleCatalog.isEnabled("bluetooth") && BluetoothStatus.available
            altAction: () => {
                root.openBluetoothDialog();
            }
        }
        NightLight { visible: QuickToggleCatalog.isEnabled("nightLight") }
        GameMode { visible: QuickToggleCatalog.isEnabled("gameMode") }
        GoonerMode { visible: QuickToggleCatalog.isEnabled("gooner") }
        Updates { visible: QuickToggleCatalog.isEnabled("updates") }
        KdeConnectButton {
            visible: QuickToggleCatalog.isEnabled("kdeConnect") && model.available
            onOpenMenu: root.openKdeConnectDialog()
        }
        IdleInhibitor { visible: QuickToggleCatalog.isEnabled("idleInhibitor") }
        EasyEffectsToggle { visible: QuickToggleCatalog.isEnabled("easyEffects") && EasyEffects.available }
        CloudflareWarp {}
        AmbienceButton { visible: QuickToggleCatalog.isEnabled("ambience") }
        ScreenFilterButton { visible: QuickToggleCatalog.isEnabled("screenFilter") }
        ShelfButton { visible: QuickToggleCatalog.isEnabled("shelf") }
    }
}
