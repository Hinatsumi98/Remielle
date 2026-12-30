pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Stores optional Danbooru API credentials and handles the /api command typed
 * into the Danbooru search bar.
 *
 * Danbooru raises the search tag limit (anonymous: 2 tags, member: 3 tags,
 * Gold+: unlimited). Credentials are validated against /profile.json and
 * persisted with 0600 permissions under ~/.local/state/ii-hina/api-keys.json.
 */
Singleton {
    id: root

    readonly property string userAgent: "ii-hina/1.0 (+https://github.com/Hinatsumi98/ii-hina)"
    readonly property string danbooruApiUrl: "https://danbooru.donmai.us"

    property string danbooruLogin: ""
    property string danbooruApiKey: ""
    property bool loaded: false

    readonly property bool danbooruConnected: root.danbooruLogin.length > 0 && root.danbooruApiKey.length > 0

    property bool busy: false

    property string message: ""
    property bool messageOk: true
    property int messageSerial: 0
    property int validationSerial: 0

    signal danbooruCredentialsChanged()

    property string credentialsPath: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/api-keys.json`)
    readonly property string stateDir: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina`)

    FileView {
        id: credentialsView
        path: root.credentialsPath
        watchChanges: true
        printErrors: false // Missing file just means not connected, see onLoadFailed
        onLoaded: root.acceptCredentialsText(credentialsView.text())
        onFileChanged: credentialsReloadTimer.restart()
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound) {
                console.log("[ApiKeys] Couldn't read credentials file");
            }
            root.acceptCredentialsText("");
        }
    }

    Process {
        id: credentialsWriter
        property string pendingPayload: ""
        property bool saveQueued: false

        command: [
            "bash", "-c",
            `umask 077 && mkdir -p '${StringUtils.shellSingleQuoteEscape(root.stateDir)}' && rm -f '${StringUtils.shellSingleQuoteEscape(root.credentialsPath + ".tmp")}' && cat > '${StringUtils.shellSingleQuoteEscape(root.credentialsPath + ".tmp")}' && chmod 600 '${StringUtils.shellSingleQuoteEscape(root.credentialsPath + ".tmp")}' && mv -f '${StringUtils.shellSingleQuoteEscape(root.credentialsPath + ".tmp")}' '${StringUtils.shellSingleQuoteEscape(root.credentialsPath)}'`
        ]
        stdinEnabled: true
        onRunningChanged: {
            if (!running) return;
            credentialsWriter.write(credentialsWriter.pendingPayload);
            stdinEnabled = false;
        }
        onExited: {
            if (credentialsWriter.saveQueued) {
                credentialsWriter.saveQueued = false;
                stdinEnabled = true;
                running = true;
            }
        }
    }

    Timer {
        id: credentialsReloadTimer
        interval: 100
        repeat: false
        onTriggered: credentialsView.reload()
    }

    Timer {
        id: messageTimer
        interval: 8000
        repeat: false
        onTriggered: root.clearMessage()
    }

    Component.onCompleted: credentialsView.reload()

    function acceptCredentialsText(text) {
        let parsed = {};
        try {
            const trimmed = String(text ?? "").trim();
            if (trimmed.length > 0) parsed = JSON.parse(trimmed) ?? {};
        } catch (error) {
            console.log("[ApiKeys] Failed to parse credentials file");
            parsed = {};
        }
        const nextLogin = String(parsed?.danbooru?.login ?? "").trim();
        const nextApiKey = String(parsed?.danbooru?.apiKey ?? "").trim();
        const changed = nextLogin !== root.danbooruLogin || nextApiKey !== root.danbooruApiKey;
        root.danbooruLogin = nextLogin;
        root.danbooruApiKey = nextApiKey;
        root.loaded = true;
        if (changed) root.danbooruCredentialsChanged();
    }

    function persistCredentials() {
        const payload = JSON.stringify({
            "danbooru": {
                "login": root.danbooruLogin,
                "apiKey": root.danbooruApiKey
            }
        }, null, 2) + "\n";
        credentialsWriter.pendingPayload = payload;
        if (credentialsWriter.running) {
            credentialsWriter.saveQueued = true;
            return;
        }
        credentialsWriter.stdinEnabled = true;
        credentialsWriter.running = true;
    }

    function cancelValidation() {
        root.validationSerial++;
        root.busy = false;
    }

    function hasCommand(text) {
        return /^\/api(\s|$)/i.test(String(text ?? "").trim());
    }

    function setMessage(text, ok) {
        root.message = text;
        root.messageOk = ok;
        root.messageSerial++;
        messageTimer.restart();
    }

    function clearMessage() {
        if (root.message.length === 0) return;
        messageTimer.stop();
        root.message = "";
    }

    function usage() {
        return [
            Translation.tr("Connect Danbooru to raise the search tag limit (member: 3 tags, Gold+: unlimited)."),
            Translation.tr("/api <username> <api_key> — connect Danbooru"),
            Translation.tr("/api clear — disconnect Danbooru"),
            Translation.tr("/api status — show connection status")
        ].join("\n");
    }

    function statusText() {
        return root.danbooruConnected
            ? Translation.tr("Danbooru: connected as %1").arg(root.danbooruLogin)
            : Translation.tr("Danbooru: not connected");
    }

    function parseCommand(text) {
        const trimmed = String(text ?? "").trim();
        if (!root.hasCommand(trimmed)) return null;
        const tokens = trimmed.replace(/^\/api/i, "").trim().split(/\s+/).filter(token => token.length > 0);
        if (tokens.length > 0 && tokens[0].toLowerCase() === "wallhaven") {
            return {
                "type": "error",
                "message": Translation.tr("The /api connection is for Danbooru only. Use /api <username> <api_key>.")
            };
        }
        if (tokens.length > 0 && tokens[0].toLowerCase() === "danbooru") tokens.shift();
        if (tokens.length === 0) return { "type": "help" };
        const action = tokens[0].toLowerCase();
        if (["help", "?"].includes(action)) return { "type": "help" };
        if (action === "status") return { "type": "status" };
        if (["clear", "disconnect", "logout", "off", "remove"].includes(action)) return { "type": "clear" };

        let login = tokens[0] ?? "";
        let apiKey = "";
        if (tokens.length === 1 && tokens[0].includes(":")) {
            const separator = tokens[0].indexOf(":");
            login = tokens[0].substring(0, separator);
            apiKey = tokens[0].substring(separator + 1);
        } else if (tokens.length === 2) {
            login = tokens[0];
            apiKey = tokens[1];
        } else {
            return {
                "type": "error",
                "message": Translation.tr("Danbooru needs a username and API key: /api <username> <api_key>")
            };
        }
        login = login.trim();
        apiKey = apiKey.trim();
        if (!login || !apiKey) {
            return {
                "type": "error",
                "message": Translation.tr("Danbooru needs a non-empty username and API key.")
            };
        }
        return { "type": "connect", "login": login, "apiKey": apiKey };
    }

    function runCommand(text) {
        const command = root.parseCommand(text);
        if (!command) return false;
        if (command.type !== "connect" && root.busy) root.cancelValidation();
        if (command.type === "help") {
            root.setMessage(root.usage(), true);
            return true;
        }
        if (command.type === "error") {
            root.setMessage(command.message, false);
            return true;
        }
        if (command.type === "status") {
            root.setMessage(root.statusText(), true);
            return true;
        }
        if (command.type === "clear") {
            root.disconnect();
            return true;
        }
        if (command.type === "connect") {
            root.validateDanbooru(command.login, command.apiKey);
            return true;
        }
        return false;
    }

    function disconnect() {
        root.cancelValidation();
        const had = root.danbooruLogin.length > 0 || root.danbooruApiKey.length > 0;
        root.danbooruLogin = "";
        root.danbooruApiKey = "";
        if (had) {
            root.persistCredentials();
            root.danbooruCredentialsChanged();
        }
        root.setMessage(had
            ? Translation.tr("Danbooru disconnected.")
            : Translation.tr("Danbooru was not connected."), true);
    }

    function validateDanbooru(login, apiKey) {
        const serial = ++root.validationSerial;
        root.busy = true;
        root.setMessage(Translation.tr("Checking Danbooru credentials…"), true);
        const url = `${root.danbooruApiUrl}/profile.json?login=${encodeURIComponent(login)}&api_key=${encodeURIComponent(apiKey)}`;

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (serial !== root.validationSerial) return;
            root.busy = false;
            let profileName = login;
            let valid = false;
            if (xhr.status === 200) {
                try {
                    const profile = JSON.parse(xhr.responseText);
                    valid = true;
                    if (typeof profile?.name === "string" && profile.name.length > 0) {
                        profileName = profile.name;
                    }
                } catch (error) {
                    valid = false;
                }
            }
            if (!valid) {
                root.setMessage(xhr.status === 401
                    ? Translation.tr("Danbooru rejected that username or API key.")
                    : Translation.tr("Couldn't verify Danbooru credentials. Check your connection and try again."),
                    false);
                return;
            }
            root.danbooruLogin = login;
            root.danbooruApiKey = apiKey;
            root.persistCredentials();
            root.danbooruCredentialsChanged();
            root.setMessage(Translation.tr("Danbooru connected as %1.").arg(profileName), true);
        };
        try {
            xhr.setRequestHeader("User-Agent", root.userAgent);
        } catch (error) {}
        try {
            xhr.send();
        } catch (error) {
            if (serial !== root.validationSerial) return;
            root.busy = false;
            root.setMessage(Translation.tr("Couldn't verify Danbooru credentials. Check your connection and try again."), false);
        }
    }
}
