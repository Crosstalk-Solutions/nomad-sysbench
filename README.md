# nomad-sysbench

Multi-arch sysbench image for the [Project NOMAD](https://github.com/Crosstalk-Solutions/project-nomad) System Benchmark.

`ghcr.io/crosstalk-solutions/nomad-sysbench`  ·  `linux/amd64` + `linux/arm64`

## Why this exists

The NOMAD benchmark previously used `severalnines/sysbench`, which publishes **amd64 only** and is a moving `:latest` tag from a third party sitting directly in a scoring path. Two consequences:

- **ARM hosts could not run the System Benchmark at all**, so Raspberry Pi and other arm64 hardware were locked out of the leaderboard.
- **Apple Silicon could only run it under Rosetta emulation**, which distorts the very measurement it is taking. That is why a community macOS fork replaced the entire system benchmark with native JavaScript implementations — a reasonable workaround for an upstream gap, but it produced numbers that are not comparable with sysbench results and still submitted them to the same leaderboard.

One image fixes both: every platform runs the same instrument, and the instrument is ours.

## Pinning

The sysbench package version is pinned deliberately. The risk to a scoring path is not a one-time version bump — it is silent drift under someone else's `:latest`.

Measured on identical hardware with identical flags, the move from severalnines' sysbench 1.0.17 to Debian's 1.0.20 was **1.25%** (7,170.18 → 7,259.56 events/sec), which is inside run-to-run noise and roughly 0.3% on a composite score. No historical rescoring required.

## Consuming it

Pin the **manifest-list digest**, not a tag. One digest covers both architectures; the registry resolves the right one on pull.

```
ghcr.io/crosstalk-solutions/nomad-sysbench@sha256:<digest>
```

The publish workflow prints the digest in its run summary.

## Releasing

Actions → **Build and publish** → Run workflow. Builds each architecture on a native runner (no QEMU), verifies `sysbench --version` in the built image, then assembles the manifest list.

To change the sysbench version, edit `SYSBENCH_VERSION` in the `Dockerfile`, publish a new tag, then update the pinned digest in both the NOMAD client and the leaderboard allowlist.
