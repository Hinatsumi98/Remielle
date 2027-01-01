pragma Singleton

import Quickshell

/** Most earbuds only tell one level; Bluetooth gives it as device.battery. */
Singleton {
    function batteryInfo(device) {
        const known = device?.batteryAvailable === true;
        const level = known ? Math.round(device.battery * 100) : null;
        const part = device ? { index: 1, id: "device", label: device.name, level: level, status: known ? "discharging" : "unknown", available: known, charging: false, connected: device.connected } : null;
        return { available: known, aggregate: level, components: known ? [part] : [], left: null, right: null, case: null, device: part };
    }
}
