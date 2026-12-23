#!/bin/bash
set -euo pipefail

# Build afterdream/bin/klikcore.aarch64 from upstream KlikCore 2 + patches/klikcore2-afterdream.patch.
# Run natively on aarch64 Linux, or set CARGO_BUILD_TARGET=aarch64-unknown-linux-gnu and cross-linker env vars.

ROOT="$(cd "$(dirname "$0")" && pwd)"
UPSTREAM_REPO="https://github.com/Jackhiles/KlikCore2.git"
UPSTREAM_REV="0d391640dded0d4c19e6558981c0c81fae2164dc"
WORKDIR="$ROOT/work/klikcore2"

mkdir -p "$ROOT/work" "$ROOT/afterdream/bin"

if [ ! -d "$WORKDIR/.git" ]; then
  git clone "$UPSTREAM_REPO" "$WORKDIR"
fi

git -C "$WORKDIR" fetch --all --tags
git -C "$WORKDIR" reset --hard "$UPSTREAM_REV"
git -C "$WORKDIR" clean -fd
git -C "$WORKDIR" apply --check "$ROOT/patches/klikcore2-afterdream.patch"
git -C "$WORKDIR" apply "$ROOT/patches/klikcore2-afterdream.patch"

TARGET="${CARGO_BUILD_TARGET:-}"
if [ -n "$TARGET" ]; then
  cargo build --manifest-path "$WORKDIR/Cargo.toml" --release --target "$TARGET"
  BIN="$WORKDIR/target/$TARGET/release/klikcore"
else
  cargo build --manifest-path "$WORKDIR/Cargo.toml" --release
  BIN="$WORKDIR/target/release/klikcore"
fi

cp "$BIN" "$ROOT/afterdream/bin/klikcore.aarch64"
chmod +x "$ROOT/afterdream/bin/klikcore.aarch64"
echo "Built $ROOT/afterdream/bin/klikcore.aarch64 ($(du -h "$ROOT/afterdream/bin/klikcore.aarch64" | cut -f1))"
