# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-23

### Added

- Debian `trixie-slim` Docker image variants for Go `1.27.5`:
  - `1.27/trixie-slim` (`glibc`, `gcc`/`g++`/`libc6-dev`/`make`, and Go)
  - `1.27/trixie-slim-musl` (adds `musl 1.2.6` built from source for static linking)
- Multi-architecture Go download support (`amd64` and `arm64` via `TARGETARCH`) and standard OCI image labels
  (`org.opencontainers.image.*`).
- `Makefile` build automation (`all`, `build-trixie-slim`, `build-trixie-slim-musl`) reading `VERSION` for image tags,
  `<major>.<minor>` directory resolution, and `GO_VERSION`/OCI build arguments.
- Minimal Go `1.27` example module (`example/`) with unit tests for verifying container execution, testing, and
  cross-compilation.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) running `hadolint`, `example/` Go tests (`go vet` and
  `go test`), and Docker image builds with smoke tests for both variants.
- Dependabot configuration (`.github/dependabot.yml`) covering both Dockerfile directories, `example/` Go modules, and
  GitHub Actions on a weekly schedule with a 7-day cooldown.
- Project documentation and repository hygiene files (`README.md`, `AGENTS.md`, `LICENSE.md`, `.editorconfig`,
  `.github/CODEOWNERS`, `.github/stale.yml`, issue/PR templates).

### Security

- Verified downloaded Go tarballs (`linux-amd64`, `linux-arm64`) with SHA-256 checksums and verified `musl` source
  archives via GPG signature against `musl.pub`.
- Purged temporary download/verification packages (`curl`, `gnupg`) and APT caches in image build layers, used
  `SHELL ["/bin/bash", "-o", "pipefail", "-c"]`, and set sticky permissions (`1777`) on `$GOPATH`.
- Hardened `.github/workflows/ci.yml` with verified 40-character commit SHA pins for all third-party actions, minimal
  `permissions:`, and `persist-credentials: false` on read-only checkouts.

[Unreleased]: https://github.com/wolffaxn/docker-golang/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/wolffaxn/docker-golang/releases/tag/v0.1.0
