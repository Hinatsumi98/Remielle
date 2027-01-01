import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

/**
 * A small character that sways to music and says something when the battery
 * is low, a timer ends, or someone clicks.
 */
AbstractBackgroundWidget {
    id: root
    configEntryName: "companion"
    readonly property bool dancing: (MprisController.activePlayer?.isPlaying ?? false) && Appearance.motion > 0
    visibleWhenLocked: Config.options.lock.extras.companion
    readonly property int hour: DateTime.clock.hours
    readonly property string mood: Battery.isLowAndNotCharging ? "worried"
        : (MprisController.activePlayer?.isPlaying ?? false) ? "happy"
        : (root.hour >= 23 || root.hour < 6) ? "sleepy" : ""
    readonly property string partOfDay: root.hour < 5 || root.hour >= 23 ? "night" : root.hour < 12 ? "morning" : root.hour < 18 ? "afternoon" : "evening"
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

    function greet() {
        if (!root.configEntry.greet) return;
        const greeting = {
            night: Translation.tr("It's late. Don't stay up too long."),
            morning: Translation.tr("Good morning!"),
            afternoon: Translation.tr("Good afternoon!"),
            evening: Translation.tr("Good evening!"),
        }[root.partOfDay];
        const today = root.configEntry.events && !GlobalStates.screenLocked ? Countdowns.upcoming.find(item => item.days <= 1) : null;
        root.say(today ? `${greeting} ${today.name}: ${Countdowns.label(today.days)}` : greeting);
    }

    onPartOfDayChanged: if (greetTimer.done) root.greet()
    Timer { // Once everything else has settled after login
        id: greetTimer
        property bool done: false
        interval: 5000
        running: true
        onTriggered: {
            greetTimer.done = true;
            root.greet();
        }
    }

    Connections {
        target: CalendarEvents
        function onReminded(event) {
            if (root.configEntry.events && !GlobalStates.screenLocked) root.say(`${CalendarEvents.timeText(event)}: ${event.title}`, true);
        }
    }

    FolderListModel {
        id: downloads
        property var known: null
        folder: root.configEntry.downloads ? Directories.downloads : ""
        showDirs: false
        sortField: FolderListModel.Time
        onCountChanged: downloadTimer.restart()
        onFolderChanged: downloads.known = null
    }
    Timer { // Browsers rename the file when it's complete
        id: downloadTimer
        interval: 1500
        onTriggered: {
            if (!root.configEntry.downloads || downloads.status !== FolderListModel.Ready) return;
            const names = [];
            for (let i = 0; i < downloads.count; i++) names.push(downloads.get(i, "fileName"));
            const complete = names.filter(name => !/\.(part|crdownload|tmp|download)$/i.test(name) && !names.includes(`${name}.part`));
            const added = downloads.known ? complete.filter(name => !downloads.known.includes(name)) : [];
            downloads.known = complete;
            if (added.length > 0 && !GlobalStates.screenLocked) root.say(added.length === 1 ? Translation.tr("%1 is here!").arg(added[0]) : Translation.tr("%1 downloads are done!").arg(added.length));
        }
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
        else {
            const lines = root.configEntry.lines.length > 0 ? root.configEntry.lines : [Config.options.background.widgets.clock.quote.text];
            const others = lines.filter(line => line !== root.message);
            root.say((others.length > 0 ? others : lines)[Math.floor(Math.random() * (others.length || lines.length))]);
        }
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
        function onCountdownFinished() {
            root.say(Translation.tr("Time's up!"), true);
        }
    }
    Connections {
        target: Wellbeing
        function onNudge(text) {
            root.say(text, true);
        }
    }

    Image {
        id: picture
        width: parent.width
        height: status === Image.Ready ? width * implicitHeight / implicitWidth : width
        source: {
            const path = FileUtils.trimFileProtocol(({ happy: root.configEntry.imageHappy, sleepy: root.configEntry.imageSleepy, worried: root.configEntry.imageWorried })[root.mood] || root.configEntry.image).replace(/^~(?=\/)/, FileUtils.trimFileProtocol(Directories.home));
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

    CompanionEmote {
        x: root.width * 0.82
        y: -8
        width: 60
        height: root.height * 0.4
        mood: root.mood
    }

    Rectangle {
        id: bubble
        // Above the head, moved inwards or below at the edges of the screen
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
