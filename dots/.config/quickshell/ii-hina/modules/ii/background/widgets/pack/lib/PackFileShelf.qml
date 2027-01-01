pragma Singleton

import QtQuick
import Quickshell
import qs.services as Services
import qs.modules.common.functions

/** ii-hina's file shelf in the shape the pack's widgets expect: paths instead of file:// URLs. */
Singleton {
    id: root
    readonly property var items: Services.FileShelf.files.map(url => decodeURIComponent(FileUtils.trimFileProtocol(url)))
    readonly property int count: root.items.length
    readonly property var entries: Array.from(root.items).reverse()
    readonly property int entryCount: root.count
    readonly property string newest: root.entries[0] ?? ""
    readonly property bool phoneAvailable: false
    readonly property bool phoneEnabled: false
    function togglePhoneEnabled() {}
    function watchPhone(on) {}
    function isPc(path) {
        return true;
    }
    function isRemote(path) {
        return false;
    }
    function url(path) {
        return Services.FileShelf.files[root.items.indexOf(path)] ?? "";
    }
    function add(urls) {
        Services.FileShelf.add(urls);
    }
    function remove(path) {
        Services.FileShelf.remove(root.url(path));
    }
    function clear() {
        Services.FileShelf.files = [];
    }
    function dragged(paths) {} // Kept, so the same file can be dropped twice
    function open(path) {
        Quickshell.execDetached(["xdg-open", path]);
    }
    function name(path) {
        return path.split("/").pop();
    }
    function isImage(path) {
        return /\.(png|jpe?g|webp|gif|avif|bmp|svg)$/i.test(path);
    }
}
