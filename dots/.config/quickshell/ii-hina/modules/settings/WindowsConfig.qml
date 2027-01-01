import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets

ContentPage {
    id: root
    forceWidth: true
    baseWidth: 700
    property var layouts: [] // Keyboard layouts this PC knows

    Component.onCompleted: HyprlandConfig.fetchValues()
    FileView {
        path: "/usr/share/X11/xkb/rules/base.lst"
        onLoaded: root.layouts = text().split("! layout")[1]?.split("\n!")[0].split("\n").map(line => line.trim().split(/\s+/)[0]).filter(code => code !== "") ?? []
    }

    ContentSection {
        icon: "select_window"
        title: Translation.tr("Windows")

        ContentSubsection {
            title: Translation.tr("Arrange windows by")
            ConfigSelectionArray {
                currentValue: HyprlandConfig.values["general:layout"]
                onSelected: newValue => HyprlandConfig.choose("general:layout", newValue)
                options: [
                    { displayName: Translation.tr("Splitting"), icon: "splitscreen", value: "dwindle" },
                    { displayName: Translation.tr("One main window"), icon: "view_quilt", value: "master" },
                    { displayName: Translation.tr("A scrolling row"), icon: "view_column", value: "scrolling" }
                ]
            }
        }
        HyprSpinBox {
            key: "general:gaps_in"
            icon: "width"
            text: Translation.tr("Space between windows")
            from: 0
            to: 40
            stepSize: 1
        }
        HyprSpinBox {
            key: "general:gaps_out"
            icon: "padding"
            text: Translation.tr("Space around the edges")
            from: 0
            to: 60
            stepSize: 1
        }
        HyprSpinBox {
            key: "general:border_size"
            icon: "border_style"
            text: Translation.tr("Border thickness")
            from: 0
            to: 8
            stepSize: 1
        }
        HyprSpinBox {
            key: "decoration:rounding"
            icon: "rounded_corner"
            text: Translation.tr("Rounded corners")
            from: 0
            to: 30
            stepSize: 1
        }
        HyprSwitch {
            key: "general:resize_on_border"
            buttonIcon: "open_with"
            text: Translation.tr("Resize by dragging the border")
        }
        HyprSwitch {
            key: "general:snap:enabled"
            buttonIcon: "grid_on"
            text: Translation.tr("Floating windows snap to edges")
        }
        HyprSwitch {
            key: "misc:focus_on_activate"
            buttonIcon: "ads_click"
            text: Translation.tr("Jump to apps that ask for attention")
        }
        HyprSwitch {
            key: "misc:enable_swallow"
            buttonIcon: "login"
            text: Translation.tr("Hide the terminal behind apps it opens")
        }
    }

    ContentSection {
        icon: "blur_on"
        title: Translation.tr("Look")

        HyprSwitch {
            key: "decoration:shadow:enabled"
            buttonIcon: "ev_shadow"
            text: Translation.tr("Window shadows")
        }
        HyprSwitch {
            key: "decoration:dim_inactive"
            buttonIcon: "brightness_medium"
            text: Translation.tr("Dim windows you're not using")
        }
        HyprSpinBox {
            key: "decoration:dim_strength"
            icon: "contrast"
            text: Translation.tr("Dimming (%)")
            from: 0
            to: 60
            stepSize: 2
            factor: 100
        }
        HyprSpinBox {
            key: "decoration:inactive_opacity"
            icon: "opacity"
            text: Translation.tr("Opacity of windows you're not using (%)")
            from: 40
            to: 100
            stepSize: 5
            factor: 100
        }
        HyprSpinBox {
            key: "decoration:blur:size"
            icon: "blur_circular"
            text: Translation.tr("Blur size")
            from: 1
            to: 20
            stepSize: 1
        }
        HyprSpinBox {
            key: "decoration:blur:passes"
            icon: "layers"
            text: Translation.tr("Blur quality (higher uses more GPU)")
            from: 1
            to: 6
            stepSize: 1
        }
    }

    ContentSection {
        icon: "keyboard"
        title: Translation.tr("Keyboard")

        MaterialTextField {
            id: layoutField
            readonly property var codes: text.split(",").map(code => code.trim()).filter(code => code !== "")
            readonly property bool valid: codes.length > 0 && codes.length <= 4 && codes.every(code => root.layouts.includes(code))
            Layout.fillWidth: true
            placeholderText: Translation.tr("Layouts, like us or us, de")
            text: HyprlandConfig.values["input:kb_layout"] ?? ""
            color: valid ? Appearance.colors.colOnSurface : Appearance.m3colors.m3error
            onEditingFinished: {
                if (valid) HyprlandConfig.choose("input:kb_layout", codes.join(","));
            }
        }
        HyprSwitch {
            key: "input:numlock_by_default"
            buttonIcon: "dialpad"
            text: Translation.tr("Num Lock on at the start")
        }
        HyprSpinBox {
            key: "input:repeat_delay"
            icon: "hourglass_top"
            text: Translation.tr("Hold a key this long before it repeats (ms)")
            from: 100
            to: 1000
            stepSize: 50
        }
        HyprSpinBox {
            key: "input:repeat_rate"
            icon: "fast_forward"
            text: Translation.tr("Repeats per second")
            from: 5
            to: 100
            stepSize: 5
        }
    }

    ContentSection {
        icon: "mouse"
        title: Translation.tr("Mouse")

        HyprSpinBox {
            key: "input:sensitivity"
            icon: "speed"
            text: Translation.tr("Speed (0 is normal)")
            from: -100
            to: 100
            stepSize: 5
            factor: 100
        }
        HyprSwitch {
            key: "input:accel_profile"
            buttonIcon: "trending_flat"
            text: Translation.tr("Same speed however fast you move")
            on: "flat"
            off: ""
            StyledToolTip {
                text: Translation.tr("Turns off acceleration, which many people like for games")
            }
        }
        HyprSwitch {
            key: "input:follow_mouse"
            buttonIcon: "near_me"
            text: Translation.tr("Focus the window under the mouse")
            on: 1
            off: 2
        }
        HyprSwitch {
            key: "input:natural_scroll"
            buttonIcon: "swap_vert"
            text: Translation.tr("Natural scrolling")
        }
        HyprSwitch {
            key: "input:left_handed"
            buttonIcon: "back_hand"
            text: Translation.tr("Swap the buttons")
        }
        HyprSwitch {
            key: "misc:middle_click_paste"
            buttonIcon: "content_paste"
            text: Translation.tr("Middle click pastes")
        }
        HyprSpinBox {
            key: "cursor:inactive_timeout"
            icon: "visibility_off"
            text: Translation.tr("Hide the cursor after (seconds, 0 is never)")
            from: 0
            to: 60
            stepSize: 1
        }
        HyprSwitch {
            key: "cursor:hide_on_key_press"
            buttonIcon: "keyboard_hide"
            text: Translation.tr("Hide the cursor while typing")
        }
    }

    ContentSection {
        icon: "trackpad_input"
        title: Translation.tr("Touchpad")

        HyprSwitch {
            key: "input:touchpad:natural_scroll"
            buttonIcon: "swap_vert"
            text: Translation.tr("Natural scrolling")
        }
        HyprSwitch {
            key: "input:touchpad:tap_to_click"
            buttonIcon: "touch_app"
            text: Translation.tr("Tap to click")
        }
        HyprSwitch {
            key: "input:touchpad:clickfinger_behavior"
            buttonIcon: "gesture"
            text: Translation.tr("Two-finger click is right click")
        }
        HyprSwitch {
            key: "input:touchpad:disable_while_typing"
            buttonIcon: "do_not_touch"
            text: Translation.tr("Ignore it while typing")
        }
        HyprSpinBox {
            key: "input:touchpad:scroll_factor"
            icon: "unfold_more"
            text: Translation.tr("Scroll speed (%)")
            from: 10
            to: 300
            stepSize: 10
            factor: 100
        }
    }

    ContentSection {
        icon: "monitor"
        title: Translation.tr("Screen")

        ContentSubsection {
            title: Translation.tr("Variable refresh rate (FreeSync, G-Sync)")
            ConfigSelectionArray {
                currentValue: HyprlandConfig.values["misc:vrr"]
                onSelected: newValue => HyprlandConfig.choose("misc:vrr", newValue)
                options: [
                    { displayName: Translation.tr("Off"), icon: "close", value: 0 },
                    { displayName: Translation.tr("On"), icon: "check", value: 1 },
                    { displayName: Translation.tr("Only in fullscreen"), icon: "fullscreen", value: 2 }
                ]
            }
        }
    }

    ContentSection {
        icon: "restart_alt"
        title: Translation.tr("Start over")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("Forgets everything you changed on this page and goes back to your config files.")
        }
        RippleButtonWithIcon {
            enabled: Object.keys(HyprlandConfig.chosen).length > 0
            materialIcon: "restart_alt"
            mainText: Translation.tr("Use the defaults")
            onClicked: HyprlandConfig.forgetChosen()
        }
    }
}
