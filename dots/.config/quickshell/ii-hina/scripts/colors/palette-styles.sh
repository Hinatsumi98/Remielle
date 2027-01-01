#!/usr/bin/env bash
# Print the colors every Matugen style would give for an image, as {"scheme-...": ["#rrggbb", ...]}.
# Usage: palette-styles.sh <image> <dark|light>
set -euo pipefail
image="$1" mode="$2"
# Same options as apply-matugen.sh. The image is only read once, for its main color.
options=(--mode "$mode" --source-color-index 0 --json hex --dry-run --quiet)
source_color="$(matugen image "$image" --type scheme-tonal-spot --prefer saturation --fallback-color "#ee9fbe" "${options[@]}" \
    | jq -r '.colors.source_color.default.color')"
for type in tonal-spot neutral vibrant expressive fidelity content rainbow fruit-salad monochrome; do
    matugen color hex "$source_color" --type "scheme-$type" "${options[@]}" | jq -c --arg type "scheme-$type" \
        '.colors as $c | {($type): ["primary", "secondary", "tertiary", "primary_container", "surface_container_high", "surface"] | map($c[.].default.color)}'
done | jq -cs add
