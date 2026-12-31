pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Konachan (Moebooru) API client for the sidebar wallpaper tab.
 * Search tags and filters are sent as Moebooru metatags.
 */
Singleton {
    id: root
    property Component responseDataComponent: BooruResponseData {}

    signal responseFinished()

    readonly property string providerName: "Konachan"
    readonly property string apiUrl: "https://konachan.com/post.json"
    readonly property string userAgent: "ii-hina/1.0 (+https://github.com/Hinatsumi98/ii-hina)"
    readonly property string failMessage: Translation.tr("Couldn't load Konachan.\n\nCheck your connection and try again.")

    readonly property int pageLimit: 20
    readonly property var ratioOptions: [
        "16x9", "16x10", "21x9", "4x3", "3x2"
    ]

    // Query and toggleable filters
    property string query: ""
    property string rating: "safe" // all, safe, questionable, explicit
    property string sorting: "date_desc" // date_desc, date_asc, score_desc, score_asc, random
    property int minScore: 0
    property string minResolution: ""
    property string ratio: ""

    readonly property string ratingTag: {
        if (root.rating === "safe") return "rating:s";
        if (root.rating === "questionable") return "rating:q";
        if (root.rating === "explicit") return "rating:e";
        return "";
    }

    readonly property string sortingTag: {
        if (root.sorting === "date_asc") return "order:id";
        if (root.sorting === "score_desc") return "order:score";
        if (root.sorting === "score_asc") return "order:score_asc";
        if (root.sorting === "random") return "order:random";
        return "order:date";
    }

    readonly property string effectiveQueryString: {
        const parts = [];
        const userQuery = String(root.query ?? "").trim();
        if (userQuery.length > 0) parts.push(userQuery);
        if (root.ratingTag.length > 0) parts.push(root.ratingTag);
        parts.push(root.sortingTag);
        if (root.minScore > 0) parts.push(`score:>=${root.minScore}`);
        if (root.minResolution.length > 0) {
            const sizes = root.minResolution.split("x");
            if (sizes.length === 2) {
                parts.push(`width:>=${sizes[0]}`);
                parts.push(`height:>=${sizes[1]}`);
            }
        }
        if (root.ratio.length > 0) {
            parts.push(`ratio:${root.ratio.replace("x", ":")}`);
        }
        return parts.join(" ");
    }

    readonly property bool filtersActive: {
        return root.rating !== "safe"
            || root.sorting !== "date_desc"
            || root.minScore > 0
            || root.minResolution.length > 0
            || root.ratio.length > 0;
    }

    property var responses: []
    property int runningRequests: 0
    property int pendingPage: 0
    property int requestGeneration: 0

    IpcHandler {
        target: "konachan"
        function refresh(): void {
            root.reload()
        }
    }

    function clearResponses() {
        root.responses = [];
    }

    function searchFromFirstPage() {
        root.requestGeneration++;
        root.runningRequests = 0;
        root.clearResponses();
        root.pendingPage = 1;
        root.dispatchPendingRequest();
    }

    function reload() {
        root.searchFromFirstPage();
    }

    function setQuery(text) {
        const next = String(text ?? "").trim();
        if (next === root.query) return;
        root.query = next;
        root.searchFromFirstPage();
    }

    function setRating(value) {
        if (root.rating === value) return;
        root.rating = value;
        root.searchFromFirstPage();
    }

    function setSorting(value) {
        if (root.sorting === value) return;
        root.sorting = value;
        root.searchFromFirstPage();
    }

    function setMinScore(value) {
        const next = Math.max(0, Number(value) || 0);
        if (root.minScore === next) return;
        root.minScore = next;
        root.searchFromFirstPage();
    }

    function setMinResolution(value) {
        const next = value === root.minResolution ? "" : value;
        if (next === root.minResolution) return;
        root.minResolution = next;
        root.searchFromFirstPage();
    }

    function setRatio(value) {
        const next = value === root.ratio ? "" : value;
        if (next === root.ratio) return;
        root.ratio = next;
        root.searchFromFirstPage();
    }

    function resetFilters() {
        root.rating = "safe";
        root.sorting = "date_desc";
        root.minScore = 0;
        root.minResolution = "";
        root.ratio = "";
        root.searchFromFirstPage();
    }

    readonly property list<string> searchProperties: ["query", "rating", "sorting", "minScore", "minResolution", "ratio"]

    function searchState() {
        const state = {};
        for (const name of root.searchProperties) state[name] = root[name];
        return state;
    }

    // The query, then whatever sets this search apart
    function searchName() {
        const parts = [root.query];
        if (root.rating !== "safe") parts.push(root.rating);
        if (root.sorting !== "date_desc") parts.push(root.sorting.replace("_", " "));
        if (root.minScore > 0) parts.push(`${root.minScore}+`);
        if (root.minResolution.length > 0) parts.push(`${root.minResolution}+`);
        if (root.ratio.length > 0) parts.push(root.ratio.replace("x", ":"));
        return parts.filter(Boolean).join(" · ");
    }

    function applySearchState(state) {
        for (const name of root.searchProperties) {
            if (state[name] !== undefined) root[name] = state[name];
        }
        root.searchFromFirstPage();
    }

    function dispatchPendingRequest() {
        if (root.pendingPage <= 0 || root.runningRequests > 0) return;
        const page = root.pendingPage;
        root.pendingPage = 0;
        root.makeRequest(page);
    }

    function constructRequestUrl(page = 1) {
        const params = [
            `tags=${encodeURIComponent(root.effectiveQueryString)}`,
            `limit=${root.pageLimit}`,
            `page=${page}`
        ];
        return `${root.apiUrl}?${params.join("&")}`;
    }

    function makeRequest(page = 1) {
        if (root.runningRequests > 0) {
            root.pendingPage = page;
            return;
        }

        const url = root.constructRequestUrl(page);
        console.log("[Konachan] Making request to " + url);

        const generation = root.requestGeneration;
        const newResponse = root.responseDataComponent.createObject(null, {
            "page": page,
            "images": [],
            "message": "",
            "hasMore": true
        });

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (generation !== root.requestGeneration) return;

            if (xhr.status === 200) {
                try {
                    const items = JSON.parse(xhr.responseText);
                    const list = Array.isArray(items) ? items : [];
                    const images = list.map(item => {
                        const width = item.width || item.sample_width || 16;
                        const height = item.height || item.sample_height || 9;
                        const originalUrl = item.file_url
                            ?? item.sample_url
                            ?? item.jpeg_url
                            ?? item.preview_url
                            ?? "";
                        const previewUrl = item.sample_url
                            ?? item.jpeg_url
                            ?? item.preview_url
                            ?? originalUrl;
                        const postUrl = `https://konachan.com/post/show/${item.id}`;
                        const rating = String(item.rating ?? "s");
                        const tags = String(item.tags ?? "");
                        const tooltipParts = [];
                        if (tags.length > 0) tooltipParts.push(tags);
                        if (width > 0 && height > 0) tooltipParts.push(`${width}x${height}`);
                        if (item.score !== undefined) tooltipParts.push(`Score ${item.score}`);
                        tooltipParts.push(`Rating ${rating}`);
                        return {
                            "provider": root.providerName,
                            "id": item.id,
                            "art_source": item.source ?? "",
                            "width": width,
                            "height": height,
                            "aspect_ratio": width / height,
                            "tags": tags,
                            "tooltip": tooltipParts.join(" · "),
                            "rating": rating,
                            "is_nsfw": rating !== "s",
                            "md5": item.md5 ?? item.id,
                            "preview_url": previewUrl,
                            "sample_url": previewUrl,
                            "original_url": originalUrl,
                            "file_url": originalUrl,
                            "file_ext": item.file_ext ?? "jpg",
                            "post_url": postUrl,
                            "source": item.source || postUrl,
                            "resolution": `${width}x${height}`,
                            "score": item.score ?? 0,
                        };
                    });
                    newResponse.images = images;
                    newResponse.hasMore = images.length >= root.pageLimit;
                    newResponse.message = images.length > 0 ? "" : Translation.tr("No results found.");
                } catch (e) {
                    console.log("[Konachan] Failed to parse response: " + e);
                    newResponse.message = root.failMessage;
                    newResponse.hasMore = false;
                }
            } else {
                console.log("[Konachan] Request failed with status: " + xhr.status);
                if (xhr.status === 429) {
                    newResponse.message = Translation.tr("Konachan rate limit reached.\n\nWait a moment and try again.");
                } else {
                    newResponse.message = root.failMessage;
                }
                newResponse.hasMore = false;
            }

            root.runningRequests = Math.max(0, root.runningRequests - 1);
            root.responses = [...root.responses, newResponse];
            root.responseFinished();
            root.dispatchPendingRequest();
        };

        try {
            xhr.setRequestHeader("User-Agent", root.userAgent);
        } catch (error) {
            console.log("Could not set User-Agent:", error);
        }

        root.runningRequests++;
        try {
            xhr.send();
        } catch (error) {
            if (generation !== root.requestGeneration) return;
            console.log("[Konachan] Request failed: " + error);
            root.runningRequests = Math.max(0, root.runningRequests - 1);
            newResponse.message = root.failMessage;
            newResponse.hasMore = false;
            root.responses = [...root.responses, newResponse];
            root.responseFinished();
            root.dispatchPendingRequest();
        }
    }
}
