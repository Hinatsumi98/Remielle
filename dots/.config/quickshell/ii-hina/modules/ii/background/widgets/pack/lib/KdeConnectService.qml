pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.services

/**
 * ii-hina's KDE Connect in the shape the pack's widgets expect.
 * The phone is only asked for its status while a phone widget is on.
 */
Singleton {
    id: root
    readonly property bool available: PackBridge.sample || KdeConnect.installed
    readonly property var devices: PackBridge.sample
        ? [{ id: "sample", name: Translation.tr("Phone"), reachable: true, paired: true, charge: 72, charging: false, isCharging: false }]
        : KdeConnect.devices.map(device => ({
            id: device.id, name: device.name, reachable: device.reachable, paired: true,
            charge: device.battery < 0 ? undefined : device.battery, charging: device.charging, isCharging: device.charging
        }))
    readonly property var activeDevice: root.devices.find(device => device.reachable) ?? null
    readonly property string activeDeviceId: root.activeDevice?.id ?? ""
    readonly property string activeDeviceDisplayName: root.activeDevice?.name ?? ""
    readonly property bool activeReachable: root.activeDevice !== null
    readonly property bool adbReachable: PhoneScrcpyService.connected
    readonly property bool scrcpyAvailable: false // PhoneScrcpyService does this part
    readonly property bool scrcpyRunning: false
    readonly property bool scrcpyLaunching: false

    function device(id) {
        return KdeConnect.devices.find(device => device.id === id) ?? null;
    }
    function isRinging(id) {
        return false;
    }
    function stopRinging(id) {}
    function focusScrcpyWindow() {}
    function findMyPhone(id) {
        if (root.device(id)) KdeConnect.ring(root.device(id));
    }
    function sendClipboard(id) {
        if (root.device(id)) KdeConnect.sendClipboard(root.device(id));
    }
    function sendFile(id) {
        if (root.device(id)) KdeConnect.sendFiles(root.device(id));
    }
    function shareUrl(id, url) {
        if (root.device(id)) KdeConnect.sendFile(root.device(id), url);
    }

    Timer {
        interval: 60000
        repeat: true
        triggeredOnStart: true
        running: !PackBridge.sample && !GlobalStates.screenLocked && PackConfig.kinds.some(id => PackCatalog.phone.includes(id))
        onTriggered: KdeConnect.refresh()
    }
}
