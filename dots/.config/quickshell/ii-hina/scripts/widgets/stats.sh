#!/usr/bin/env bash
# Prints "disk <total> <used>", "temperature <°C>" and "gpu <%> <°C>" for what's asked
# The faster version from scripts/rust, if it's built and knows this graphics card
tools="${XDG_DATA_HOME:-$HOME/.local/share}/ii-hina/bin/ii-hina-tools"
[[ -x "$tools" ]] && "$tools" stats "$@" 2>/dev/null && exit

for metric in "$@"; do
    case "$metric" in
    disk) echo "disk $(df -B1 --output=size,used "$HOME" | tail -1 | tr -s ' ' | sed 's/^ //')" ;;
    temperature)
        for dir in /sys/class/hwmon/hwmon*; do
            case "$(cat "$dir/name" 2>/dev/null)" in
            coretemp | k10temp | zenpower | cpu_thermal)
                [[ -r "$dir/temp1_input" ]] && echo "temperature $(($(<"$dir/temp1_input") / 1000))" && break ;;
            esac
        done ;;
    gpu)
        for card in /sys/class/drm/card*/device/gpu_busy_percent; do
            [[ -r "$card" ]] || continue
            heat="$(cat "${card%/*}"/hwmon/hwmon*/temp1_input 2>/dev/null | head -1)"
            echo "gpu $(<"$card") $((${heat:-0} / 1000))"
            exit
        done
        command -v nvidia-smi >/dev/null && timeout 3 nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits | head -1 | sed 's/, / /; s/^/gpu /' ;;
    esac
done
