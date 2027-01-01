pragma Singleton
pragma ComponentBehavior: Bound

import qs.services
import Quickshell
import QtQuick

/**
 * Files put aside to drag somewhere else later. Forgotten when the shell closes.
 * The idea comes from qscrow, see CREDITS.md.
 */
Singleton {
    id: root
    property var files: [] // file:// URLs

    function add(urls) {
        const added = urls.map(String).filter(url => url.startsWith("file://") && !root.files.includes(url));
        root.files = [...root.files, ...added.filter((url, index) => added.indexOf(url) === index)].slice(-40);
    }

    function remove(url) {
        root.files = root.files.filter(other => other !== url);
    }

    function copy(urls) {
        Quickshell.execDetached(["bash", "-c", 'printf "%s\\r\\n" "$@" | wl-copy --type text/uri-list', "bash", ...urls]);
    }
}
