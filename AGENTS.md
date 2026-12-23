# AGENTS.md

## Project Overview

`docker-golang` builds custom Debian-based Docker images (`wolffaxn/golang`) with Go installed, in a standard `glibc` variant (`trixie-slim`) and a `musl` libc variant (`trixie-slim-musl`), along with a small Go example module used to verify built images.

- **Primary stack:** Dockerfiles (`debian:trixie-slim`), GNU Make, and Go (`example/` module).
- **Image variants:** `1.27/trixie-slim` (`gcc`/`g++`/`libc6-dev`/`make` + Go) and `1.27/trixie-slim-musl` (adds `musl` compiled from source with GPG verification). Both support `amd64` and `arm64` via `TARGETARCH`.
- **CI/CD & automation:** `.github/workflows/ci.yml` lints Dockerfiles with `hadolint`, tests `example/`, and builds/smoke-tests both image variants; `.github/dependabot.yml` manages weekly updates (7-day cooldown) for Dockerfiles, Go modules, and GitHub Actions.

## Repository Structure

- `VERSION` — Current Go image version (`1.27.5`), read by `Makefile` for image tags, `GO_VERSION` build arg, and `<major>.<minor>` directory resolution.
- `CHANGELOG.md` — Project release history following Keep a Changelog 1.1.0.
- `Makefile` — Builds both image variants with `GO_VERSION` and OCI metadata build args (`BUILD_DATE`, `VCS_REF`, `VCS_URL`).
- `1.27/trixie-slim/Dockerfile` — Standard `debian:trixie-slim` + Go image definition.
- `1.27/trixie-slim-musl/Dockerfile` — `debian:trixie-slim` + Go + `musl-gcc` image definition.
- `example/` — Minimal Go module (`github.com/wolffaxn/golang-example`, `main.go`, `main_test.go`) used to verify running, testing, and cross-compiling inside the images.
- `.editorconfig` — Formatting rules (UTF-8, LF, max 120 chars; 2-space indent for Dockerfiles/YAML/Markdown; tabs for Go and `Makefile`).
- `.gitignore` — Ignores the compiled `example/helloworld` binary.
- `.github/` — `workflows/ci.yml`, `dependabot.yml`, `CODEOWNERS`, `stale.yml`, and issue/PR templates.

## Build, Run & Verification Commands

### Build Images (Make + Docker)

```sh
# Build all image variants (reads VERSION and derives <major>.<minor> subdirectory)
make

# Build with BuildKit explicitly enabled
DOCKER_BUILDKIT=1 make

# Build a single variant
make build-trixie-slim
make build-trixie-slim-musl
```

### Verify Images (Docker)

Replace `1.27.5` with the value in `VERSION` when bumping versions:

```sh
# Check tool versions inside the built images
docker run --rm wolffaxn/golang:1.27.5-trixie-slim go version
docker run --rm wolffaxn/golang:1.27.5-trixie-slim-musl go version
docker run --rm wolffaxn/golang:1.27.5-trixie-slim-musl musl-gcc --version

# Run the example app inside each image
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim go run main.go
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim-musl go run main.go

# Run example unit tests inside an image (requires network to fetch testify)
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim go test -v ./...
```

### Local Go Verification (Example Module)

```sh
cd example && go vet ./... && go test -v ./...
```

## Conventions & Important Details

- **Coupled version updates:** `Makefile` reads `VERSION` to compute the Docker tag, `<major>.<minor>` directory, and `GO_VERSION` build arg, while checksum defaults live in each `Dockerfile`. Updating Go requires updating:
  1. `VERSION`
  2. `GO_VERSION`, `GO_SHA256_AMD64`, and `GO_SHA256_ARM64` defaults in both `Dockerfile`s
  3. The `<major>.<minor>/` directory path, `.github/dependabot.yml` Docker directories, and `example/go.mod` when the minor/major version changes
  4. Image tag examples in `README.md`
- **Architecture & downloads:** Both `Dockerfile`s select `linux-${TARGETARCH}` (`amd64` or `arm64`) Go tarballs from `go.dev/dl` and verify SHA-256 checksums; `trixie-slim-musl` also downloads `musl` and verifies its GPG signature against `musl.pub`. Docker builds require outbound network access.
- **GitHub Actions hardening:** Pin all third-party actions in `.github/workflows/` to verified 40-character commit SHAs with `# <tag>` comments, enforce minimal `permissions:`, and keep `persist-credentials: false` on read-only checkouts.
- **Formatting:** Follow `.editorconfig` (tabs in `Makefile` and `*.go`; 2 spaces in `Dockerfile`, `*.yml`, and `*.md`; LF line endings).
- **Generated artifacts:** Do not commit `example/helloworld` (already in `.gitignore`).
- **Commit messages:** Prefer concise, lowercase, imperative Conventional Commits (e.g., `fix(dependabot): set default owner`).

## Agent Guidelines

- Keep changes minimal, targeted, and consistent across both image variants (`trixie-slim` and `trixie-slim-musl`) unless a change is specifically scoped to one variant.
- After modifying a `Dockerfile` or `Makefile`, verify the affected build(s) (`make build-<variant>` or `make`) and run the `example/` smoke tests when Docker and network access are available; after editing `example/`, run `cd example && go vet ./... && go test -v ./...`.
- Update this `AGENTS.md` whenever repository layout, image variants, build targets, or verification commands change.
