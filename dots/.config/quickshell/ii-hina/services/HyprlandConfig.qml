pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

import qs.modules.common
import qs.modules.common.functions

/**
 * Configs Hyprland
 */
Singleton {
    id: root
    
    signal reloaded()

    readonly property string configuratorScriptPath: Quickshell.shellPath("scripts/hyprland/hyprconfigurator.sh")
    readonly property string shellOverridesPath: FileUtils.trimFileProtocol(`${Directories.config}/hypr/hyprland/shellOverrides/main.lua`)

    function set(key: string, value: var) {
        Quickshell.execDetached(["bash", "-c", //
            `${root.configuratorScriptPath} --file ${root.shellOverridesPath} --set "${key}" "${value}"` //
        ])
    }
    
    function setMany(entries: var) {
        let args = ""
        for (let key in entries) {
            args += `--set "${key}" "${entries[key]}" `
        }
        Quickshell.execDetached(["bash", "-c", //
            `${root.configuratorScriptPath} --file ${root.shellOverridesPath} ${args}` //
        ])
    }
    
    function reset(key: string) {
        root.resetMany([key])
    }
    
    // Back to what was chosen in Settings → Windows, or else to the config files
    function resetMany(keys: list<string>) {
        let args = ""
        for (let i = 0; i < keys.length; i++) {
            const chosen = root.chosen[keys[i]]
            args += chosen === undefined ? `--reset "${keys[i]}" ` : `--set "${keys[i]}" "${chosen}" `
        }
        Quickshell.execDetached(["bash", "-c", //
            `${root.configuratorScriptPath} --file ${root.shellOverridesPath} ${args}` //
        ])
    }

    // ---- What's chosen in Settings → Windows. Game mode and others only change these for a while.
    readonly property var chosen: Config.options.hyprland.chosen
    readonly property var options: [
        "general:gaps_in", "general:gaps_out", "general:border_size", "general:layout", "general:resize_on_border", "general:snap:enabled",
        "decoration:rounding", "decoration:dim_inactive", "decoration:dim_strength", "decoration:inactive_opacity", "decoration:shadow:enabled",
        "decoration:blur:size", "decoration:blur:passes", "misc:focus_on_activate", "misc:enable_swallow", "misc:middle_click_paste", "misc:vrr",
        "input:kb_layout", "input:numlock_by_default", "input:repeat_delay", "input:repeat_rate", "input:sensitivity", "input:accel_profile",
        "input:left_handed", "input:follow_mouse", "input:natural_scroll", "input:touchpad:natural_scroll", "input:touchpad:disable_while_typing",
        "input:touchpad:clickfinger_behavior", "input:touchpad:tap_to_click", "input:touchpad:scroll_factor",
        "cursor:inactive_timeout", "cursor:hide_on_key_press"
    ]
    property var values: ({}) // Filled by fetchValues()
    property var waiting: ({})

    function fetchValues() {
        valuesProc.running = true;
    }

    function choose(key, value) {
        if (!root.options.includes(key) || root.values[key] === value) return;
        root.values = Object.assign({}, root.values, { [key]: value });
        root.waiting = Object.assign({}, root.waiting, { [key]: value });
        writeTimer.restart();
    }

    function forgetChosen() {
        writeTimer.stop();
        root.waiting = {};
        const keys = Object.keys(root.chosen);
        Config.options.hyprland.chosen = {};
        if (keys.length > 0) root.resetMany(keys);
    }

    Timer { // One write for quick changes, since each one reloads Hyprland
        id: writeTimer
        interval: 400
        onTriggered: {
            Config.options.hyprland.chosen = Object.assign({}, root.chosen, root.waiting);
            root.setMany(root.waiting);
            root.waiting = {};
        }
    }
    Process {
        id: valuesProc
        command: ["bash", "-c", 'for key in "$@"; do hyprctl getoption -j "$key"; done | jq -sc .', "bash", ...root.options]
        stdout: StdioCollector {
            onStreamFinished: {
                let list;
                try {
                    list = JSON.parse(text);
                } catch (error) {
                    return console.log("[HyprlandConfig] Could not read Hyprland's options");
                }
                const values = {};
                for (const entry of list) {
                    const type = Object.keys(entry).find(key => key !== "option" && key !== "set");
                    let value = entry[type];
                    if (type === "css") value = Number(value.split(" ")[0]); // Gaps, one per side
                    if (value === "[[EMPTY]]") value = "";
                    values[entry.option] = value;
                }
                root.values = Object.assign(values, root.waiting);
            }
        }
    }
    onReloaded: if (Object.keys(root.values).length > 0) root.fetchValues()

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name == "configreloaded") {
                root.reloaded()
            }
        }
    }
}
