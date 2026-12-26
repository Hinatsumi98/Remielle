pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Minimal Danbooru client for the sidebar.
 * ratio:16/9 ~rating:g ~rating:s are always fixed; the user may add any
 * additional Danbooru tags (including character tags).
 */
Singleton {
    id: root
    property Component booruResponseDataComponent: BooruResponseData {}

    signal responseFinished()

    readonly property string providerName: "Danbooru"
    readonly property string apiUrl: "https://danbooru.donmai.us/posts.json"
    readonly property string tagsApiUrl: "https://danbooru.donmai.us/tags.json"
    readonly property string fixedConstraints: "ratio:16/9 ~rating:g ~rating:s"

    property var extraTags: []
    property bool extraTagsReady: false
    readonly property bool queryReady: extraTagsReady
    readonly property string fixedQuery: {
        const parts = root.extraTags.concat([root.fixedConstraints]);
        return parts.filter(part => typeof part === "string" && part.length > 0).join(" ");
    }

    property var responses: []
    property int runningRequests: 0
    property int pendingPage: 0
    property int requestGeneration: 0

    property var tagSuggestions: []
    property bool loadingTagSuggestions: false
    property int tagSuggestionSerial: 0

    // Browser-like User-Agents get challenged by Danbooru's Cloudflare; use a descriptive one.
    readonly property string userAgent: "Remielle/1.0 (+https://github.com/Hinatsumi98/Remielle)"
    readonly property string failMessage: Translation.tr("Couldn't load Danbooru.\nCheck your connection and try again.")

    property string booruExtraTagsPath: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/remielle/booru-extra-tags`)

    IpcHandler {
        target: "booru"
        function refresh(): void {
            root.reload()
        }
    }

    FileView {
        id: booruExtraTagsView
        path: root.booruExtraTagsPath
        watchChanges: true
        onLoaded: root.acceptExtraTagsText(booruExtraTagsView.text(), false)
        onFileChanged: extraTagsReloadTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                root.acceptExtraTagsText("", false)
            }
        }
    }

    Timer {
        id: extraTagsReloadTimer
        interval: 100
        repeat: false
        onTriggered: booruExtraTagsView.reload()
    }

    Component.onCompleted: root.reload()

    function isFixedTag(token) {
        const lower = String(token || "").toLowerCase();
        return lower.startsWith("ratio:") || lower.includes("rating:");
    }

    function parseTags(text) {
        const result = [];
        for (const token of String(text || "").trim().split(/\s+/)) {
            if (!token || root.isFixedTag(token)) continue;
            if (!result.includes(token)) result.push(token);
        }
        return result;
    }

    function persistExtraTags(text) {
        const stateDir = FileUtils.trimFileProtocol(`${Directories.home}/.local/state/remielle`);
        const command = `mkdir -p '${StringUtils.shellSingleQuoteEscape(stateDir)}' && printf '%s' '${StringUtils.shellSingleQuoteEscape(text)}' > '${StringUtils.shellSingleQuoteEscape(root.booruExtraTagsPath)}'`;
        Quickshell.execDetached(["bash", "-c", command]);
    }

    function searchFromFirstPage() {
        root.requestGeneration++;
        root.runningRequests = 0;
        root.clearResponses();
        root.pendingPage = 1;
        root.dispatchPendingRequest();
    }

    function acceptExtraTagsText(text, persist = true, forceSearch = false) {
        const nextTags = root.parseTags(text);
        const changed = nextTags.join(" ") !== root.extraTags.join(" ");
        root.extraTags = nextTags;
        root.extraTagsReady = true;
        if (persist) root.persistExtraTags(nextTags.join(" "));
        if ((changed || forceSearch) && root.queryReady) {
            root.searchFromFirstPage();
        } else {
            root.dispatchPendingRequest();
        }
    }

    function setExtraTagsText(text, forceSearch = false) {
        root.acceptExtraTagsText(text, true, forceSearch);
    }

    function addExtraTag(tag) {
        const clean = root.parseTags(tag);
        if (clean.length === 0) return;
        const next = root.extraTags.slice();
        for (const item of clean) {
            if (!next.includes(item)) next.push(item);
        }
        root.acceptExtraTagsText(next.join(" "), true);
    }

    function removeExtraTag(tag) {
        root.acceptExtraTagsText(root.extraTags.filter(item => item !== tag).join(" "), true);
    }

    function categoryName(category) {
        switch (category) {
            case 1: return "artist";
            case 3: return "copyright";
            case 4: return "character";
            case 5: return "meta";
            default: return "general";
        }
    }

    function loadTagSuggestions(text) {
        const tokens = String(text || "").trim().split(/\s+/).filter(token => token.length > 0);
        let term = tokens.length > 0 ? tokens[tokens.length - 1] : "";
        term = term.replace(/^[-~]+/, "");
        if (term.toLowerCase().startsWith("ratio:") || term.toLowerCase().includes("rating:")) {
            root.tagSuggestionSerial++;
            root.loadingTagSuggestions = false;
            root.tagSuggestions = [];
            return;
        }

        const serial = ++root.tagSuggestionSerial;
        root.loadingTagSuggestions = true;
        const searchPart = term.length > 0
            ? `search[name_matches]=${encodeURIComponent(term + "*")}&search[order]=count`
            : `search[order]=count`;
        const url = `${root.tagsApiUrl}?${searchPart}&limit=12`;

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (serial !== root.tagSuggestionSerial) return;
            root.loadingTagSuggestions = false;
            if (xhr.status !== 200) {
                root.tagSuggestions = [];
                return;
            }
            try {
                const items = JSON.parse(xhr.responseText);
                root.tagSuggestions = items.map(item => ({
                    "name": item.name,
                    "post_count": item.post_count ?? 0,
                    "category": item.category ?? 0,
                    "category_name": root.categoryName(item.category ?? 0),
                }));
            } catch (error) {
                console.log("[Booru] Failed to parse tag suggestions: " + error);
                root.tagSuggestions = [];
            }
        };
        try {
            xhr.setRequestHeader("User-Agent", root.userAgent);
        } catch (error) {
            console.log("Could not set User-Agent:", error);
        }
        try {
            xhr.send();
        } catch (error) {
            console.log("[Booru] Tag request failed: " + error);
            if (serial === root.tagSuggestionSerial) {
                root.loadingTagSuggestions = false;
                root.tagSuggestions = [];
            }
        }
    }

    function clearTagSuggestions() {
        root.tagSuggestionSerial++;
        root.loadingTagSuggestions = false;
        root.tagSuggestions = [];
    }

    function dispatchPendingRequest() {
        if (!root.queryReady || root.pendingPage <= 0 || root.runningRequests > 0) return
        const page = root.pendingPage
        root.pendingPage = 0
        root.makeRequest(page)
    }

    function getWorkingImageSource(url) {
        if (url?.includes("pximg.net")) {
            return `https://www.pixiv.net/en/artworks/${url.substring(url.lastIndexOf("/") + 1).replace(/_p\d+\.(png|jpg|jpeg|gif)$/, "")}`;
        }
        return url;
    }

    function clearResponses() {
        responses = [];
    }

    function reload() {
        root.requestGeneration++;
        root.runningRequests = 0;
        root.clearResponses();
        root.extraTagsReady = false;
        root.pendingPage = 1;
        booruExtraTagsView.reload();
    }

    function constructRequestUrl(page = 1) {
        const limit = Config.options?.sidebar?.booru?.limit ?? 20;
        return `${root.apiUrl}?tags=${encodeURIComponent(root.fixedQuery)}&limit=${limit}&page=${page}`;
    }

    function makeRequest(page = 1) {
        if (!root.queryReady) {
            root.pendingPage = page
            if (!root.extraTagsReady) booruExtraTagsView.reload()
            return
        }
        if (root.runningRequests > 0) {
            root.pendingPage = page
            return
        }

        const url = root.constructRequestUrl(page);
        console.log("[Booru] Making request to " + url);

        const generation = root.requestGeneration;
        const newResponse = root.booruResponseDataComponent.createObject(null, {
            "page": page,
            "images": [],
            "message": ""
        });

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (generation !== root.requestGeneration) return;

            if (xhr.status === 200) {
                try {
                    const items = JSON.parse(xhr.responseText);
                    const images = items.map(item => {
                        const width = item.image_width || 16;
                        const height = item.image_height || 9;
                        const originalUrl = item.file_url ?? item.large_file_url ?? item.preview_file_url;
                        const postUrl = `https://danbooru.donmai.us/posts/${item.id}`;
                        return {
                            "id": item.id,
                            "width": width,
                            "height": height,
                            "aspect_ratio": width / height,
                            "tags": item.tag_string ?? "",
                            "rating": item.rating,
                            "is_nsfw": item.rating !== "s" && item.rating !== "g",
                            "md5": item.md5,
                            "preview_url": item.preview_file_url ?? item.large_file_url ?? originalUrl,
                            "sample_url": originalUrl,
                            "original_url": originalUrl,
                            "file_url": originalUrl,
                            "file_ext": item.file_ext,
                            "post_url": postUrl,
                            "source": postUrl,
                        };
                    });
                    newResponse.images = images;
                    newResponse.message = images.length > 0 ? "" : Translation.tr("No results found.");
                } catch (e) {
                    console.log("[Booru] Failed to parse response: " + e);
                    newResponse.message = root.failMessage;
                }
            } else {
                console.log("[Booru] Request failed with status: " + xhr.status);
                newResponse.message = root.failMessage;
            }

            root.runningRequests = Math.max(0, root.runningRequests - 1);
            root.responses = [...root.responses, newResponse];
            root.responseFinished();
            root.dispatchPendingRequest();
        };

        try {
            // Danbooru requires a User-Agent header
            xhr.setRequestHeader("User-Agent", root.userAgent);
        } catch (error) {
            console.log("Could not set User-Agent:", error);
        }

        root.runningRequests++;
        try {
            xhr.send();
        } catch (error) {
            if (generation !== root.requestGeneration) return;
            console.log("[Booru] Request failed: " + error);
            root.runningRequests = Math.max(0, root.runningRequests - 1);
            newResponse.message = root.failMessage;
            root.responses = [...root.responses, newResponse];
            root.responseFinished();
            root.dispatchPendingRequest();
        }
    }
}
