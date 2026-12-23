# docker-golang

[![MIT licensed](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/wolffaxn/docker-golang/master.svg)](https://github.com/wolffaxn/docker-golang)
[![Docker Pulls](https://img.shields.io/docker/pulls/wolffaxn/golang.svg)](https://hub.docker.com/r/wolffaxn/golang)
[![Docker Stars](https://img.shields.io/docker/stars/wolffaxn/golang.svg)](https://hub.docker.com/r/wolffaxn/golang)

> Docker image with Go installed (`debian:trixie-slim`, glibc and musl variants).

## Setup

You'll need `docker` and `git` on your machine (and optionally `make`).

Start a shell and clone this repository:

```sh
git clone https://github.com/wolffaxn/docker-golang.git
cd docker-golang
```

## Build and run images

### Enable BuildKit (optional)

Modern Docker enables BuildKit by default. On older versions, set `DOCKER_BUILDKIT=1`:

```sh
export DOCKER_BUILDKIT=1
```

### Build using `docker build`

To build the `trixie-slim` image:

```sh
docker build -t wolffaxn/golang:1.27.5-trixie-slim 1.27/trixie-slim
```

To build the `trixie-slim-musl` image:

```sh
docker build -t wolffaxn/golang:1.27.5-trixie-slim-musl 1.27/trixie-slim-musl
```

### Build using `Makefile`

Build all Docker image variants:

```sh
make
```

Or build a single variant:

```sh
make build-trixie-slim
make build-trixie-slim-musl
```

### Verify installed tools

Check the `go` version inside each image:

```sh
docker run --rm wolffaxn/golang:1.27.5-trixie-slim go version
docker run --rm wolffaxn/golang:1.27.5-trixie-slim-musl go version
```

Check the `musl-gcc` version:

```sh
docker run --rm wolffaxn/golang:1.27.5-trixie-slim-musl musl-gcc --version
```

### Build executables for macOS, Linux, and Windows

Build executable for macOS:

```sh
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim /bin/sh -c "GOOS=darwin GOARCH=amd64 go build -o helloworld main.go"
file example/helloworld
```

Build executable for Linux:

```sh
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim /bin/sh -c "GOOS=linux GOARCH=amd64 go build -o helloworld main.go"
file example/helloworld
```

Build executable for Windows:

```sh
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim /bin/sh -c "GOOS=windows GOARCH=amd64 go build -o helloworld main.go"
file example/helloworld
```

## Test

### Run the `helloworld` example

```sh
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim go run main.go
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim-musl go run main.go
```

### Run the unit tests

```sh
docker run --rm -v "$(pwd)/example":/example -w /example wolffaxn/golang:1.27.5-trixie-slim go test ./...
```

## License

Released under the MIT License. See [LICENSE.md](LICENSE.md) for details.
