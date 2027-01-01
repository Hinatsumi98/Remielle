#!/usr/bin/env bash
# Builds ii-hina-tools, the faster versions of some scripts. Without cargo, the scripts do the work themselves.
# Usage: build.sh [--check]   --check only tells if it's built and up to date
# Cargo downloads the libraries in Cargo.lock from crates.io the first time.
set -uo pipefail
source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="${XDG_DATA_HOME:-$HOME/.local/share}/ii-hina/bin"
build="${XDG_CACHE_HOME:-$HOME/.cache}/ii-hina/rust"

version="$(cd "$source_dir" && cat Cargo.toml Cargo.lock src/*.rs | sha256sum | cut -d ' ' -f 1)"
[[ -x "$bin/ii-hina-tools" && "$(cat "$bin/ii-hina-tools.version" 2>/dev/null)" == "$version" ]] && exit 0
[[ "${1:-}" == --check ]] && exit 1

rm -f "$bin/ii-hina-tools" "$bin/ii-hina-tools.version" # An old one could give other results than the scripts
if ! command -v cargo >/dev/null 2>&1; then
    echo "Rust isn't installed, so ii-hina uses its slower scripts. That's fine, everything still works."
    exit 0
fi
echo "Building ii-hina's faster helper. This takes a minute or two..."
mkdir -p "$bin" "$build"
if CARGO_TARGET_DIR="$build" nice -n 10 cargo build --release --locked --quiet --manifest-path "$source_dir/Cargo.toml" \
    && install -m 755 "$build/release/ii-hina-tools" "$bin/ii-hina-tools"; then
    echo "$version" > "$bin/ii-hina-tools.version"
    rm -rf "$build"
    echo "Done."
else
    rm -rf "$build"
    echo "That didn't work, so ii-hina keeps using its slower scripts. Everything still works."
fi
exit 0
