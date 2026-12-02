# Changelog

This changelog summarizes major changes in these branches compared with
[upstream Multus CNI](https://github.com/k8snetworkplumbingwg/multus-cni).
Each release identifies the upstream release tag and commit used as its
comparison baseline. Small fixes and internal refactoring are omitted.
Releases carry the version of the Helm chart in `charts/multus`.

## [1.0.11]

Changes in `nais` compared with upstream tag `v4.2.4`, commit
[`705a59eaf96c86e1e977a2fe7b4f5cb19c96c4e6`](https://github.com/k8snetworkplumbingwg/multus-cni/commit/705a59eaf96c86e1e977a2fe7b4f5cb19c96c4e6).

### Deployment

- **Helm chart:** Add [`charts/multus`](charts/multus), version 1.0.11, which
  deploys Multus as a thin plugin DaemonSet running `/thin_entrypoint`. The
  chart's [changelog](charts/multus/CHANGELOG.md) lists its own changes.
- **Image:** Add [`deployments/Dockerfile`](deployments/Dockerfile) and its
  arm64 variant, which build the thin plugin image on the NVIDIA distroless Go
  base, `nvcr.io/nvidia/distroless/go:v4.1.6`.

### Networking

- **Kubeconfig refresh:** `thin_entrypoint` rewrites the kubeconfig that Multus
  uses when the pod's service account token or CA changes, for a named
  configuration file as well as for `--multus-conf-file=auto`, unless
  `--skip-config-watch` is set.
- **Device IDs:** Sort the device IDs in a pod's resource map, read from the
  kubelet checkpoint or the kubelet API, so that their order is deterministic.
- **Device assignment:** Take a delegate's `deviceID` only from the device the
  kubelet device plugin allocated to the pod. The `deviceID` field of the
  `k8s.v1.cni.cncf.io/networks` annotation is no longer read; an annotation
  that still sets it parses without error and the value is ignored.
- **Interface names:** Apply the interface name check already used for the
  comma-delimited form of `k8s.v1.cni.cncf.io/networks` to the JSON form as
  well. A requested name must be under 16 characters and contain no `/` or
  whitespace, because libcni builds its result cache paths from it.
- **Default network namespace:** With `namespaceIsolation` enabled, accept a
  `v1.multus-cni.io/default-network` annotation only when it names
  `multusNamespace` or one of `globalNamespaces`, since the network it selects
  replaces the pod's cluster network.
- **Empty default network:** Return an error for a
  `v1.multus-cni.io/default-network` annotation that parses to an empty list,
  such as `[]`, instead of indexing the empty list and panicking.

### Dependencies

- Build with Go 1.26.10, and update `golang.org/x/net` to v0.60.0,
  `golang.org/x/sys` to v0.48.0 and `google.golang.org/grpc` to v1.83.2.

### Repository

- NOTICE, BUILD.md, RELEASE.md, GOVERNANCE.md, MAINTAINERS.md, CONTRIBUTING.md,
  CODE_OF_CONDUCT.md, CODEOWNERS and AGENTS.md describe the distribution, and
  SECURITY.md carries the reporting policy and threat model.
- Two workflows build and unit-test the tree in place of the inherited ones,
  and `.github/dependabot.yaml` keeps actions, images and modules updated.
- `.licenserc.yaml` lists the files that carry an NVIDIA SPDX header.
