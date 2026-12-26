pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import qs.services
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * Minimal Danbooru client for the sidebar.
 * The fixed search follows the active theme in theme-switcher/current.
 */
Singleton {
    id: root
    property Component booruResponseDataComponent: BooruResponseData {}

    signal responseFinished()

    property string fixedQuery: "remielle_dan ratio:16/9 ~rating:s ~rating:g"
    readonly property string providerName: "Danbooru"
    readonly property string apiUrl: "https://danbooru.donmai.us/posts.json"

    property var responses: []
    property int runningRequests: 0

    // Browser-like User-Agents get challenged by Danbooru's Cloudflare; use a descriptive one.
    readonly property string userAgent: "Remielle/1.0 (+https://github.com/Hinatsumi98/Remielle)"
    readonly property string failMessage: Translation.tr("Couldn't load Danbooru.\nCheck your connection and try again.")

    property string themeStatePath: `${Directories.home}/.local/state/theme-switcher/current`
    property string booruQueryPath: `${Directories.home}/.local/state/theme-switcher/booru-query`

    IpcHandler {
        target: "booru"
        function refresh(): void {
            themeStateView.reload()
            booruQueryView.reload()
            clearResponses()
            makeRequest(1)
        }
    }

    FileView {
        id: booruQueryView
        path: root.booruQueryPath
        watchChanges: true
        onLoaded: {
            const query = booruQueryView.text().trim()
            if (query.length > 0) {
                root.fixedQuery = query
                root.clearResponses()
                if (!root.runningRequests) root.makeRequest(1)
            }
        }
        onFileChanged: booruReloadTimer.restart()
    }

    Timer {
        id: booruReloadTimer
        interval: 100
        repeat: false
        onTriggered: booruQueryView.reload()
    }

    FileView {
        id: themeStateView
        path: root.themeStatePath
        watchChanges: true
        onLoaded: root.updateThemeQuery(themeStateView.text())
        onFileChanged: reloadTimer.restart()
    }

    Timer {
        id: reloadTimer
        interval: 100
        repeat: false
        onTriggered: themeStateView.reload()
    }

    function updateThemeQuery(stateText) {
        const theme = stateText.trim()
        let nextQuery = "remielle_dan ratio:16/9 ~rating:s ~rating:g"
        if (theme === "anastasya") {
            nextQuery = "anastasya_(genshin_impact) ratio:16/9 ~rating:s ~rating:g"
        } else if (theme === "hina") {
            nextQuery = "hina_(blue_archive) ratio:16/9 ~rating:s ~rating:g"
        }
        if (root.fixedQuery !== nextQuery) {
            root.fixedQuery = nextQuery
            root.clearResponses()
            if (!root.runningRequests) root.makeRequest(1)
        }
    }

    Component.onCompleted: themeStateView.reload()

    Connections {
        target: Config
        function onReadyChanged() {
            if (Config.ready) themeStateView.reload()
        }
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
        themeStateView.reload()
        booruQueryView.reload()
        if (root.runningRequests > 0) return;
        root.clearResponses();
        root.makeRequest(1);
    }

    function constructRequestUrl(page = 1) {
        const limit = Config.options?.sidebar?.booru?.limit ?? 20;
        let query = booruQueryView.text().trim()
        if (query.length === 0) {
            const theme = themeStateView.text().trim()
            query = "remielle_dan ratio:16/9 ~rating:s ~rating:g"
        if (theme === "anastasya") {
            query = "anastasya_(genshin_impact) ratio:16/9 ~rating:s ~rating:g"
        } else if (theme === "hina") {
            query = "hina_(blue_archive) ratio:16/9 ~rating:s ~rating:g"
        }
        root.fixedQuery = query
        return `${root.apiUrl}?tags=${encodeURIComponent(query)}&limit=${limit}&page=${page}`;
    }

    function makeRequest(page = 1) {
        if (root.runningRequests > 0) return;

        const url = root.constructRequestUrl(page);
        console.log("[Booru] Making request to " + url);

        const newResponse = root.booruResponseDataComponent.createObject(null, {
            "page": page,
            "images": [],
            "message": ""
        });

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;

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
            console.log("[Booru] Request failed: " + error);
            root.runningRequests = Math.max(0, root.runningRequests - 1);
            newResponse.message = root.failMessage;
            root.responses = [...root.responses, newResponse];
            root.responseFinished();
        }
    }
}
