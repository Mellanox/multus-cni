# Changelog

This changelog summarizes major changes in these branches compared with
[upstream Multus CNI](https://github.com/k8snetworkplumbingwg/multus-cni).
Each release identifies the upstream release tag and commit used as its
comparison baseline. Small fixes and internal refactoring are omitted.
Releases carry the version of the Helm chart in `charts/multus`.

## [1.2.0-pr]

Nothing yet.

## [1.1.0]

Changes in `nais` compared with upstream tag `v4.3.2`, commit
[`1d81062afcb32eb7290fa28bcbc482c3d0c5cae9`](https://github.com/k8snetworkplumbingwg/multus-cni/commit/1d81062afcb32eb7290fa28bcbc482c3d0c5cae9).
Release 1.0.11 below lists the rest, apart from its device ID sorting, which upstream now does per container.

### Deployment

- **Image registry prefix:** The chart reads the prefix from `global.imageRepositoryPrefix`, so an umbrella chart
  sets it once for all its subcharts. The top-level `imageRepositoryPrefix` is no longer read.
- **Cluster default network:** `global.clusterDefaultNad` names, as `namespace/name`, the
  NetworkAttachmentDefinition that Multus delegates every pod's cluster network to, and its namespace becomes
  `multusNamespace`, which the chart previously hard-coded to `default`. The top-level `clusterDefaultNad` remains
  as a deprecated fallback; the global value wins when both are set.
- **Readiness indicator file:** `readinessIndicatorFile` sets the CNI configuration file Multus waits for, for
  clusters whose default network writes a file other than the OVN-Kubernetes one. The default is unchanged.
- **Resources:** `resources` sets the multus container's requests and limits; keep them equal so the pod stays in the
  Guaranteed QoS class.
- **App version:** `appVersion` takes the form `<yyyy>-<mm>.commitID`, and a release fills in the commit.
- **Image:** The runtime base is `nvcr.io/nvidia/distroless/go:v4.2.5`.
- **Local chart:** `make helm` packages the chart with a locally built image as its default; see
  [BUILD.md](BUILD.md).

### Networking

- **Shared device pools:** A pod's default-network override and its other networks no longer select the same device
  from a shared resource pool, and a cluster network that an override replaces takes no device. A device is counted
  as used only once its network definition has loaded.
- **Default network device information:** When a pod's default network has an allocated device, Multus generates
  its device-info file and reports the device in `network-status`, as it does for other networks.
- **Default route replacement:** Multus again deletes a container's existing default route before adding its own.
  netlink reports a default route's destination as a zero `IPNet` rather than nil, so the earlier check missed it
  and the route Multus added failed with `EEXIST`, leaving a chained CNI's route in place (upstream #1552).
- **IPv6 default route in the result cache:** A `default-route` override now removes the delegate's IPv6 default
  route from the libcni result cache. The cache entry was matched against the raw string `::0/0`, which never
  matched the canonical `::/0` a real delegate writes (upstream #1576).
- **Teardown with a missing interface:** Deleting the default gateway is a no-op when the interface is already
  gone, instead of dereferencing a nil link and panicking, which happens routinely on pod teardown
  (upstream #1554).

### Dependencies

- Build with Go 1.27.4, and update `golang.org/x/net` to v0.62.0 and `github.com/klauspost/compress` to v1.18.7.
- Remove `vendor/`, as upstream does; a build downloads the modules that `go.sum` pins.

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

[1.2.0-pr]: https://github.com/Mellanox/multus-cni/commits/nais
