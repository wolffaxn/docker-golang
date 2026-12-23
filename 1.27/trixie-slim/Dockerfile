FROM debian:trixie-slim AS base

ENV DEBIAN_FRONTEND=noninteractive
# hadolint ignore=DL3008
RUN set -eux; \
  apt-get update -qq; \
  apt-get install -qq --no-install-recommends \
  # build-essential without dpkg-dev (see https://packages.debian.org/stable/devel/build-essential)
  g++ \
  gcc \
  libc6-dev \
  make \
  #
  ca-certificates \
  ; \
  rm -rf /var/lib/apt/lists/*

FROM base AS builder

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG TARGETARCH=amd64
ARG GO_VERSION=1.27.5
ARG GO_SHA256=""
ARG GO_SHA256_AMD64=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
ARG GO_SHA256_ARM64=6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb

ENV GO_VERSION=${GO_VERSION}
ENV GOPATH=/go
ENV PATH=$GOPATH/bin:/usr/local/go/bin:$PATH

ENV DEBIAN_FRONTEND=noninteractive
# hadolint ignore=DL3008
RUN set -eux; \
  apt-get update -qq; \
  apt-get install -qq --no-install-recommends \
  curl \
  ; \
  # golang
  sha256="${GO_SHA256}"; \
  if [ -z "${sha256}" ]; then \
    case "${TARGETARCH}" in \
      amd64) sha256="${GO_SHA256_AMD64}" ;; \
      arm64) sha256="${GO_SHA256_ARM64}" ;; \
      *) echo "Unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
  fi; \
  curl -fsSL --connect-timeout 15 --retry 3 --retry-delay 5 --retry-all-errors \
    -o /tmp/go.tar.gz "https://go.dev/dl/go${GO_VERSION}.linux-${TARGETARCH}.tar.gz"; \
  echo "${sha256}  /tmp/go.tar.gz" | sha256sum -c -; \
  tar -xzf /tmp/go.tar.gz -C /usr/local; \
  rm -rf /tmp/*; \
  mkdir -p "$GOPATH/bin" "$GOPATH/pkg" "$GOPATH/src"; \
  chmod 1777 "$GOPATH" "$GOPATH/bin" "$GOPATH/pkg" "$GOPATH/src"; \
  # cleanup
  apt-get purge --auto-remove -y curl; \
  apt-get clean; \
  rm -rf /var/lib/apt/lists/*

WORKDIR $GOPATH

FROM builder

ARG BUILD_DATE
ARG VCS_REF
ARG VCS_URL

# metadata
LABEL org.opencontainers.image.authors="Alexander Wolff <wolffaxn@gmail.com>" \
  org.opencontainers.image.created="${BUILD_DATE}" \
  org.opencontainers.image.licenses="MIT" \
  org.opencontainers.image.revision="${VCS_REF}" \
  org.opencontainers.image.source="${VCS_URL}" \
  org.opencontainers.image.title="wolffaxn/golang" \
  org.opencontainers.image.version="${GO_VERSION}"
