import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets

ContentPage {
    id: root
    forceWidth: true
    baseWidth: 700

    readonly property string scripts: FileUtils.trimFileProtocol(`${Directories.scriptPath}/maintenance`)
    property var checks: []
    property var storage: null
    property var version: null
    property string backupMessage: ""
    property bool backupFailed: false
    property string confirmClear: ""
    readonly property var problems: root.checks.filter(check => check.level !== "ok")
        .sort((a, b) => ["fail", "warn", "info"].indexOf(a.level) - ["fail", "warn", "info"].indexOf(b.level))

    function size(bytes) {
        const units = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (bytes >= 1000 && i < units.length - 1) {
            bytes /= 1000;
            i++;
        }
        return `${bytes.toFixed(bytes < 10 && i > 1 ? 1 : 0)} ${units[i]}`;
    }

    function parse(text, fallback) {
        try {
            return JSON.parse(text);
        } catch (error) {
            console.log("[Maintenance] Could not read script output: " + error);
            return fallback;
        }
    }

    Component.onCompleted: {
        doctorProc.running = true;
        storageProc.running = true;
        versionProc.running = true;
    }

    Process {
        id: versionProc
        command: ["bash", Updates.scriptPath, "status"]
        stdout: StdioCollector {
            onStreamFinished: root.version = text ? root.parse(text, null) : null
        }
    }

    Process {
        id: undoProc
        command: ["kitty", "--title", "ii-hina update", "bash", Updates.scriptPath, "undo"]
        onExited: versionProc.running = true
    }

    Process {
        id: doctorProc
        command: [`${root.scripts}/doctor.sh`, "--json"]
        stdout: StdioCollector {
            onStreamFinished: root.checks = root.parse(text, [])
        }
    }

    Process {
        id: storageProc
        command: [`${root.scripts}/storage.sh`, "list"]
        stdout: StdioCollector {
            onStreamFinished: root.storage = root.parse(text, null)
        }
    }

    Process {
        id: clearProc
        onExited: storageProc.running = true
    }

    Process {
        id: backupProc
        property bool restoring: false
        function start(action) {
            if (backupProc.running) return;
            backupProc.restoring = action === "import";
            const picker = backupProc.restoring
                ? `kdialog --title "Choose a backup" --getopenfilename "$HOME" "*.json"`
                : `kdialog --title "Save backup" --getsavefilename "$HOME/ii-hina-backup-$(date +%F).json" "*.json"`;
            backupProc.command = ["bash", "-c", `file="$(${picker})" || exit 3; "$1/backup.py" "$2" "$file" 2>&1`, "bash", root.scripts, action];
            backupProc.running = true;
        }
        stdout: StdioCollector {
            id: backupOutput
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 3) return; // File picker was closed
            root.backupFailed = exitCode !== 0;
            root.backupMessage = backupOutput.text.trim();
            if (root.backupFailed || !backupProc.restoring) return;
            // The shell keeps these in memory, and the apps need the restored colors
            Quickshell.execDetached(["bash", "-c", `
                qs -c ii-hina ipc call library reload
                config="$1/illogical-impulse/config.json"
                image="$(jq -r '.background | if (.wallpaperPath // "" | test("\\\\.(mp4|webm|mkv|avi|mov)$"; "i")) then .thumbnailPath else .wallpaperPath end // empty' "$config")"
                [ -n "$image" ] && "$1/matugen/apply-matugen.sh" "\${image#file://}"
            `, "bash", FileUtils.trimFileProtocol(Directories.config)]);
        }
    }

    ContentSection {
        icon: "settings_backup_restore"
        title: Translation.tr("Backup")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colSubtext
            text: Translation.tr("Saves your settings, toggle layout, favorites, saved searches, hidden tags, to-do list, your own events and focus stats to one file. API keys, calendar links, pinned clipboard items and pictures are left out. The file includes personal details such as your weather city.")
        }
        ConfigRow {
            uniform: true
            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "save"
                mainText: Translation.tr("Save a backup")
                onClicked: backupProc.start("export")
            }
            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "restore"
                mainText: Translation.tr("Restore a backup")
                onClicked: backupProc.start("import")
                StyledToolTip {
                    text: Translation.tr("Your current settings are saved first in ~/.local/state/ii-hina/backups\nOnly restore files you made yourself")
                }
            }
        }
        NoticeBox {
            Layout.fillWidth: true
            visible: root.backupMessage.length > 0
            materialIcon: root.backupFailed ? "error" : "check_circle"
            text: root.backupMessage
        }
    }

    ContentSection {
        icon: "history"
        title: Translation.tr("Version")

        StyledText {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: Appearance.colors.colOnLayer1
            text: {
                if (!root.version) return Translation.tr("The ii-hina folder wasn't found");
                const current = Translation.tr("ii-hina %1 (%2)").arg(root.version.version || "?").arg(root.version.commit);
                return root.version.undo ? `${current}\n${Translation.tr("Before the last update: %1").arg(root.version.undo)}` : current;
            }
        }
        ConfigRow {
            uniform: true
            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "undo"
                mainText: Translation.tr("Undo the last update")
                enabled: (root.version?.undo ?? "") !== "" && !undoProc.running
                onClicked: undoProc.running = true
            }
            RippleButtonWithIcon {
                Layout.fillWidth: true
                materialIcon: "new_releases"
                mainText: Translation.tr("What's new")
                onClicked: Qt.openUrlExternally("https://github.com/Hinatsumi98/ii-hina/blob/main/CHANGELOG.md")
            }
        }
    }

    ContentSection {
        icon: "stethoscope"
        title: Translation.tr("Health check")

        RowLayout {
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Appearance.colors.colOnLayer1
                text: {
                    if (doctorProc.running) return Translation.tr("Checking...");
                    if (root.checks.length === 0) return Translation.tr("The check didn't finish");
                    if (!root.problems.some(check => check.level !== "info")) return Translation.tr("Everything needed is working");
                    return Translation.tr("Some things need attention");
                }
            }
            RippleButtonWithIcon {
                materialIcon: "refresh"
                mainText: Translation.tr("Check again")
                enabled: !doctorProc.running
                onClicked: doctorProc.running = true
            }
        }
        Repeater {
            model: root.problems
            delegate: NoticeBox {
                required property var modelData
                Layout.fillWidth: true
                materialIcon: ({ fail: "error", warn: "warning", info: "info" })[modelData.level] ?? "info"
                text: [
                    modelData.level === "info" ? Translation.tr("Optional: %1").arg(modelData.name) : modelData.name,
                    modelData.detail,
                    modelData.fix ? Translation.tr("Fix: %1").arg(modelData.fix) : ""
                ].filter(line => line.length > 0).join("\n")
            }
        }
    }

    ContentSection {
        icon: "hard_drive"
        title: Translation.tr("Storage")

        StyledText {
            visible: root.storage !== null
            color: Appearance.colors.colOnLayer1
            text: Translation.tr("%1 free of %2").arg(root.size(root.storage?.free ?? 0)).arg(root.size(root.storage?.total ?? 0))
        }
        StyledProgressBar {
            Layout.fillWidth: true
            visible: root.storage !== null
            value: root.storage ? 1 - root.storage.free / root.storage.total : 0
        }
        Repeater {
            model: root.storage?.items ?? []
            delegate: RowLayout {
                id: storageRow
                required property var modelData
                readonly property bool confirming: root.confirmClear === storageRow.modelData.id
                Layout.fillWidth: true
                spacing: 10
                StyledText {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    color: Appearance.colors.colOnLayer1
                    text: Translation.tr(storageRow.modelData.name)
                }
                StyledText {
                    color: Appearance.colors.colSubtext
                    text: root.size(storageRow.modelData.size)
                }
                RippleButtonWithIcon {
                    materialIcon: storageRow.modelData.clearable ? (storageRow.confirming ? "delete_forever" : "mop") : "folder_open"
                    mainText: storageRow.modelData.clearable
                        ? (storageRow.confirming ? Translation.tr("Really clear?") : Translation.tr("Clear"))
                        : Translation.tr("Open")
                    onClicked: {
                        if (!storageRow.modelData.clearable) {
                            Qt.openUrlExternally(`file://${storageRow.modelData.path}`);
                        } else if (storageRow.confirming) {
                            root.confirmClear = "";
                            clearProc.command = [`${root.scripts}/storage.sh`, "clear", storageRow.modelData.id];
                            clearProc.running = true;
                        } else {
                            root.confirmClear = storageRow.modelData.id;
                        }
                    }
                }
            }
        }
    }
}
