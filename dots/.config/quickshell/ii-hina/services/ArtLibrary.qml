pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Everything the user keeps from the image sidebars: favorites, saved searches,
 * hidden tags, and who made each downloaded image.
 * Stored in ~/.local/state/ii-hina/library.json. Only the main shell writes to it.
 */
Singleton {
    id: root

    property bool ready: false
    property var favorites: []     // Image objects from the search services, newest first
    property var savedSearches: [] // { provider, name, state }
    property var hiddenTags: []
    property var credits: ({})     // File stem -> { artist, source, post }
    property var bundledCredits: ({})
    property int savesRunning: 0

    readonly property string libraryPath: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/library.json`)
    readonly property string saveScriptPath: FileUtils.trimFileProtocol(`${Directories.scriptPath}/images/save-art.sh`)

    // ---- Storage ----

    function persist() {
        if (!root.ready) return;
        libraryView.setText(JSON.stringify({
            favorites: root.favorites,
            savedSearches: root.savedSearches,
            hiddenTags: root.hiddenTags,
            credits: root.credits,
        }, null, 2));
    }

    IpcHandler {
        target: "library"
        // After a backup was restored
        function reload(): void {
            root.ready = false;
            libraryView.reload();
            Todo.refresh();
            FocusStats.reload();
            CalendarEvents.reloadOwn();
        }
    }

    FileView {
        id: libraryView
        path: root.libraryPath
        onLoaded: {
            if (root.ready) return;
            try {
                const data = JSON.parse(libraryView.text());
                root.favorites = data.favorites ?? [];
                root.savedSearches = data.savedSearches ?? [];
                root.hiddenTags = data.hiddenTags ?? [];
                root.credits = data.credits ?? {};
                root.ready = true;
            } catch (error) {
                // Stay read-only so a damaged file isn't replaced with an empty library
                console.log("[ArtLibrary] Could not read library.json, changes won't be saved: " + error);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.ready = true;
        }
    }

    FileView {
        path: Quickshell.shellPath("assets/art-credits.json")
        onLoaded: {
            try {
                root.bundledCredits = JSON.parse(text());
            } catch (error) {
                console.log("[ArtLibrary] Could not read bundled credits: " + error);
            }
        }
    }

    // ---- Favorites ----

    function sameImage(a, b) {
        return a?.provider === b?.provider && String(a?.id) === String(b?.id);
    }

    function isFavorite(image) {
        return root.favorites.some(item => root.sameImage(item, image));
    }

    function toggleFavorite(image) {
        if (!root.ready || !image) return;
        root.favorites = root.isFavorite(image)
            ? root.favorites.filter(item => !root.sameImage(item, image))
            : [Object.assign({}, image), ...root.favorites];
        root.persist();
    }

    // Favorites follow the rating filter of the provider they came from
    function ratingAllowed(image) {
        if (image.provider === "Danbooru") {
            if (Booru.nsfwFilter) return true;
            return Booru.ratingGate ? image.rating === "g" : ["g", "s"].includes(image.rating);
        }
        if (image.rating === "s") return true;
        if (image.provider === "Wallhaven") return image.rating === "q" ? Wallhaven.puritySketchy : Wallhaven.purityNsfw;
        return Konachan.rating === "all" || Konachan.ratingTag === `rating:${image.rating}`;
    }

    // Response-like pages, so favorites can be shown with BooruResponse
    function favoritePages(providers) {
        const all = root.favorites.filter(item => providers.includes(item.provider));
        const shown = all.filter(item => root.ratingAllowed(item));
        const pages = [];
        for (let i = 0; i < shown.length; i += 20) {
            pages.push({ page: 0, images: shown.slice(i, i + 20), message: "", hasMore: false });
        }
        const filtered = all.length - shown.length;
        if (filtered > 0) {
            pages.push({ page: 0, images: [], message: Translation.tr("%1 hidden by the rating filter").arg(filtered), hasMore: false });
        }
        return pages;
    }

    // ---- Saved searches ----

    function saveSearch(provider, name, state) {
        if (!root.ready || !name) return;
        const key = JSON.stringify(state);
        if (root.savedSearches.some(item => item.provider === provider && JSON.stringify(item.state) === key)) return;
        root.savedSearches = [...root.savedSearches, { provider: provider, name: name, state: state }];
        root.persist();
    }

    function removeSearch(search) {
        root.savedSearches = root.savedSearches.filter(item => item !== search);
        root.persist();
    }

    // ---- Hidden tags ----

    function hideTags(text) {
        if (!root.ready) return;
        const next = root.hiddenTags.slice();
        for (const tag of String(text ?? "").toLowerCase().split(/[\s,]+/)) {
            const clean = tag.replace(/^-+/, "");
            if (clean.length > 0 && !next.includes(clean)) next.push(clean);
        }
        root.hiddenTags = next;
        root.persist();
    }

    function unhideTag(tag) {
        root.hiddenTags = root.hiddenTags.filter(item => item !== tag);
        root.persist();
    }

    function visibleImages(images) {
        const list = images ?? [];
        if (root.hiddenTags.length === 0) return list;
        return list.filter(image => {
            const tags = String(image.tags ?? "").toLowerCase().split(/\s+/);
            return !root.hiddenTags.some(tag => tags.includes(tag));
        });
    }

    // ---- Credits ----

    // Upscaled copies share the credit of the original
    function creditKey(path) {
        const name = String(path ?? "").split("/").pop();
        return name.replace(/\.[^.]+$/, "").replace(/_upsc(al|ay).*$/, "");
    }

    function creditFor(path) {
        const key = root.creditKey(path);
        return root.credits[key] ?? root.bundledCredits[key] ?? null;
    }

    function artistName(tag) {
        return String(tag ?? "").trim().split(/\s+/).filter(Boolean).map(name => name.replace(/_/g, " ")).join(", ");
    }

    function setCredit(path, credit) {
        if (!root.ready) return;
        const next = Object.assign({}, root.credits);
        next[root.creditKey(path)] = credit;
        root.credits = next;
        root.persist();
    }

    function recordCredit(path, image) {
        const credit = {
            artist: root.artistName(image.artist),
            source: Booru.getWorkingImageSource(image.art_source) || image.post_url || "",
            post: image.post_url || "",
        };
        root.setCredit(path, credit);
        if (image.provider !== "Wallhaven" || credit.artist.length > 0) return;

        // Wallhaven only lists the artist on the wallpaper's own page
        const xhr = new XMLHttpRequest();
        xhr.open("GET", `https://wallhaven.cc/api/v1/w/${encodeURIComponent(image.id)}`);
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200) return;
            try {
                const tags = JSON.parse(xhr.responseText)?.data?.tags ?? [];
                const artists = tags.filter(tag => tag.category === "Artists").map(tag => tag.name);
                if (artists.length > 0) root.setCredit(path, Object.assign({}, credit, { artist: artists.join(", ") }));
            } catch (error) {
                console.log("[ArtLibrary] Could not read Wallhaven details: " + error);
            }
        };
        xhr.setRequestHeader("User-Agent", Wallhaven.userAgent);
        xhr.send();
    }

    // ---- Downloads ----

    function imageUrl(image) {
        return image?.original_url ?? image?.file_url ?? image?.sample_url ?? image?.preview_url ?? "";
    }

    function fileName(url) {
        let name = String(url ?? "").split(/[?#]/)[0].split("/").pop();
        try {
            name = decodeURIComponent(name);
        } catch (error) {}
        return name.replace(/[\/\0]/g, "_").replace(/^\.+/, "") || "image";
    }

    function folder(image) {
        return image?.provider === Booru.providerName ? Directories.danbooruDownloads : Directories.wallpaperDownloads;
    }

    // options: apply (set as wallpaper), upscale, quiet (no notifications)
    function save(image, options = {}) {
        const url = root.imageUrl(image);
        if (url.length === 0) return;
        const flags = [];
        if (options.apply) flags.push("--apply");
        if (options.upscale) flags.push("--upscale");
        if (options.quiet) flags.push("--quiet");
        const proc = saveComponent.createObject(root, {
            image: image,
            command: ["bash", root.saveScriptPath, ...flags, "--", url, `${root.folder(image)}/${root.fileName(url)}`, Booru.userAgent],
        });
        root.savesRunning++;
        proc.running = true;
    }

    Component {
        id: saveComponent
        Process {
            id: saveProc
            property var image
            stdout: StdioCollector {
                id: saveOutput
            }
            onExited: (exitCode, exitStatus) => {
                root.savesRunning--;
                const path = saveOutput.text.trim().split("\n").pop();
                if (exitCode === 0 && path.length > 0) root.recordCredit(path, saveProc.image);
                saveProc.destroy();
            }
        }
    }
}
