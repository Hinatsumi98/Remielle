pragma ComponentBehavior: Bound
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    readonly property bool idle: TimerService.countdownLeft === 0

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            font.pixelSize: 40
            color: Appearance.m3colors.m3onSurface
            text: {
                const left = root.idle ? TimerService.countdownLength : TimerService.countdownLeft;
                const parts = [Math.floor(left / 3600), Math.floor(left / 60) % 60, left % 60].map(part => String(part).padStart(2, "0"));
                return (left >= 3600 ? parts : parts.slice(1)).join(":");
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4
            Repeater {
                model: [1, 5, 10, 30]
                delegate: RippleButton {
                    id: step
                    required property int modelData
                    implicitHeight: 30
                    implicitWidth: 52
                    buttonRadius: height / 2
                    colBackground: Appearance.colors.colLayer2
                    onClicked: TimerService.addCountdown(step.modelData * 60)
                    contentItem: StyledText {
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnLayer2
                        text: `+${step.modelData}`
                    }
                    StyledToolTip {
                        text: Translation.tr("Add %1 min").arg(step.modelData)
                    }
                }
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4
            RippleButton {
                implicitHeight: 35
                implicitWidth: 90
                enabled: !root.idle || TimerService.countdownLength > 0
                colBackground: TimerService.countdownRunning ? Appearance.colors.colSecondaryContainer : Appearance.colors.colPrimary
                colBackgroundHover: TimerService.countdownRunning ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colPrimaryHover
                onClicked: TimerService.toggleCountdown()
                contentItem: StyledText {
                    horizontalAlignment: Text.AlignHCenter
                    color: TimerService.countdownRunning ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnPrimary
                    text: TimerService.countdownRunning ? Translation.tr("Pause") : root.idle ? Translation.tr("Start") : Translation.tr("Resume")
                }
            }
            RippleButton {
                implicitHeight: 35
                implicitWidth: 90
                enabled: !root.idle || TimerService.countdownLength > 0
                colBackground: Appearance.colors.colErrorContainer
                colBackgroundHover: Appearance.colors.colErrorContainerHover
                onClicked: TimerService.resetCountdown()
                contentItem: StyledText {
                    horizontalAlignment: Text.AlignHCenter
                    color: Appearance.colors.colOnErrorContainer
                    text: Translation.tr("Reset")
                }
            }
        }
    }
}
