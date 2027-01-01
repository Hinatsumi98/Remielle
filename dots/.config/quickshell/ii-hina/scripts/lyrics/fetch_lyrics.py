#!/usr/bin/env python3
"""Find synced lyrics for a track on several sites and print them as JSON, best first.

Usage: fetch_lyrics.py <title> <artist> <length in seconds> <source>...
Sources: lrclib, netease, qq
Output: {"state": "ready" | "none" | "error",
         "results": [{"source", "lines": [{"time", "text", "words": [{"time", "text"}]}]}]}
"""
import difflib
import html
import json
import re
import statistics
import sys
import unicodedata
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

MAX_LENGTH_DIFFERENCE = 4  # Seconds. Anything further off is another version of the song
VERSION_WORDS = ("remix", "live", "instrumental", "acoustic", "cover", "karaoke", "sped up", "slowed", "nightcore",
                 "bootleg", "demo", "伴奏", "现场")
VIDEO_NOISE = re.compile(
    r"\s*[\(\[【][^\)\]】]*\b(official|video|audio|lyrics?|visuali[sz]er|mv|m/v|hd|hq|4k|remaster(ed)?)\b[^\)\]】]*[\)\]】]", re.I)
CREDITS = re.compile(
    r"^\s*(作词|作詞|作曲|编曲|編曲|制作人|词|曲|监制|混音|母带|录音|和声|吉他|贝斯|鼓|出品|发行|"
    r"(lyrics|written|composed|arranged|produced|mixed|mastered)( by)?|lyricist|composer|producer|arranger|artist|title|album|song)\s*[:：]", re.I)
NO_LYRICS = re.compile(r"纯音乐|没有填词|暂无歌词")


def request(url, params, headers=None):
    full = f"{url}?{urllib.parse.urlencode(params)}"
    call = urllib.request.Request(full, headers={"User-Agent": "Mozilla/5.0", **(headers or {})})
    with urllib.request.urlopen(call, timeout=10) as response:
        return json.loads(response.read().decode("utf-8", "replace"))


# ---- Matching ----

def simplify(text):
    text = unicodedata.normalize("NFKC", text or "").casefold()
    text = re.sub(r"[\(\[][^\)\]]*\b(feat|ft|with|remaster(ed)?)\b[^\)\]]*[\)\]]|\b(feat|ft)\b.*", " ", text)
    return " ".join(re.sub(r"[^\w]+", " ", text).split())


def similarity(a, b):
    a, b = simplify(a), simplify(b)
    if not a or not b:
        return 0
    if a == b:
        return 1
    if f" {a} " in f" {b} " or f" {b} " in f" {a} ":
        return 0.85
    return difflib.SequenceMatcher(None, a, b).ratio()


def clean_track(title, artist):
    """Undo what video sites do to names, like "Artist - Title (Official Video)"."""
    title = VIDEO_NOISE.sub("", title).strip()
    artist = re.sub(r"\s*-\s*topic$|vevo$", "", artist.strip(), flags=re.I).strip()
    parts = re.split(r"\s+[-–—]\s+", title, maxsplit=1)
    if len(parts) == 2 and not any(word in parts[1].casefold() for word in ("remaster", *VERSION_WORDS)):
        if similarity(parts[1], artist) < 0.8:
            artist, title = parts
        else:
            title = parts[0]
    return title, artist


def match_score(track, title, artist, length):
    """0 when it's a different song or version, otherwise higher is better."""
    wanted_title, wanted_artist, wanted_length = track
    for word in VERSION_WORDS:
        if (word in title.casefold()) != (word in wanted_title.casefold()):
            return 0
    difference = abs(length - wanted_length) if length and wanted_length else None
    if difference is not None and difference > MAX_LENGTH_DIFFERENCE:
        return 0
    title_score, artist_score = similarity(title, wanted_title), similarity(artist, wanted_artist)
    if title_score < 0.6:
        return 0
    # Artists are often written in another script, so an exact title and length are enough
    if artist_score < 0.5 and not (title_score == 1 and difference is not None and difference <= 1.5):
        return 0
    return title_score + artist_score - (difference if difference is not None else 2) * 0.25 + 1


# ---- Formats ----

def finish(lines):
    """Sort, drop credits and check there's something left."""
    lines = sorted(lines, key=lambda line: line["time"])
    if any(NO_LYRICS.search(line["text"]) for line in lines):
        return []
    lines = [line for line in lines if not CREDITS.match(line["text"])]
    return lines if sum(1 for line in lines if line["text"]) >= 3 else []


def parse_lrc(text):
    text = html.unescape(text or "")
    offset = re.search(r"\[offset:\s*([+-]?\d+)\s*\]", text)
    shift = int(offset.group(1)) / 1000 if offset else 0
    lines = []
    for raw in text.splitlines():
        tags = re.match(r"\s*((?:\[\d+:\d+(?:[.:]\d+)?\]\s*)+)(.*)$", raw)
        if not tags:
            continue
        for minutes, seconds, fraction in re.findall(r"\[(\d+):(\d+)(?:[.:](\d+))?\]", tags.group(1)):
            time = int(minutes) * 60 + float(f"{seconds}.{fraction or 0}") - shift
            lines.append({"time": round(max(0, time), 3), "text": tags.group(2).strip(), "words": []})
    return finish(lines)


def timed_line(words):
    return {"time": words[0]["time"], "text": "".join(word["text"] for word in words).strip(), "words": words}


def parse_yrc(text):
    """NetEase: [start,length](start,length,0)word(start,length,0)word"""
    lines = []
    for raw in (text or "").splitlines():
        if not re.match(r"\[\d+,\d+\]", raw):
            continue
        words = [{"time": int(start) / 1000, "text": word}
                 for start, word in re.findall(r"\((\d+),\d+,\d+\)((?:(?!\(\d+,\d+,\d+\)).)*)", raw)]
        if words:
            lines.append(timed_line(words))
    return finish(lines)


def yaml_text(value):
    value = value.strip()
    if value[:1] == "'" and value[-1:] == "'":
        return value[1:-1].replace("''", "'")
    if value[:1] == '"':
        try:
            return json.loads(value)
        except ValueError:
            return value.strip('"')
    return value


def parse_lyricsfile(text):
    """LRCLIB's YAML. Only used when every line has word timing."""
    lines = []
    for block in re.split(r"^- ", (text or "").partition("\nlines:\n")[2], flags=re.M)[1:]:
        block = re.split(r"\n(?=\S)", block, maxsplit=1)[0]  # Up to the next top level key
        words = [{"time": int(start) / 1000, "text": yaml_text(word)}
                 for word, start in re.findall(r"^ +- text: (.*)\n +start_ms: (\d+)", block, flags=re.M)]
        if words:
            lines.append(timed_line(words))
        elif re.search(r"^text: *\S", block) and yaml_text(re.match(r"text: *(.*)", block).group(1)):
            return []
    return finish(lines)


# ---- Sites ----

def lrclib(track):
    title, artist, _ = track
    found = request("https://lrclib.net/api/search", {"track_name": title, "artist_name": artist}, {"User-Agent": "desktop-shell/1.0"})
    for item in found:
        score = match_score(track, item.get("trackName") or "", item.get("artistName") or "", item.get("duration") or 0)
        if score <= 0 or not item.get("syncedLyrics"):
            continue
        words = parse_lyricsfile(item.get("lyricsfile")) if item.get("hasWordSync") else []
        yield score, words or parse_lrc(item["syncedLyrics"])


def netease(track):
    title, artist, _ = track
    headers = {"Referer": "https://music.163.com/"}
    found = request("https://music.163.com/api/search/get", {"s": f"{title} {artist}", "type": 1, "limit": 10}, headers)
    songs = []
    for song in (found.get("result") or {}).get("songs") or []:
        names = " ".join(person["name"] for person in song.get("artists") or [])
        score = match_score(track, song["name"], names, (song.get("duration") or 0) / 1000)
        if score > 0:
            songs.append((score, song["id"]))
    for score, song_id in sorted(songs, reverse=True)[:2]:
        lyrics = request("https://music.163.com/api/song/lyric/v1",
                         {"id": song_id, "lv": 1, "kv": 1, "tv": -1, "rv": -1, "yv": 1}, headers)
        words = parse_yrc((lyrics.get("yrc") or {}).get("lyric"))
        yield score, words or parse_lrc((lyrics.get("lrc") or {}).get("lyric"))


def qq(track):
    title, artist, length = track
    headers = {"Referer": "https://y.qq.com/"}
    found = request("https://c.y.qq.com/splcloud/fcgi-bin/smartbox_new.fcg", {"format": "json", "key": f"{title} {artist}"}, headers)
    songs = []
    for song in ((found.get("data") or {}).get("song") or {}).get("itemlist") or []:
        score = match_score(track, song["name"], song["singer"], 0)
        if score > 0:
            songs.append((score, song["mid"]))
    for score, song_id in sorted(songs, reverse=True)[:2]:
        lyrics = request("https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg",
                         {"songmid": song_id, "format": "json", "nobase64": 1}, headers)
        lines = parse_lrc(lyrics.get("lyric"))
        if lines and similarity(lines[0]["text"], f"{title} {artist}") > 0.8:
            lines = lines[1:]  # Starts with "Title - Artist"
        yield score, lines


SOURCES = {"lrclib": lrclib, "netease": netease, "qq": qq}


# ---- Choosing ----

def offsets(a, b):
    """Time differences between the lines two results have in common."""
    def index(lines):
        seen = {}
        for line in lines:
            seen.setdefault(simplify(line["text"]), []).append(line["time"])
        return seen
    first, second = index(a), index(b)
    return [x - y for text in first if text and len(first[text]) == len(second.get(text, []))
            for x, y in zip(first[text], second[text])]


def difference(a, b):
    """Typical time difference in seconds, or None if the lyrics have too little in common."""
    shared = offsets(a["lines"], b["lines"])
    return abs(statistics.median(shared)) if len(shared) >= 4 else None


def agreement(result, others):
    """Every other site gets one vote: +1 for the same timing, -1 when it's clearly off. None without votes."""
    closest = {}
    for other in others:
        gap = difference(result, other) if other["source"] != result["source"] else None
        if gap is not None:
            closest[other["source"]] = min(gap, closest.get(other["source"], gap))
    return sum(1 if gap < 0.5 else 0 if gap < 1 else -1 for gap in closest.values()) if closest else None


def main():
    title, artist = clean_track(sys.argv[1], sys.argv[2])
    track = (title, artist, float(sys.argv[3]))
    names = [name for name in sys.argv[4:] if name in SOURCES]
    failed = 0
    candidates = []

    def run(name):
        results = []
        for score, lines in SOURCES[name](track):
            too_long = track[2] > 0 and lines and lines[-1]["time"] > track[2] + 2
            if lines and not too_long:
                results.append({"source": name, "score": score, "lines": lines})
        return results

    with ThreadPoolExecutor(max_workers=max(1, len(names))) as pool:
        for name, job in [(name, pool.submit(run, name)) for name in names]:
            try:
                candidates += job.result()
            except Exception as error:  # One broken site shouldn't take the others down
                failed += 1
                print(f"{name}: {error}", file=sys.stderr)

    for item in candidates:
        votes = agreement(item, candidates)
        word_lines = sum(1 for line in item["lines"] if len(line["words"]) > 1)
        # Word timing is nicer, but not when the other sites disagree with it
        words_help = word_lines > len(item["lines"]) / 2 and (votes is None or votes > 0)
        item["rank"] = (votes or 0) * 2 + item["score"] + (1 if words_help else 0)
    candidates.sort(key=lambda item: item["rank"], reverse=True)

    best = {}  # One result per site
    for item in candidates:
        if (difference(item, candidates[0]) or 0) > 3:
            continue  # Timed for another version of the song
        best.setdefault(item["source"], {"source": item["source"], "lines": item["lines"]})
    state = "ready" if best else "error" if names and failed == len(names) else "none"
    print(json.dumps({"state": state, "results": list(best.values())}, ensure_ascii=False))


if __name__ == "__main__":
    main()
