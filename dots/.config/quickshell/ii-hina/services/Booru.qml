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
 * All search tags are user-provided so any Danbooru query (including character,
 * ratio, and rating tags) can be searched. The SFW/NSFW filter adds
 * `rating:g,s` for SFW (or `rating:g` when the settings rating gate is on) and
 * leaves the query unrestricted for NSFW (all ratings). An optional account
 * connected via /api raises the tag limit (member: 3 tags, Gold+: unlimited).
 */
Singleton {
    id: root
    property Component booruResponseDataComponent: BooruResponseData {}

    signal responseFinished()

    readonly property string providerName: "Danbooru"
    readonly property string apiUrl: "https://danbooru.donmai.us/posts.json"
    readonly property string tagsApiUrl: "https://danbooru.donmai.us/tags.json"

    property var extraTags: []
    property bool extraTagsReady: false
    readonly property bool queryReady: extraTagsReady
    readonly property string queryString: root.extraTags.join(" ")
    readonly property bool nsfwFilter: Config.options?.sidebar?.booru?.nsfw ?? false
    readonly property bool ratingGate: Config.options?.sidebar?.booru?.ratingGate ?? false
    onRatingGateChanged: {
        if (root.queryReady) root.searchFromFirstPage();
    }
    // Danbooru combines comma-separated rating values as an OR search.
    readonly property string effectiveQueryString: {
        const tags = root.extraTags.slice();
        if (!root.nsfwFilter) tags.push(root.ratingGate ? "rating:g" : "rating:g,s");
        return tags.join(" ");
    }

    property var responses: []
    property int runningRequests: 0
    property int pendingPage: 0
    property int requestGeneration: 0

    property var tagSuggestions: []
    property bool loadingTagSuggestions: false
    property int tagSuggestionSerial: 0

    // Browser-like User-Agents get challenged by Danbooru's Cloudflare; use a descriptive one.
    readonly property string userAgent: "ii-hina/1.0 (+https://github.com/Hinatsumi98/ii-hina)"
    readonly property string failMessage: Translation.tr("Couldn't load Danbooru.\n\nCheck your connection and try again.")

    property string booruExtraTagsPath: FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina/booru-extra-tags`)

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

    Connections {
        target: ApiKeys
        function onLoadedChanged() {
            if (ApiKeys.loaded) Qt.callLater(() => root.dispatchPendingRequest());
        }
        function onDanbooruCredentialsChanged() {
            if (root.queryReady) root.searchFromFirstPage();
        }
    }

    Component.onCompleted: root.reload()

    function parseTags(text) {
        const result = [];
        for (const token of String(text || "").trim().split(/\s+/)) {
            if (!token) continue;
            if (!result.includes(token)) result.push(token);
        }
        return result;
    }

    function sanitizedUrl(url) {
        return String(url ?? "").replace(/([?&](?:api_key|apikey|login)=)[^&]*/gi, "$1***");
    }

    function persistExtraTags(text) {
        const stateDir = FileUtils.trimFileProtocol(`${Directories.home}/.local/state/ii-hina`);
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

    function setNsfwFilter(enabled) {
        const next = Boolean(enabled);
        if (next === root.nsfwFilter) return;
        Config.options.sidebar.booru.nsfw = next;
        if (root.queryReady) root.searchFromFirstPage();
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

    function searchState() {
        return { tags: root.extraTags.slice(), nsfw: root.nsfwFilter };
    }

    function searchName() {
        return root.extraTags.join(" ");
    }

    function applySearchState(state) {
        Config.options.sidebar.booru.nsfw = state.nsfw ?? false;
        root.acceptExtraTagsText((state.tags ?? []).join(" "), true, true);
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
        let url = `${root.apiUrl}?tags=${encodeURIComponent(root.effectiveQueryString)}&limit=${limit}&page=${page}`;
        if (ApiKeys.danbooruConnected) {
            url += `&login=${encodeURIComponent(ApiKeys.danbooruLogin)}&api_key=${encodeURIComponent(ApiKeys.danbooruApiKey)}`;
        }
        return url;
    }

    function makeRequest(page = 1) {
        if (!root.queryReady || !ApiKeys.loaded) {
            root.pendingPage = page
            if (!root.extraTagsReady) booruExtraTagsView.reload()
            return
        }
        if (root.runningRequests > 0) {
            root.pendingPage = page
            return
        }

        const url = root.constructRequestUrl(page);
        console.log("[Booru] Making request to " + root.sanitizedUrl(url));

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
                            "provider": root.providerName,
                            "id": item.id,
                            "artist": item.tag_string_artist ?? "",
                            "art_source": item.source ?? "",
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
                let serverMessage = "";
                let errorCode = "";
                try {
                    const payload = JSON.parse(xhr.responseText);
                    serverMessage = String(payload?.message ?? payload?.error ?? "");
                    errorCode = String(payload?.error ?? "");
                } catch (e) {}
                if (errorCode === "PostQuery::TagLimitError" || /tag limit/i.test(serverMessage)) {
                    const tagLimitDetail = serverMessage.length > 0
                        ? serverMessage
                        : Translation.tr("You cannot search for more than 2 tags at a time.");
                    newResponse.message = Translation.tr("%1\n\nConnect a Danbooru account with /api in the search bar (members can search 3 tags, Gold+ unlimited).")
                        .arg(tagLimitDetail);
                } else if (xhr.status === 401) {
                    newResponse.message = Translation.tr("Danbooru rejected the API credentials.\n\nReconnect your account with /api in the search bar.");
                } else {
                    newResponse.message = serverMessage.length > 0
                        ? `${root.failMessage}\n\n${serverMessage}`
                        : root.failMessage;
                }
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
