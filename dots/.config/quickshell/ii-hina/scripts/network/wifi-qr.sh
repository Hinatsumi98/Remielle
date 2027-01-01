#!/usr/bin/env bash
# Prints a QR code for joining the current Wi-Fi network, as JSON: {"ssid", "qr" (base64 PNG)} or {"error"}.
# The code contains the password, so it's never written to disk or passed as an argument.
# Adapted from qscrow by ImmortalCrow (GPL-3.0), see CREDITS.md.
set -uo pipefail

fail() {
    jq -cn --arg error "$1" '{error: $error}'
    exit 0
}
get() { nmcli -s -e no -g "$1" connection show uuid "$uuid" 2>/dev/null | head -n1; }
escape() { sed 's/[\\;,:"]/\\&/g' <<<"$1"; }

command -v nmcli >/dev/null || fail "nmcli isn't installed"
command -v qrencode >/dev/null || fail "qrencode isn't installed"

uuid="$(nmcli -t -f UUID,TYPE connection show --active 2>/dev/null | awk -F: '$2 == "802-11-wireless" { print $1; exit }')"
[[ -n "$uuid" ]] || fail "Not connected to Wi-Fi"

ssid="$(get 802-11-wireless.ssid)"
hidden=""
[[ "$(get 802-11-wireless.hidden)" != yes ]] || hidden="H:true;"
case "$(get 802-11-wireless-security.key-mgmt)" in
    "") payload="WIFI:T:nopass;S:$(escape "$ssid");$hidden;" ;;
    wpa-psk|sae)
        password="$(get 802-11-wireless-security.psk)"
        [[ -n "$password" ]] || fail "The password isn't available"
        payload="WIFI:T:WPA;S:$(escape "$ssid");P:$(escape "$password");$hidden;"
        ;;
    *) fail "This kind of network can't be shared with a code" ;;
esac

qr="$(printf %s "$payload" | qrencode -s 8 -m 2 -l M -t PNG -o - | base64 -w0)" || fail "Couldn't make the code"
jq -cn --arg ssid "$ssid" --rawfile qr <(printf %s "$qr") '{ssid: $ssid, qr: $qr}'
