import qs.modules.ii.background.widgets.desktop // Loaded by path, so it's needed

DesktopWidget {
    configEntryName: "ringclock"
    padding: 0
    card.visible: false
    implicitWidth: 260
    implicitHeight: 260

    RingClock {
        anchors.fill: parent
    }
}
