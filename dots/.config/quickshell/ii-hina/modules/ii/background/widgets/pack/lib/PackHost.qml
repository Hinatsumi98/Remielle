pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs
import qs.modules.common

/**
 * Stands in for the parts of ii-p3drovfx's shell that its widgets expect.
 */
Singleton {
    id: root
    readonly property bool reducedMotion: Config.options.appearance.reduceMotion
    readonly property real animMultiplier: Appearance.motion
    readonly property real roundingScale: 1
    readonly property var axes_titleRounded: ({ "wght": 550, "ROND": 100 })
    // Few steps, because every new combination makes a new font
    function axes_blend(from, to, t) {
        return Math.round(from + (to - from) * Math.round(Math.max(0, Math.min(1, t)) * 3) / 3);
    }
    function axes_blendIn(from, to, t, steps) {
        return Math.round(from + (to - from) * Math.round(Math.max(0, Math.min(1, t)) * steps) / steps);
    }
    readonly property real ignoreAlpha: 0

    readonly property string lockCenterWidget: ""
    readonly property int lockCenterSpacing: 20
    readonly property string lockCenterAlignment: ""
    readonly property var lockSavedWorkspaces: ({})
    readonly property bool editMode: false
    readonly property string editModeMonitor: ""
    readonly property int _editSavedWorkspace: 0

    readonly property var activeWorkspaceHasWindows: (Hyprland.focusedWorkspace?.toplevels?.values.length ?? 0) > 0

    function getWidgetMetadata(id) {
        return PackCatalog.byId[id] ?? null;
    }
    function noteLock(reason) {}
    function openClockApp(page) {
        GlobalStates.sidebarRightOpen = true;
    }
    function openAudioOutputSettings() {
        GlobalStates.sidebarRightOpen = true;
    }
    function openTimetableAt(date) {
        GlobalStates.sidebarRightOpen = true;
    }
    function openWeatherApp() {
        GlobalStates.sidebarRightOpen = true;
    }
    function openUsageApp(page) {
        root.openSettingsPage("", "", "");
    }
    function openMusicApp() {
        GlobalStates.mediaControlsOpen = true;
    }
    function openMonitorApp(page) {
        Quickshell.execDetached(["bash", "-c", Config.options.apps.taskManager]);
    }
    function openSettingsPage(page, file, section) {
        Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("settings.qml")]);
    }
    function toggleOverview() {
        GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
    }
}
