#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

RETH_TAG="base-v2.5.2.11"
RETH_BASE="9e380dd9b22f95649fb1b5e84c85449ef03f5dca"
RETH_REV="5b44bc3e24f71c3291685b6abcb16382f8b95db0"
UPSTREAM_PATCH="9e745dfbbe0815ddc01237e10e3bfef4de6becf0"

IMAGE="${IMAGE:-ghcr.io/base/node:v1.5.6-merkle-fix1}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git clone --single-branch --branch "$RETH_TAG" \
    https://github.com/base/reth.git "$TMP/reth"

test "$(git -C "$TMP/reth" rev-parse HEAD)" = "$RETH_BASE"

git -C "$TMP/reth" bundle verify \
    "$ROOT/patches/reth-merkle-fix.bundle"

git -C "$TMP/reth" fetch \
    "$ROOT/patches/reth-merkle-fix.bundle" \
    refs/heads/merkle-memory-fix:refs/heads/merkle-memory-fix

git -C "$TMP/reth" switch merkle-memory-fix

test "$(git -C "$TMP/reth" rev-parse HEAD)" = "$RETH_REV"

git -C "$TMP/reth" bundle create \
    "$TMP/reth-patched.bundle" merkle-memory-fix

mv "$TMP/reth-patched.bundle" "$ROOT/reth-patched.bundle"

docker build \
    -f etc/docker/Dockerfile.merkle-fix \
    --target base \
    --build-arg PROFILE=release \
    --label "org.opencontainers.image.reth.revision=$RETH_REV" \
    --label "org.opencontainers.image.reth.patch=$UPSTREAM_PATCH" \
    -t "$IMAGE" \
    --progress=plain \
    .

docker run --rm --entrypoint ./base-reth-node "$IMAGE" --version

echo "Build complete: $IMAGE"
