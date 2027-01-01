import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts

RippleButton {
    id: button
    property string day
    property int isToday
    property bool bold
    property var events: []

    Layout.fillWidth: false
    Layout.fillHeight: false
    implicitWidth: 38; 
    implicitHeight: 38;

    toggled: (isToday == 1)
    buttonRadius: Appearance.rounding.small
    
    Rectangle {
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: 4
        }
        z: 1
        visible: button.events.length > 0
        width: 5
        height: 5
        radius: 2.5
        color: button.isToday == 1 ? Appearance.m3colors.m3onPrimary : Appearance.colors.colPrimary
        opacity: button.isToday == -1 ? 0.4 : 1
    }

    StyledToolTip {
        extraVisibleCondition: button.events.length > 0
        text: button.events.slice(0, 8).map(event => `${CalendarEvents.timeText(event)}  ${event.title}`).join("\n")
            + (button.events.length > 8 ? "\n" + Translation.tr("and %1 more").arg(button.events.length - 8) : "")
    }

    contentItem: StyledText {
        anchors.fill: parent
        text: day
        horizontalAlignment: Text.AlignHCenter
        font.weight: bold ? Font.DemiBold : Font.Normal
        color: (isToday == 1) ? Appearance.m3colors.m3onPrimary : 
            (isToday == 0) ? Appearance.colors.colOnLayer1 : 
            Appearance.colors.colOutlineVariant

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
        }
    }
}

