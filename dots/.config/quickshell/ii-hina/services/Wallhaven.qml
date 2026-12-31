pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.functions
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Wallhaven API client for the sidebar wallpaper tab.
 * Every Wallhaven search filter is exposed as a toggleable option.
 */
Singleton {
    id: root
    property Component responseDataComponent: BooruResponseData {}

    signal responseFinished()

    readonly property string providerName: "Wallhaven"
    readonly property string apiUrl: "https://wallhaven.cc/api/v1/search"
    readonly property string userAgent: "ii-hina/1.0 (+https://github.com/Hinatsumi98/ii-hina)"
    readonly property string failMessage: Translation.tr("Couldn't load Wallhaven.\n\nCheck your connection and try again.")

    readonly property var ratioOptions: [
        "16x9", "16x10", "21x9", "32x9", "48x9",
        "4x3", "5x4", "3x2", "1x1",
        "9x16", "10x16", "9x18"
    ]
    readonly property var colorOptions: [
        "660000", "990000", "cc0000", "cc3333", "ea4c88", "993399", "663399", "333399",
        "0066cc", "0099cc", "66cccc", "77cc33", "669900", "336600", "666600", "999900",
        "cccc33", "ffff00", "ffcc33", "ff9900", "ff6600", "cc6633", "996633", "663300",
        "000000", "999999", "cccccc", "ffffff", "424153"
    ]

    // Query and toggleable filters
    property string query: ""
    property bool categoryGeneral: true
    property bool categoryAnime: true
    property bool categoryPeople: true
    property bool puritySfw: true
    property bool puritySketchy: false
    property bool purityNsfw: false
    property string sorting: "date_added"
    property string order: "desc"
    property string topRange: "1M"
    property var ratios: []
    property var resolutions: []
    property string atleast: ""
    property var colors: []

    readonly property string categoriesMask: `${root.categoryGeneral ? 1 : 0}${root.categoryAnime ? 1 : 0}${root.categoryPeople ? 1 : 0}`
    readonly property string purityMask: `${root.puritySfw ? 1 : 0}${root.puritySketchy ? 1 : 0}${root.purityNsfw ? 1 : 0}`
    readonly property bool filtersActive: {
        return !root.categoryGeneral || !root.categoryAnime || !root.categoryPeople
            || !root.puritySfw || root.puritySketchy || root.purityNsfw
            || root.sorting !== "date_added" || root.order !== "desc" || root.topRange !== "1M"
            || root.ratios.length > 0 || root.resolutions.length > 0
            || root.atleast.length > 0 || root.colors.length > 0;
    }

    property var responses: []
    property int runningRequests: 0
    property int pendingPage: 0
    property int requestGeneration: 0
    property string seed: ""

    IpcHandler {
        target: "wallhaven"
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
        root.seed = "";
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

    function toggleCategory(name) {
        if (name === "general") root.categoryGeneral = !root.categoryGeneral;
        else if (name === "anime") root.categoryAnime = !root.categoryAnime;
        else if (name === "people") root.categoryPeople = !root.categoryPeople;
        root.searchFromFirstPage();
    }

    function togglePurity(name) {
        if (name === "sfw") root.puritySfw = !root.puritySfw;
        else if (name === "sketchy") root.puritySketchy = !root.puritySketchy;
        else if (name === "nsfw") root.purityNsfw = !root.purityNsfw;
        root.searchFromFirstPage();
    }

    function setSorting(value) {
        if (root.sorting === value) return;
        root.sorting = value;
        root.searchFromFirstPage();
    }

    function setOrder(value) {
        if (root.order === value) return;
        root.order = value;
        root.searchFromFirstPage();
    }

    function setTopRange(value) {
        if (root.topRange === value) return;
        root.topRange = value;
        root.searchFromFirstPage();
    }

    function toggleRatio(value) {
        const index = root.ratios.indexOf(value);
        root.ratios = index >= 0
            ? root.ratios.filter(item => item !== value)
            : [...root.ratios, value];
        root.searchFromFirstPage();
    }

    function setAtleast(value) {
        const next = value === root.atleast ? "" : value;
        if (next === root.atleast) return;
        root.atleast = next;
        if (next.length > 0) root.resolutions = [];
        root.searchFromFirstPage();
    }

    function toggleResolution(value) {
        const index = root.resolutions.indexOf(value);
        root.resolutions = index >= 0
            ? root.resolutions.filter(item => item !== value)
            : [...root.resolutions, value];
        if (root.resolutions.length > 0) root.atleast = "";
        root.searchFromFirstPage();
    }

    function addResolution(text) {
        const value = String(text ?? "").trim().toLowerCase()
            .replace(/\s+/g, "").replace(/×/g, "x");
        if (!/^\d{3,5}x\d{3,5}$/.test(value)) return false;
        if (!root.resolutions.includes(value)) {
            root.resolutions = [...root.resolutions, value];
            root.atleast = "";
            root.searchFromFirstPage();
        }
        return true;
    }

    function toggleColor(value) {
        const index = root.colors.indexOf(value);
        root.colors = index >= 0
            ? root.colors.filter(item => item !== value)
            : [...root.colors, value];
        root.searchFromFirstPage();
    }

    function resetFilters() {
        root.categoryGeneral = true;
        root.categoryAnime = true;
        root.categoryPeople = true;
        root.puritySfw = true;
        root.puritySketchy = false;
        root.purityNsfw = false;
        root.sorting = "date_added";
        root.order = "desc";
        root.topRange = "1M";
        root.ratios = [];
        root.resolutions = [];
        root.atleast = "";
        root.colors = [];
        root.searchFromFirstPage();
    }

    readonly property list<string> searchProperties: [
        "query", "categoryGeneral", "categoryAnime", "categoryPeople", "puritySfw", "puritySketchy", "purityNsfw",
        "sorting", "order", "topRange", "ratios", "resolutions", "atleast", "colors"
    ]

    function searchState() {
        const state = {};
        for (const name of root.searchProperties) state[name] = root[name];
        return state;
    }

    // The query, then whatever sets this search apart
    function searchName() {
        const parts = [root.query];
        if (root.sorting !== "date_added") parts.push(root.sorting === "toplist" ? `${root.sorting} ${root.topRange}` : root.sorting);
        parts.push(...root.ratios.map(ratio => ratio.replace("x", ":")), ...root.resolutions);
        if (root.atleast.length > 0) parts.push(`${root.atleast}+`);
        parts.push(...root.colors.map(color => `#${color}`));
        if (parts.filter(Boolean).length === 0 && root.filtersActive) parts.push(Translation.tr("Filtered"));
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
        const params = [];
        if (root.query.length > 0) params.push(`q=${encodeURIComponent(root.query)}`);
        params.push(`categories=${root.categoriesMask}`);
        params.push(`purity=${root.purityMask}`);
        const effectiveSorting = (root.sorting === "relevance" && root.query.length === 0)
            ? "date_added"
            : root.sorting;
        params.push(`sorting=${encodeURIComponent(effectiveSorting)}`);
        params.push(`order=${encodeURIComponent(root.order)}`);
        if (effectiveSorting === "toplist") params.push(`topRange=${encodeURIComponent(root.topRange)}`);
        if (root.atleast.length > 0) params.push(`atleast=${encodeURIComponent(root.atleast)}`);
        if (root.resolutions.length > 0) params.push(`resolutions=${encodeURIComponent(root.resolutions.join(","))}`);
        if (root.ratios.length > 0) params.push(`ratios=${encodeURIComponent(root.ratios.join(","))}`);
        if (root.colors.length > 0) params.push(`colors=${encodeURIComponent(root.colors.join(","))}`);
        params.push(`page=${page}`);
        if (effectiveSorting === "random" && page > 1 && root.seed.length > 0) {
            params.push(`seed=${encodeURIComponent(root.seed)}`);
        }
        return `${root.apiUrl}?${params.join("&")}`;
    }

    function pushEmptyFilterMessage(message) {
        const newResponse = root.responseDataComponent.createObject(null, {
            "page": 0,
            "images": [],
            "message": message,
            "hasMore": false
        });
        root.responses = [...root.responses, newResponse];
        root.responseFinished();
    }

    function makeRequest(page = 1) {
        if (root.runningRequests > 0) {
            root.pendingPage = page;
            return;
        }
        if (root.categoriesMask === "000") {
            root.pushEmptyFilterMessage(Translation.tr("Select at least one category."));
            return;
        }
        if (root.purityMask === "000") {
            root.pushEmptyFilterMessage(Translation.tr("Select at least one purity."));
            return;
        }

        const url = root.constructRequestUrl(page);
        console.log("[Wallhaven] Making request to " + url);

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
                    const payload = JSON.parse(xhr.responseText);
                    const items = Array.isArray(payload?.data) ? payload.data : [];
                    const meta = payload?.meta ?? {};
                    if (meta.seed) root.seed = String(meta.seed);
                    const images = items.map(item => {
                        const width = item.dimension_x || 16;
                        const height = item.dimension_y || 9;
                        const originalUrl = item.path
                            ?? item.thumbs?.original
                            ?? item.thumbs?.large
                            ?? item.thumbs?.small
                            ?? "";
                        const previewUrl = item.thumbs?.large
                            ?? item.thumbs?.original
                            ?? item.thumbs?.small
                            ?? originalUrl;
                        const postUrl = item.url ?? `https://wallhaven.cc/w/${item.id}`;
                        const fileType = String(item.file_type ?? "");
                        const extFromType = fileType.includes("/")
                            ? fileType.substring(fileType.lastIndexOf("/") + 1)
                            : "";
                        const pathWithoutQuery = String(originalUrl).split("?")[0];
                        const extFromPath = pathWithoutQuery.includes(".")
                            ? pathWithoutQuery.substring(pathWithoutQuery.lastIndexOf(".") + 1)
                            : "";
                        const fileExt = extFromType || (extFromPath.length <= 5 ? extFromPath : "jpg") || "jpg";
                        const tags = Array.isArray(item.tags)
                            ? item.tags.map(tag => typeof tag === "string" ? tag : (tag?.name ?? "")).filter(Boolean).join(" ")
                            : "";
                        const tooltipParts = [];
                        if (tags.length > 0) tooltipParts.push(tags);
                        if (item.resolution) tooltipParts.push(item.resolution);
                        if (item.category) tooltipParts.push(item.category);
                        if (item.purity) tooltipParts.push(item.purity);
                        return {
                            "provider": root.providerName,
                            "id": item.id,
                            "art_source": item.source ?? "",
                            "width": width,
                            "height": height,
                            "aspect_ratio": width / height,
                            "tags": tags,
                            "tooltip": tooltipParts.join(" · "),
                            "rating": item.purity === "sfw" ? "s" : (item.purity === "sketchy" ? "q" : "e"),
                            "is_nsfw": item.purity !== "sfw",
                            "md5": item.id,
                            "preview_url": previewUrl,
                            "sample_url": originalUrl,
                            "original_url": originalUrl,
                            "file_url": originalUrl,
                            "file_ext": fileExt,
                            "post_url": postUrl,
                            "source": item.source || postUrl,
                            "resolution": item.resolution ?? `${width}x${height}`,
                            "views": item.views ?? 0,
                            "favorites": item.favorites ?? 0,
                        };
                    });
                    newResponse.images = images;
                    const currentPage = Number(meta?.current_page ?? page);
                    const lastPage = Number(meta?.last_page ?? currentPage);
                    newResponse.hasMore = images.length > 0 && currentPage < lastPage;
                    if (images.length > 0) {
                        newResponse.message = "";
                    } else if (root.purityNsfw) {
                        newResponse.message = Translation.tr("No results found.\n\nWallhaven needs its own API key for NSFW results.");
                    } else {
                        newResponse.message = Translation.tr("No results found.");
                    }
                } catch (e) {
                    console.log("[Wallhaven] Failed to parse response: " + e);
                    newResponse.message = root.failMessage;
                    newResponse.hasMore = false;
                }
            } else {
                console.log("[Wallhaven] Request failed with status: " + xhr.status);
                let serverMessage = "";
                try {
                    const payload = JSON.parse(xhr.responseText);
                    serverMessage = String(payload?.error ?? payload?.message ?? "");
                } catch (e) {}
                if (xhr.status === 401) {
                    newResponse.message = Translation.tr("Wallhaven rejected the request.\n\nCheck your filters and try again.");
                } else if (xhr.status === 429) {
                    newResponse.message = Translation.tr("Wallhaven rate limit reached.\n\nWait a moment and try again.");
                } else {
                    newResponse.message = serverMessage.length > 0
                        ? `${root.failMessage}\n\n${serverMessage}`
                        : root.failMessage;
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
            console.log("[Wallhaven] Request failed: " + error);
            root.runningRequests = Math.max(0, root.runningRequests - 1);
            newResponse.message = root.failMessage;
            newResponse.hasMore = false;
            root.responses = [...root.responses, newResponse];
            root.responseFinished();
            root.dispatchPendingRequest();
        }
    }
}
