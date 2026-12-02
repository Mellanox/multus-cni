# Agent guide

This is NVIDIA's distribution of the upstream Multus CNI. See
[README.md](README.md) for scope, [CONTRIBUTING.md](CONTRIBUTING.md) for the
contribution policy (no pull requests) and [BUILD.md](BUILD.md) for build, test
and image commands.

## Scope

- In scope: Go code in `cmd/` and `pkg/`, the Helm chart in `charts/multus/`,
  `deployments/`, `images/`, `e2e/`, `docs/`, and build files.
- Out of scope: `vendor/` and the generated files listed below; regenerate them,
  never edit them by hand.

## Layout

| Path | Contents |
|---|---|
| `cmd/multus/` | Thin plugin: the CNI binary the container runtime executes |
| `cmd/multus-daemon/`, `cmd/multus-shim/` | Thick plugin: node-local daemon and the shim binary that calls it over a Unix socket |
| `cmd/thin_entrypoint/` | Installs the Multus config, binary and kubeconfig onto the node, then watches them for change |
| `cmd/install_multus/`, `cmd/kubeconfig_generator/`, `cmd/cert-approver/` | Thick plugin install and per-node certificate helpers |
| `cmd/passthru-cni/` | Minimal CNI plugin used for the default-network pass-through case |
| `pkg/multus/` | Delegate orchestration: builds libcni runtime configs and runs CNI ADD, DEL, CHECK, GC and STATUS |
| `pkg/k8sclient/` | Pod and NetworkAttachmentDefinition access, annotation parsing, network-status annotations |
| `pkg/types/` | Multus netconf, delegate configs and the network selection element |
| `pkg/server/` | Thick plugin HTTP-over-Unix-socket API, config manager and metrics |
| `pkg/checkpoint/`, `pkg/kubeletclient/` | Resource-to-device-ID maps from the kubelet checkpoint file and the podresources API |
| `pkg/cmdutils/`, `pkg/netutils/`, `pkg/logging/`, `pkg/signals/` | Atomic file helpers, address helpers, the logger and signal handling |
| `charts/multus/` | NVIDIA Helm chart |
| `deployments/`, `images/` | Dockerfiles and DaemonSet manifests |

## Generated files

- `charts/multus/README.md` is generated from `README.md.gotmpl` and
  `values.yaml` by `helm-docs`; edit the template, then run
  `helm-docs --chart-search-root charts`.

## Conventions

- Dependencies are Go modules and **`vendor/` is committed**. After changing
  `go.mod`, run `make deps-update` (`go mod tidy && go mod vendor`) and commit
  the vendor changes in the same commit.
- The module path is `gopkg.in/k8snetworkplumbingwg/multus-cni.v4`, inherited
  from upstream. Keep it unchanged: changing it breaks the ldflags in
  `hack/build-go.sh` and every consumer that imports these packages.
- Formatting is `gofmt`. `go vet ./...` must be clean; CI runs it.
- Log through `pkg/logging` (`logging.Debugf`, `logging.Verbosef`,
  `logging.Errorf`), which is the only logger the code uses. `logging.Errorf`
  returns the error it logs, so `return logging.Errorf(...)` is the idiom.
- Tests are Ginkgo v2 and Gomega suites (`*_suite_test.go`), with table tests
  written with `DescribeTable` and `Entry` from `github.com/onsi/ginkgo/v2`.
- Tests use the fakes in `pkg/testing` (`NewFakePod`, `NewFakeNetAttachDef`) and
  `NewFakeClientInfo` rather than a live API server.
- Some specs create network namespaces and need root, which is why
  `hack/test-go.sh` is run under `sudo`.

## Licence headers

Files NVIDIA wrote or changed carry an SPDX header above the inherited upstream
copyright:

```go
// SPDX-FileCopyrightText: Copyright (c) 2026 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
// SPDX-License-Identifier: Apache-2.0
```

`.licenserc.yaml` lists the paths this applies to and is enforced by
[license-eye](https://github.com/apache/skywalking-eyes). Files inherited from
upstream and left unchanged keep upstream's headers as they are; do not add an
NVIDIA header to a file this distribution has not modified.

## Rules

- Never commit credentials, registry auth, kubeconfigs or tokens. Image-pull
  secrets are created from values supplied at install time only.
- Do not add references to internal hosts, registries or ticket systems.
- Anything taken from a pod annotation is attacker-controlled. Validate it
  before it reaches a filesystem path or a delegate configuration; see the
  threat model in [SECURITY.md](SECURITY.md).
- Record user-visible changes against the upstream baseline in
  [CHANGELOG.md](CHANGELOG.md), and chart changes in
  `charts/multus/CHANGELOG.md`.

## Commands that must pass

```bash
go build ./...
go vet ./...
sudo -E env "PATH=$PATH" ./hack/test-go.sh
helm lint charts/multus --set image.tag=<tag>
```

The chart has no default image tag, so `helm lint` needs one. Before finishing a
change, also run the checks listed in [BUILD.md](BUILD.md).
