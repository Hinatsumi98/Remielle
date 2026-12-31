#!/usr/bin/env bash
# Load every Quickshell interface file in a headless compositor and report the ones that fail.
# Needs quickshell and sway. Uses a temporary HOME, so nothing of yours is touched.
set -uo pipefail
shell_dir="$(git rev-parse --show-toplevel)/dots/.config/quickshell/ii-hina"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp -r "$shell_dir" "$work/shell"
mkdir -p "$work/home" "$work/runtime"
chmod 700 "$work/runtime"
cp "$(command -v sway)" "$work/sway" # Containers refuse the original because of its file capability

python3 - "$work/shell" <<'PY'
import json, pathlib, re, sys
root = pathlib.Path(sys.argv[1])
files = sorted(root.rglob("*.qml"))
folders = sorted({f.parent.relative_to(root).as_posix() for f in files} - {"."})
imports = "\n".join(f"import qs.{d.replace('/', '.')} as M{i}" for i, d in enumerate(folders) if "-" not in d)
# Singletons can't be created directly, they load through the files using them
names = [f.relative_to(root).as_posix() for f in files if "pragma Singleton" not in f.read_text()]
(root / "check.qml").write_text(f"""import QtQuick
import Quickshell
import qs
{imports}
ShellRoot {{
    Component.onCompleted: {{
        const files = {json.dumps(names)};
        let failed = 0;
        for (const file of files) {{
            const component = Qt.createComponent(Qt.resolvedUrl(file));
            if (component.status !== Component.Error) continue;
            failed++;
            console.log("CHECK-BAD " + file + " " + component.errorString().trim().replace(/\\n/g, " | "));
        }}
        console.log("CHECK-DONE " + files.length + " files, " + failed + " failed");
        Qt.callLater(Qt.quit);
    }}
}}
""")

# The settings app loads its pages by path, so they only see what settings.qml itself imports
settings = (root / "settings.qml").read_text()
pages = re.findall(r'component: "(modules/settings/[^"]+)"', settings)
assert pages, "No settings pages found"
(root / "check-settings.qml").write_text("\n".join(re.findall(r"^import .*$", settings, re.M)) + f"""
ShellRoot {{
    Component.onCompleted: {{
        const files = {json.dumps(pages)};
        let failed = 0;
        for (const file of files) {{
            const component = Qt.createComponent(Qt.resolvedUrl(file));
            if (component.status !== Component.Error) continue;
            failed++;
            console.log("CHECK-BAD " + file + " " + component.errorString().trim().replace(/\\n/g, " | "));
        }}
        console.log("CHECK-DONE " + files.length + " settings pages, " + failed + " failed");
        Qt.callLater(Qt.quit);
    }}
}}
""")
PY

cat > "$work/sway.conf" <<CONF
exec "timeout 150 quickshell -p '$work/shell/check.qml' > '$work/log' 2>&1; timeout 60 quickshell -p '$work/shell/check-settings.qml' >> '$work/log' 2>&1; swaymsg exit"
CONF

env -u WAYLAND_DISPLAY -u DISPLAY -u SWAYSOCK -u HYPRLAND_INSTANCE_SIGNATURE -u XDG_DATA_HOME \
    HOME="$work/home" XDG_RUNTIME_DIR="$work/runtime" XDG_CONFIG_HOME="$work/home/.config" \
    XDG_STATE_HOME="$work/home/.local/state" XDG_CACHE_HOME="$work/home/.cache" \
    WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
    QT_QPA_PLATFORM=wayland QT_QUICK_BACKEND=software \
    timeout 240 dbus-run-session -- "$work/sway" --config "$work/sway.conf" >"$work/sway.log" 2>&1

grep -as "CHECK-BAD" "$work/log" | sed 's/.*CHECK-BAD \([^ ]*\) /::error file=dots\/.config\/quickshell\/ii-hina\/\1::/'
grep -as "CHECK-DONE" "$work/log"
if [[ "$(grep -acs "CHECK-DONE" "$work/log")" != 2 ]]; then
    echo "::error::The interface didn't load"
    tail -n 40 "$work/sway.log"; [[ -f "$work/log" ]] && tail -n 40 "$work/log"
    exit 1
fi
! grep -qa "CHECK-BAD" "$work/log"
