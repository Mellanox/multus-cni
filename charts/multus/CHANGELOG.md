# v1.2.0-pr
- Nothing yet.

# v1.1.0
- read the image registry prefix from `global.imageRepositoryPrefix`; the top-level `imageRepositoryPrefix` is no longer read
- read the cluster default NAD from `global.clusterDefaultNad` as namespace/name, and resolve the cluster network in its namespace instead of `default`; the top-level `clusterDefaultNad` is a deprecated fallback
- set the CNI configuration file multus waits for with `readinessIndicatorFile`
- make the multus container's requests and limits configurable with `resources`
- change appVersion from 1.0.11 to <yyyy>-<mm>.<commit>: the year and month of the release and the short ID of the commit it was built from; the commit part is the commitID placeholder in git and the release pipeline fills it in
- rebase on upstream Multus CNI v4.3.2
- stop a pod's default-network override and its other networks from selecting the same device in a shared resource pool
- report device-plugin information for a default network that has an allocated device
- delete a container's existing default route before replacing it, and remove the IPv6 default route from the result cache
- add `make helm` to package the chart for a locally built image
- bump Go to 1.27.4, x/net to v0.62.0, klauspost/compress to v1.18.7, and distroless to v4.2.5 for CVE fixes

# Collapsed all previous releases to 1.0.11
- deploy Multus as a thin plugin DaemonSet running /thin_entrypoint
- refresh the kubeconfig when the service account token or CA changes
- set namespaceIsolation and globalNamespaces in values.yaml
- compose the image from imageRepositoryPrefix and image.repository, with useImageDigest to pin image.sha256
- set allowPrivilegeEscalation to false in the daemonset containers
- collapse the per-usecase values files into the default values.yaml
- prefix Helm helper names so they do not collide in an umbrella chart
- distroless container image
- sort device IDs in a pod's resource map for deterministic ordering
- bump Go to 1.26.10, x/net to v0.60.0, grpc to v1.83.2, and distroless to v4.1.6 for CVE fixes
