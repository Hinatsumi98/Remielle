#!/usr/bin/env python3
"""Save ii-hina's settings to one file, or restore them.

Usage: backup.py export <file>
       backup.py import <file>

The file is plain JSON. It never contains API keys, calendar links, clipboard pins, or the commands
ii-hina runs to open apps, and an import can only write the files listed in FILES.
"""
import json
import os
import sys
import tempfile
import time
from pathlib import Path

HOME = Path.home()
CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
STATE = Path(os.environ.get("XDG_STATE_HOME") or HOME / ".local/state")
OWN_STATE = HOME / ".local/state/ii-hina"
HOME_MARK = "{{HOME}}"
FORMAT = "ii-hina-backup"

FILES = {
    "settings": (CONFIG / "illogical-impulse/config.json", dict),
    "library": (OWN_STATE / "library.json", dict),
    "todo": (STATE / "quickshell/user/todo.json", list),
    "focus": (OWN_STATE / "focus.json", dict),
    "events": (OWN_STATE / "events.json", list),
    "search-tags": (OWN_STATE / "booru-extra-tags", str),
}


def fail(message):
    print(message, file=sys.stderr)
    sys.exit(1)


def swap(value, old, new):
    """Replace text in every string, so paths work under another user name."""
    if isinstance(value, str):
        return value.replace(old, new)
    if isinstance(value, list):
        return [swap(item, old, new) for item in value]
    if isinstance(value, dict):
        return {key: swap(item, old, new) for key, item in value.items()}
    return value


def read(path, kind):
    text = path.read_text(encoding="utf-8")
    return text if kind is str else json.loads(text)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    handle, temporary = tempfile.mkstemp(dir=path.parent, prefix=f".{path.name}.")
    with os.fdopen(handle, "w", encoding="utf-8") as file:
        file.write(text)
    os.replace(temporary, path)


def collect():
    data = {}
    for name, (path, kind) in FILES.items():
        if path.exists():
            try:
                data[name] = swap(read(path, kind), str(HOME), HOME_MARK)
            except (OSError, ValueError) as error:
                fail(f"Couldn't read {path.name}: {error}")
    settings = data.get("settings", {})
    settings.pop("apps", None)
    if isinstance(settings.get("calendar"), dict):  # Private calendar links work like passwords
        settings["calendar"]["sources"] = [source for source in settings["calendar"].get("sources", []) if "://" not in source]
    return data


def export(target):
    data = collect()
    if not data:
        fail("There's nothing to back up yet")
    write(target, json.dumps({"format": FORMAT, "version": 1, "created": time.strftime("%Y-%m-%d %H:%M"), "files": data},
                             indent=2, ensure_ascii=False))
    print(f"Saved to {target}")


def restore(source):
    try:
        backup = json.loads(source.read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        fail(f"Couldn't read the backup: {error}")
    if not isinstance(backup, dict) or backup.get("format") != FORMAT or not isinstance(backup.get("files"), dict):
        fail("This isn't an ii-hina backup")
    if backup.get("version") != 1:
        fail("This backup was made by a newer ii-hina")

    # Check everything before changing anything
    files = {name: content for name, content in backup["files"].items() if name in FILES}
    for name, content in files.items():
        if not isinstance(content, FILES[name][1]):
            fail(f"The backup is damaged ({name})")
    if not files:
        fail("The backup is empty")

    safety = OWN_STATE / f"backups/before-import-{time.strftime('%Y%m%d-%H%M%S')}.json"
    if any(path.exists() for path, _ in FILES.values()):
        export(safety)

    for name, content in files.items():
        path, kind = FILES[name]
        content = swap(content, HOME_MARK, str(HOME))
        if name == "settings":
            current = read(path, kind) if path.exists() else {}
            content.pop("apps", None)
            if "apps" in current:
                content["apps"] = current["apps"]
            if isinstance(content.get("calendar"), dict):  # Links aren't in backups, so keep the ones here
                sources = (current.get("calendar") or {}).get("sources", [])
                content["calendar"]["sources"] = list(dict.fromkeys(content["calendar"].get("sources", []) + sources))
            # The backup has no pictures, so keep the wallpaper if the old one isn't here
            background = content.get("background")
            if isinstance(background, dict):
                for key in ("wallpaperPath", "thumbnailPath"):
                    if background.get(key) and not Path(background[key]).exists():
                        background[key] = (current.get("background") or {}).get(key, "")
        write(path, content if kind is str else json.dumps(content, indent=2, ensure_ascii=False))
    print("Restored: " + ", ".join(files))


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("export", "import"):
        fail(__doc__)
    (export if sys.argv[1] == "export" else restore)(Path(sys.argv[2]).expanduser().absolute())


if __name__ == "__main__":
    main()
