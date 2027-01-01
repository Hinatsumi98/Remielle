#!/usr/bin/env bash
# forecast.sh <city> | <latitude> <longitude>: a week of weather from Open-Meteo as JSON
set -euo pipefail
get() { curl -fsS --max-time 20 -G "$@"; }
if [[ $# -ge 2 ]]; then
    lat="$1" lon="$2"
else
    place="$(get https://geocoding-api.open-meteo.com/v1/search --data-urlencode "name=${1%%,*}" -d count=1)"
    read -r lat lon < <(jq -r '.results[0] | "\(.latitude) \(.longitude)"' <<<"$place")
fi
[[ "$lat" =~ ^-?[0-9.]+$ && "$lon" =~ ^-?[0-9.]+$ ]] || exit 1
# Two decimals are about a kilometre, plenty for weather
get https://api.open-meteo.com/v1/forecast -d "latitude=$(LC_ALL=C printf %.2f "$lat")" -d "longitude=$(LC_ALL=C printf %.2f "$lon")" \
    -d daily=weather_code,temperature_2m_max,temperature_2m_min -d hourly=weather_code,temperature_2m -d timezone=auto -d forecast_days=7
