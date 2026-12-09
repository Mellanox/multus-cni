

.PHONY: deps-update
deps-update: ; $(info  Updating dependencies...) @ ## Update dependencies
	go mod tidy
	go mod vendor

PHONY: build test

build:
	./hack/build-go.sh

test:
	sudo ./hack/test-go.sh

# Registry (host plus optional path) for the image; set it to your own when
# pushing. The default keeps the image in the local Docker image store.
IMAGE_REGISTRY ?= localhost
IMAGE_NAME ?= multus-cni
# Defaults to the 8-character short commit SHA, computed once per make run.
ifeq ($(origin IMAGE_TAG),undefined)
IMAGE_TAG := $(shell git rev-parse --short=8 HEAD)
endif
IMAGE := $(IMAGE_REGISTRY)/$(IMAGE_NAME):$(IMAGE_TAG)
# Dockerfile for build-image.
DOCKERFILE ?= deployments/Dockerfile
# Comma-separated platforms for build-image, such as linux/amd64,linux/arm64.
# Empty builds for the host platform only.
PLATFORMS ?=
CHART := charts/multus
# Output directory for the chart packaged by `make helm`.
HELM_OUTPUT_DIR ?= build/helm

.PHONY: build-image push-image helm helm-package
# Build the thin multus image that the chart deploys.
build-image:
ifeq ($(PLATFORMS),)
	docker build -f "$(DOCKERFILE)" -t $(IMAGE) .
else
	@docker info -f '{{ .DriverStatus }}' | grep -q io.containerd.snapshotter \
		|| { echo "PLATFORMS needs the containerd image store to keep a multi-platform image locally; enable it in Docker"; exit 1; }
	docker buildx build -f "$(DOCKERFILE)" --platform $(PLATFORMS) -t $(IMAGE) --load .
endif

push-image: build-image
	docker push $(IMAGE)

# Package the chart for $(IMAGE). The image is not built or checked unless
# BUILD=1, which builds it into the local Docker image store first. Nothing is
# pushed.
BUILD ?=
helm:
ifeq ($(BUILD),1)
	$(MAKE) build-image IMAGE_REGISTRY=$(IMAGE_REGISTRY) IMAGE_NAME=$(IMAGE_NAME) IMAGE_TAG=$(IMAGE_TAG) PLATFORMS=$(PLATFORMS)
endif
	$(MAKE) helm-package IMAGE_REGISTRY=$(IMAGE_REGISTRY) IMAGE_NAME=$(IMAGE_NAME) IMAGE_TAG=$(IMAGE_TAG)

# Package the chart with global.imageRepositoryPrefix=$(IMAGE_REGISTRY),
# image.repository=$(IMAGE_NAME) and image.tag=$(IMAGE_TAG) as defaults, without
# building the image. The chart in the source tree is not modified.
helm-package:
	@yq --version 2>/dev/null | grep -q ' v4\.' \
		|| { echo "make helm needs yq v4 (https://github.com/mikefarah/yq) on PATH"; exit 1; }
	@stage=$$(mktemp -d) && trap 'rm -rf "$$stage"' EXIT && \
	chart="$$stage/$(notdir $(CHART))" && \
	cp -R $(CHART) "$$stage"/ && \
	IMAGE_REGISTRY='$(IMAGE_REGISTRY)' IMAGE_NAME='$(IMAGE_NAME)' IMAGE_TAG='$(IMAGE_TAG)' \
	yq -i '.global.imageRepositoryPrefix = strenv(IMAGE_REGISTRY) | .image.repository = strenv(IMAGE_NAME) | .image.tag = strenv(IMAGE_TAG) | .image.tag style="double" | .useImageDigest = false' \
		"$$chart/values.yaml" && \
	{ helm template "$$chart" | grep -q 'image: $(IMAGE)$$' \
		|| { echo "packaged chart does not use $(IMAGE)"; exit 1; }; } && \
	mkdir -p "$(HELM_OUTPUT_DIR)" && \
	helm package "$$chart" --app-version $(IMAGE_TAG) -d "$(HELM_OUTPUT_DIR)"
	@echo "Chart uses image $(IMAGE)"
