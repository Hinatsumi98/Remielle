#!/usr/bin/env bash
# Print paired KDE Connect devices with their battery and notifications as JSON.
# Never starts the daemon by itself.
set -uo pipefail
service=org.kde.kdeconnect
base=/modules/kdeconnect

call() { timeout 3 busctl --user --auto-start=no --json=short call "$service" "$@" 2>/dev/null; }
props() { call "$1" org.freedesktop.DBus.Properties GetAll s "$2" | jq -c '.data[0] | map_values(.data)' 2>/dev/null; }

command -v kdeconnect-cli >/dev/null || { echo '{"installed":false,"running":false,"devices":[]}'; exit 0; }
names="$(call $base $service.daemon deviceNames bb false true)" || { echo '{"installed":true,"running":false,"devices":[]}'; exit 0; }
reachable="$(call $base $service.daemon deviceNames bb true true | jq -c '.data[0]')"

while IFS= read -r id; do
    [[ -n "$id" ]] || continue
    path="$base/devices/$id" battery=null notifications='[]'
    if jq -e --arg id "$id" 'has($id)' <<<"$reachable" >/dev/null 2>&1; then
        battery="$(props "$path/battery" $service.device.battery)"
        notifications="$(
            call "$path/notifications" $service.device.notifications activeNotifications | jq -r '.data[0][]?' | tail -n 20 |
                while IFS= read -r note; do
                    props "$path/notifications/$note" $service.device.notifications.notification |
                        jq -c --arg id "$note" '{id: $id, app: .appName, title: .title, text: (.text // .ticker), dismissable: .dismissable}'
                done | jq -cs .
        )"
    fi
    jq -cn --arg id "$id" --argjson names "$names" --argjson reachable "${reachable:-null}" \
        --argjson battery "${battery:-null}" --argjson notifications "${notifications:-[]}" \
        '{id: $id, name: $names.data[0][$id], reachable: ($reachable // {} | has($id)),
          battery: ($battery.charge // -1), charging: ($battery.isCharging // false), notifications: $notifications}'
done < <(jq -r '.data[0] | keys[]' <<<"$names") | jq -cs '{installed: true, running: true, devices: .}'
