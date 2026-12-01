# Base v1.5.6 — Merkle Memory Fix

Experimental backport of Reth's incremental Merkle memory
improvements to Base v1.5.6.

## Background

Addresses the excessive memory consumption experienced during
incremental Merkle processing following Base's transition to
200ms block times.

Tracking issue:
https://github.com/base/base/issues/6504

## Changes

- Commit incremental Merkle transactions per chunk.
- Persist incremental processing checkpoints.
- Resume interrupted full Merkle rebuilds.
- Improve Merkle unwind and restart handling.
- Preserve Base-specific storage checkpoint compatibility.
- Protect against zero incremental thresholds.

## Source revisions

Base: v1.5.6

Reth baseline: base-v2.5.2.11

Upstream memory fix:
9e745dfbbe0815ddc01237e10e3bfef4de6becf0

Backported Reth commit:
5b44bc3e24f71c3291685b6abcb16382f8b95db0

## Build

    ./build-merkle-fix.sh

The build script reconstructs the exact patched Reth
revision using the included incremental Git bundle.

Default Docker image:

    ghcr.io/base/node:v1.5.6-merkle-fix1

## Configuration

In reth.toml:

    [stages.merkle]
    incremental_threshold = 7000
    rebuild_threshold = 450000

Preserve your existing pruning configuration.

## Validation

- Reth compilation: PASS
- Merkle regression tests: 14/14 PASS
- Full Base Docker compilation: PASS
- Execution and consensus binary startup: PASS
- Existing database compatibility: PASS so far
- Interrupted full Merkle rebuild recovery: PASS
- Production incremental memory validation: PENDING
- Full synchronization: PENDING
- Fresh-clone build script validation: PENDING

## Disclaimer

Experimental, unofficial Base build.

Take a storage snapshot before deployment.
Production-scale validation is ongoing.
