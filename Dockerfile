# Multi-arch sysbench for the NOMAD System Benchmark.
#
# Replaces severalnines/sysbench:latest, which is amd64-only and therefore
# unrunnable on arm64 (Raspberry Pi, Grace/DGX) and only runs on Apple Silicon
# via Rosetta emulation, which distorts the very measurement it is taking.
#
# The package version is pinned deliberately. The uniformity risk for a scoring
# path is not the one-time 1.0.17 -> 1.0.20 move (measured at ~1.25% on
# identical hardware, inside run-to-run noise) but silent drift afterwards.
# Pinning makes the baseline explicit and auditable, which a third-party
# ":latest" tag never was.

FROM debian:12-slim

ARG SYSBENCH_VERSION=1.0.20+ds-5

RUN apt-get update \
    && apt-get install -y --no-install-recommends "sysbench=${SYSBENCH_VERSION}" \
    && rm -rf /var/lib/apt/lists/*

# The caller supplies the full command (e.g. `sysbench cpu --threads=4 ... run`),
# and the disk tests pass a multi-command shell string, so leave the entrypoint
# empty and let Docker's default shell handling apply.
ENTRYPOINT []
CMD ["sysbench", "--version"]
