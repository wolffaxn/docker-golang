split-version = $(word $1,$(subst ., ,$2))

# docker image name
DOCKER_IMAGE = wolffaxn/golang
# image variants
VARIANTS = trixie-slim trixie-slim-musl
BUILD_TARGETS = $(addprefix build-,$(VARIANTS))

# base directory
BASE_DIR := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))
# get build date
BUILD_DATE := $(shell date -u +'%Y-%m-%dT%H:%M:%SZ')
# get the latest commit
GIT_COMMIT := $(shell git rev-parse --short HEAD 2>/dev/null || echo unknown)
# get remote origin url
GIT_URL := $(shell git config --get remote.origin.url 2>/dev/null || echo "")
# get version
VERSION := $(strip $(shell cat VERSION))
# split version into major and minor version
SUB_DIR := $(call split-version,1,$(VERSION)).$(call split-version,2,$(VERSION))

.PHONY: all $(BUILD_TARGETS)
all: $(BUILD_TARGETS)

$(BUILD_TARGETS): build-%:
	docker build \
		--build-arg BUILD_DATE="$(BUILD_DATE)" \
		--build-arg GO_VERSION="$(VERSION)" \
		--build-arg VCS_REF="$(GIT_COMMIT)" \
		--build-arg VCS_URL="$(GIT_URL)" \
		-t $(DOCKER_IMAGE):$(VERSION)-$* $(BASE_DIR)/$(SUB_DIR)/$*

	@echo "Successfully built: $(DOCKER_IMAGE):$(VERSION)-$*"
	@echo
