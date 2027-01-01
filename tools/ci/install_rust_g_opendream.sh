#!/usr/bin/env bash
set -euo pipefail

source dependencies.sh

OUTPUT="${1:-librust_g64.so}"
CACHE_DIR="$HOME/.cache/rust_g_opendream"
CACHED="$CACHE_DIR/librust_g64-$RUST_G_VERSION.so"

if [ ! -f "$CACHED" ]; then
	BUILD_DIR="$(mktemp -d)"
	git clone -q --depth 1 --branch "$RUST_G_VERSION" https://github.com/tgstation/rust-g "$BUILD_DIR"
	cargo build --release --manifest-path "$BUILD_DIR/Cargo.toml" --features all,allow_non_32bit
	mkdir -p "$CACHE_DIR"
	cp "$BUILD_DIR/target/release/librust_g.so" "$CACHED"
	rm -rf "$BUILD_DIR"
fi

cp "$CACHED" "$OUTPUT"
chmod +x "$OUTPUT"
ldd "$OUTPUT"
