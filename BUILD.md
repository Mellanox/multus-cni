# Building multus-cni

Everything here works without access to NVIDIA's internal systems. The base
images are public: `golang:1.26.10` for the build stage and
`nvcr.io/nvidia/distroless/go` from the NVIDIA NGC catalog for the runtime image.

## Toolchain

- Go 1.26.10, as `go.mod` declares
- Docker with BuildKit (`docker buildx`) for the image
- Helm 3 for the chart
- Root access for the unit tests that create network namespaces

## Binaries

```bash
./hack/build-go.sh                 # for the host architecture, into bin/
GOARCH=arm64 ./hack/build-go.sh    # for another architecture
```

`hack/build-go.sh` compiles in the version that `git describe --tags` finds.
Without tags, set `VERSION=<version>`.

## Tests

```bash
go vet ./...
sudo -E env "PATH=$PATH" ./hack/test-go.sh
```

Some specs create network namespaces and fail without root.

## Image

The image that the chart deploys runs `/thin_entrypoint` on the NVIDIA distroless
Go base:

```bash
docker buildx build -f deployments/Dockerfile \
  --platform linux/amd64,linux/arm64 \
  -t <registry>/multus-cni:<tag> --push .
```

`hack/build-go.sh` takes the architecture from the platform that BuildKit passes
in `TARGETPLATFORM`. The upstream Dockerfiles in `images/` build the same
binaries on other bases.

## Chart

```bash
helm lint charts/multus --set image.tag=<tag>
helm package charts/multus
```

The chart has no default image tag, so `helm lint` needs one. `charts/multus/README.md`
is generated from `charts/multus/README.md.gotmpl` by
[helm-docs](https://github.com/norwoodj/helm-docs). Run
`helm-docs --chart-search-root charts` after you change `Chart.yaml` or
`values.yaml`.

## Go modules

The Go modules are vendored in `vendor/`, so a build downloads no modules.
