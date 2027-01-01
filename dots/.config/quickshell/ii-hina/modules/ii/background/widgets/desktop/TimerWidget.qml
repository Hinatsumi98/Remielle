pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

/**
 * The sidebar's Pomodoro or countdown, whichever is picked.
 */
DesktopWidget {
    id: root
    configEntryName: "timer"
    readonly property bool focusMode: root.configEntry.mode === "pomodoro"
    readonly property bool running: root.focusMode ? TimerService.pomodoroRunning : TimerService.countdownRunning
    readonly property int secondsLeft: root.focusMode ? TimerService.pomodoroSecondsLeft : (TimerService.countdownLeft || TimerService.countdownLength)
    readonly property int total: root.focusMode ? TimerService.pomodoroLapDuration : TimerService.countdownLength
    implicitWidth: 210
    implicitHeight: 262

    ColumnLayout {
        anchors.fill: parent
        spacing: 10
        Item {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 168
            implicitHeight: 168
            CircularProgress {
                anchors.fill: parent
                implicitSize: 168
                lineWidth: 8
                gapAngle: 8
                value: root.total > 0 ? Math.min(0.999, root.secondsLeft / root.total) : 0
                colPrimary: Appearance.colors.colPrimary
            }
            Column {
                anchors.centerIn: parent
                WidgetText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.pixelSize: root.secondsLeft >= 3600 ? 28 : 36
                    text: {
                        const parts = [Math.floor(root.secondsLeft / 3600), Math.floor(root.secondsLeft / 60) % 60, root.secondsLeft % 60].map(part => String(part).padStart(2, "0"));
                        return (root.secondsLeft >= 3600 ? parts : parts.slice(1)).join(":");
                    }
                }
                WidgetText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    color: Appearance.colors.colSubtext
                    text: !root.focusMode ? Translation.tr("Timer") : TimerService.pomodoroBreak ? Translation.tr("Break") : Translation.tr("Focus")
                }
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 6
            WidgetIconButton {
                symbol: root.focusMode ? "timer" : "search_activity"
                hint: root.focusMode ? Translation.tr("Switch to the timer") : Translation.tr("Switch to Pomodoro")
                onClicked: root.configEntry.mode = root.focusMode ? "countdown" : "pomodoro"
            }
            WidgetIconButton {
                symbol: root.running ? "pause" : "play_arrow"
                enabled: root.secondsLeft > 0
                onClicked: root.focusMode ? TimerService.togglePomodoro() : TimerService.toggleCountdown()
            }
            WidgetIconButton {
                visible: !root.focusMode
                symbol: "more_time"
                hint: Translation.tr("Add %1 min").arg(5)
                onClicked: TimerService.addCountdown(300)
            }
            WidgetIconButton {
                symbol: "restart_alt"
                hint: Translation.tr("Reset")
                onClicked: root.focusMode ? TimerService.resetPomodoro() : TimerService.resetCountdown()
            }
        }
    }
}
