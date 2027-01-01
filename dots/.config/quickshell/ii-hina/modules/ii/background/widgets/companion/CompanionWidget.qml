import QtQuick
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

/**
 * A small character that sways to music and says something when the battery
 * is low, a timer ends, or she's clicked.
 */
AbstractBackgroundWidget {
    id: root
    configEntryName: "companion"
    readonly property bool dancing: (MprisController.activePlayer?.isPlaying ?? false) && Appearance.motion > 0
    property string message: ""
    property real pressX
    property real pressY

    implicitWidth: root.configEntry.size
    implicitHeight: picture.height

    function say(text, urgent = false) {
        root.message = text;
        messageTimer.interval = urgent ? 20000 : 6000;
        messageTimer.restart();
        if (Appearance.motion > 0) hop.restart();
    }

    onPressed: event => {
        root.pressX = root.x;
        root.pressY = root.y;
    }
    onClicked: {
        if (Math.abs(root.x - root.pressX) + Math.abs(root.y - root.pressY) > 4) return; // Was dragged
        const track = MprisController.activePlayer;
        if (Battery.isLowAndNotCharging) root.say(Translation.tr("Battery is at %1%").arg(Math.round(Battery.percentage * 100)));
        else if (track?.isPlaying && track.trackTitle) root.say(Translation.tr("Listening to %1").arg(track.trackTitle));
        else root.say(Config.options.background.widgets.clock.quote.text);
    }

    Timer {
        id: messageTimer
        onTriggered: root.message = ""
    }

    Connections {
        target: Battery
        function onIsLowAndNotChargingChanged() {
            if (Battery.isLowAndNotCharging) root.say(Translation.tr("Battery is at %1%, plug me in?").arg(Math.round(Battery.percentage * 100)), true);
        }
    }
    Connections {
        target: TimerService
        function onPomodoroBreakChanged() {
            if (TimerService.pomodoroRunning)
                root.say(TimerService.pomodoroBreak ? Translation.tr("Time for a break!") : Translation.tr("Back to work!"), true);
        }
    }

    Image {
        id: picture
        width: parent.width
        height: status === Image.Ready ? width * implicitHeight / implicitWidth : width
        source: {
            const path = FileUtils.trimFileProtocol(root.configEntry.image).replace(/^~(?=\/)/, FileUtils.trimFileProtocol(Directories.home));
            return `file://${path.length > 0 ? path : Directories.assetsPath + "/images/companion.png"}`;
        }
        sourceSize.width: 640
        asynchronous: true
        mipmap: true
        transformOrigin: Item.Bottom

        SequentialAnimation on rotation {
            running: root.dancing && root.visible
            loops: Animation.Infinite
            alwaysRunToEnd: true
            NumberAnimation { to: 2.5; duration: 600; easing.type: Easing.InOutSine }
            NumberAnimation { to: -2.5; duration: 1200; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0; duration: 600; easing.type: Easing.InOutSine }
        }
        transform: Translate { id: lift }
        SequentialAnimation {
            id: hop
            loops: 2
            NumberAnimation { target: lift; property: "y"; to: -14; duration: 140; easing.type: Easing.OutQuad }
            NumberAnimation { target: lift; property: "y"; to: 0; duration: 180; easing.type: Easing.InQuad }
        }
    }

    Rectangle {
        id: bubble
        // Above her, moved inwards or below at the edges of the screen
        x: Math.max(8 - root.x, Math.min((root.width - width) / 2, root.scaledScreenWidth - 8 - width - root.x))
        y: root.y > height + 60 ? -height - 6 : root.height + 6
        width: Math.min(260, bubbleText.implicitWidth + 28)
        height: bubbleText.height + 20
        radius: Appearance.rounding.normal
        color: Appearance.colors.colPrimaryContainer
        opacity: root.message.length > 0 ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
        }
        StyledText {
            id: bubbleText
            property string last // Keeps the text while fading out
            anchors.centerIn: parent
            width: bubble.width - 28
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            color: Appearance.colors.colOnPrimaryContainer
            text: last
        }
    }
    onMessageChanged: if (root.message.length > 0) bubbleText.last = root.message
}
