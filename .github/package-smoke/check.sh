#!/usr/bin/env bash
set -euo pipefail

target=thumbv8m.base-none-eabi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

CARGO_TARGET_DIR="$work/package" cargo package --locked --target "$target" \
    --features gd32l233,rt,critical-section "$@"
archives=("$work"/package/package/gd32l2-pac-*.crate)
test "${#archives[@]}" -eq 1
archive=${archives[0]}
mkdir "$work/pac"
tar -xzf "$archive" -C "$work/pac" --strip-components=1
for path in README.md LICENSE-APACHE LICENSE-MIT src/gd32l233/mod.rs src/gd32l233/device.x; do
    test -f "$work/pac/$path"
done
for path in AGENTS.md .github svd peripherals devices; do
    test ! -e "$work/pac/$path"
done

cp -R .github/package-smoke "$work/app"
(
    cd "$work/app"
    CARGO_TARGET_DIR="$work/build" RUSTFLAGS="-L . -C link-arg=-Tlink.x" cargo build --target "$target"
)
python3 .github/package-smoke/check-vectors.py "$work/build/$target/debug/gd32l233-package-smoke"
